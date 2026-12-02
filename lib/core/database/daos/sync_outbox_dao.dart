import 'dart:async';
import 'dart:convert';

import 'package:drift/drift.dart';

import '../../config/supabase_config.dart';
import '../../models/card.dart';
import '../../models/deck.dart';
import '../../models/exam_models.dart';
import '../../models/grammar_progress.dart';
import '../../models/review_log.dart';
import '../../sync/hlc.dart';
import '../app_database.dart';
import '../data_change_bus.dart';
import 'database_context.dart';

class SyncOutboxDao {
  final DatabaseContext _context;

  SyncOutboxDao(this._context);

  AppDatabase get _db => _context.db;

  Future<List<SyncOutboxData>> getPendingOutboxBatch({int limit = 100}) async {
    return (_db.select(_db.syncOutbox)
          ..orderBy([(t) => OrderingTerm(expression: t.createdAt)])
          ..limit(limit))
        .get();
  }

  Future<void> acknowledgeOutboxBatch(List<String> ids) async {
    if (ids.isEmpty) return;
    await (_db.delete(_db.syncOutbox)..where((tbl) => tbl.id.isIn(ids))).go();
  }

  Future<int> getPendingOutboxCount() async {
    final countExpr = _db.syncOutbox.id.count();
    final query = _db.selectOnly(_db.syncOutbox)..addColumns([countExpr]);
    final result = await query.map((row) => row.read(countExpr)).getSingle();
    return result ?? 0;
  }

  Future<String?> getSyncCursor(String entityType) async {
    final row = await (_db.select(
      _db.syncCursors,
    )..where((t) => t.entityType.equals(entityType))).getSingleOrNull();
    return row?.lastServerHlc;
  }

  Future<void> setSyncCursor(String entityType, String lastServerHlc) async {
    await _db
        .into(_db.syncCursors)
        .insertOnConflictUpdate(
          SyncCursorsCompanion.insert(
            entityType: entityType,
            lastServerHlc: Value(lastServerHlc),
            lastSyncedAt: Value(DateTime.now()),
          ),
        );
  }

  Future<void> enqueueOutbox({
    required String entityType,
    required String entityId,
    required String operation,
    required Map<String, dynamic> payload,
    String? hlc,
  }) async {
    final hlcStr = hlc ?? _context.advanceHlc().pack();
    final outboxId = 'outbox_${entityType}_${entityId}_$hlcStr';
    await _db
        .into(_db.syncOutbox)
        .insertOnConflictUpdate(
          SyncOutboxCompanion.insert(
            id: outboxId,
            entityType: entityType,
            entityId: entityId,
            operation: operation,
            payloadJson: jsonEncode(payload),
            hlc: hlcStr,
          ),
        );
    _context.onMutationEnqueued?.call();
  }

  /// Applies a batch of remote deltas pulled from the cloud directly into SQLite
  /// and updates in-memory caches WITHOUT enqueuing mutations into [syncOutbox].
  Future<void> applyRemoteDeltasBatch({
    List<Map<String, dynamic>> decks = const [],
    List<Map<String, dynamic>> cards = const [],
    List<Map<String, dynamic>> reviewLogs = const [],
    List<Map<String, dynamic>> grammarProgress = const [],
    List<Map<String, dynamic>> examSubmissions = const [],
    List<Map<String, dynamic>> wrongQuestions = const [],
    List<Map<String, dynamic>> userMedia = const [],
    List<Map<String, dynamic>> userSettings = const [],
  }) async {
    if (decks.isEmpty &&
        cards.isEmpty &&
        reviewLogs.isEmpty &&
        grammarProgress.isEmpty &&
        examSubmissions.isEmpty &&
        wrongQuestions.isEmpty &&
        userMedia.isEmpty &&
        userSettings.isEmpty) {
      return;
    }

    bool settingsUpdated = false;

    await _db.transaction(() async {
      void advanceRemoteHlc(String hlc) {
        final parsed = Hlc.tryParse(hlc);
        if (parsed != null) {
          _context.updateHlcFromRemote(parsed);
        }
      }

      bool shouldApplyLww(String? localHlc, String remoteHlc) {
        if (localHlc == null || localHlc.isEmpty) return true;
        if (remoteHlc.isEmpty) return false;
        return remoteHlc.compareTo(localHlc) > 0;
      }

      // 1. Apply Decks
      for (final raw in decks) {
        final deck = DeckModel.fromJson(raw);
        final hlc = raw['updated_at_hlc'] as String? ?? '';
        final isDeleted = raw['is_deleted'] as bool? ?? false;
        advanceRemoteHlc(hlc);

        final existing = await (_db.select(
          _db.decks,
        )..where((tbl) => tbl.id.equals(deck.id))).getSingleOrNull();

        if (!shouldApplyLww(existing?.updatedAtHlc, hlc)) continue;

        await _db
            .into(_db.decks)
            .insertOnConflictUpdate(
              DecksCompanion.insert(
                id: deck.id,
                title: deck.title,
                description: deck.description,
                dueCount: Value(deck.dueCount),
                newCount: Value(deck.newCount),
                totalCount: Value(deck.totalCount),
                lastStudied: Value(deck.lastStudied),
                updatedAtHlc: Value(hlc),
                isDeleted: Value(isDeleted),
                isSyncEnabled: Value(deck.isSyncEnabled),
              ),
            );

        if (isDeleted) {
          await (_db.update(
            _db.cards,
          )..where((tbl) => tbl.deckId.equals(deck.id))).write(
            CardsCompanion(
              isDeleted: const Value(true),
              updatedAtHlc: Value(hlc),
            ),
          );
        }
      }

      // 2. Apply Cards (field-group merge: content vs scheduling)
      for (final raw in cards) {
        final card = CardModel.fromJson(raw);
        final hlc = raw['updated_at_hlc'] as String? ?? '';
        final remoteContentHlcRaw =
            raw['content_updated_at_hlc'] as String? ?? '';
        final remoteSchedHlcRaw =
            raw['scheduling_updated_at_hlc'] as String? ?? '';
        final remoteContentHlc = remoteContentHlcRaw.isNotEmpty
            ? remoteContentHlcRaw
            : hlc;
        final remoteSchedHlc = remoteSchedHlcRaw.isNotEmpty
            ? remoteSchedHlcRaw
            : hlc;
        final isDeleted = raw['is_deleted'] as bool? ?? false;
        advanceRemoteHlc(hlc);
        advanceRemoteHlc(remoteContentHlc);
        advanceRemoteHlc(remoteSchedHlc);

        final existing = await (_db.select(
          _db.cards,
        )..where((tbl) => tbl.id.equals(card.id))).getSingleOrNull();

        if (existing == null) {
          await _db
              .into(_db.cards)
              .insertOnConflictUpdate(
                CardsCompanion.insert(
                  id: card.id,
                  deckId: card.deckId,
                  front: card.front,
                  back: card.back,
                  hint: Value(card.hint),
                  noteType: Value(card.noteType.value),
                  flag: Value(card.flag.value),
                  isSuspended: Value(card.isSuspended),
                  isBuried: Value(card.isBuried),
                  tags: Value(card.tags.join(',')),
                  intervalDays: Value(card.intervalDays),
                  stability: Value(card.stability),
                  difficulty: Value(card.difficulty),
                  reps: Value(card.reps),
                  lapses: Value(card.lapses),
                  due: Value(card.due),
                  lastStudied: Value(card.lastStudied),
                  createdAt: Value(card.createdAt ?? DateTime.now()),
                  updatedAtHlc: Value(hlc),
                  contentUpdatedAtHlc: Value(remoteContentHlc),
                  schedulingUpdatedAtHlc: Value(remoteSchedHlc),
                  isDeleted: Value(isDeleted),
                ),
              );
          continue;
        }

        if (isDeleted) {
          if (!shouldApplyLww(existing.updatedAtHlc, hlc)) continue;
          await (_db.update(
            _db.cards,
          )..where((tbl) => tbl.id.equals(card.id))).write(
            CardsCompanion(
              isDeleted: const Value(true),
              updatedAtHlc: Value(hlc),
            ),
          );
          continue;
        }

        final localContentHlc = existing.contentUpdatedAtHlc.isNotEmpty
            ? existing.contentUpdatedAtHlc
            : existing.updatedAtHlc;
        final localSchedHlc = existing.schedulingUpdatedAtHlc.isNotEmpty
            ? existing.schedulingUpdatedAtHlc
            : existing.updatedAtHlc;

        final useRemoteContent = shouldApplyLww(
          localContentHlc,
          remoteContentHlc,
        );
        final useRemoteSched = shouldApplyLww(localSchedHlc, remoteSchedHlc);
        final useRemoteDeleteFlag = shouldApplyLww(existing.updatedAtHlc, hlc);

        if (!useRemoteContent && !useRemoteSched && !useRemoteDeleteFlag) {
          continue;
        }

        final mergedHlc = hlc.compareTo(existing.updatedAtHlc) > 0
            ? hlc
            : existing.updatedAtHlc;
        final mergedContentHlc = useRemoteContent
            ? remoteContentHlc
            : localContentHlc;
        final mergedSchedHlc = useRemoteSched ? remoteSchedHlc : localSchedHlc;

        await (_db.update(
          _db.cards,
        )..where((tbl) => tbl.id.equals(card.id))).write(
          CardsCompanion(
            deckId: Value(useRemoteContent ? card.deckId : existing.deckId),
            front: Value(useRemoteContent ? card.front : existing.front),
            back: Value(useRemoteContent ? card.back : existing.back),
            hint: Value(useRemoteContent ? card.hint : existing.hint),
            noteType: Value(
              useRemoteContent ? card.noteType.value : existing.noteType,
            ),
            flag: Value(useRemoteContent ? card.flag.value : existing.flag),
            tags: Value(useRemoteContent ? card.tags.join(',') : existing.tags),
            contentUpdatedAtHlc: Value(mergedContentHlc),
            isSuspended: Value(
              useRemoteSched ? card.isSuspended : existing.isSuspended,
            ),
            isBuried: Value(useRemoteSched ? card.isBuried : existing.isBuried),
            intervalDays: Value(
              useRemoteSched ? card.intervalDays : existing.intervalDays,
            ),
            stability: Value(
              useRemoteSched ? card.stability : existing.stability,
            ),
            difficulty: Value(
              useRemoteSched ? card.difficulty : existing.difficulty,
            ),
            reps: Value(useRemoteSched ? card.reps : existing.reps),
            lapses: Value(useRemoteSched ? card.lapses : existing.lapses),
            due: Value(useRemoteSched ? card.due : existing.due),
            lastStudied: Value(
              useRemoteSched ? card.lastStudied : existing.lastStudied,
            ),
            schedulingUpdatedAtHlc: Value(mergedSchedHlc),
            updatedAtHlc: Value(mergedHlc),
            isDeleted: Value(useRemoteDeleteFlag ? false : existing.isDeleted),
          ),
        );
      }

      // 3. Apply Review Logs
      for (final raw in reviewLogs) {
        final log = ReviewLogModel.fromJson(raw);
        final clientLogId = log.clientLogId.isNotEmpty
            ? log.clientLogId
            : (raw['client_log_id'] as String? ??
                  'log_${log.cardId}_${log.reviewTime.millisecondsSinceEpoch}');

        final existing =
            await (_db.select(_db.reviewLogs)
                  ..where((tbl) => tbl.clientLogId.equals(clientLogId)))
                .getSingleOrNull();

        if (existing == null) {
          await _db
              .into(_db.reviewLogs)
              .insert(
                ReviewLogsCompanion.insert(
                  cardId: log.cardId,
                  rating: log.rating.value,
                  reviewTime: log.reviewTime,
                  scheduledDays: Value(log.scheduledDays),
                  elapsedDays: Value(log.elapsedDays),
                  clientLogId: Value(clientLogId),
                ),
              );
        }
      }

      // 4. Apply Grammar Progress
      for (final raw in grammarProgress) {
        final model = GrammarProgressModel.fromJson(raw);
        final hlc = raw['updated_at_hlc'] as String? ?? '';
        final isDeleted = raw['is_deleted'] as bool? ?? false;
        advanceRemoteHlc(hlc);

        final existing =
            await (_db.select(_db.grammarProgressEntries)..where(
                  (tbl) =>
                      tbl.unitId.equals(model.unitId) &
                      tbl.exerciseId.equals(model.exerciseId),
                ))
                .getSingleOrNull();

        if (!shouldApplyLww(existing?.updatedAtHlc, hlc)) continue;

        await _db
            .into(_db.grammarProgressEntries)
            .insertOnConflictUpdate(
              GrammarProgressEntriesCompanion.insert(
                unitId: model.unitId,
                exerciseId: model.exerciseId,
                stability: Value(model.stability),
                difficulty: Value(model.difficulty),
                due: Value(model.due),
                lastStudied: Value(model.lastStudied),
                reps: Value(model.reps),
                lapses: Value(model.lapses),
                state: Value(model.state),
                isGhost: Value(model.isGhost),
                isCompleted: Value(model.isCompleted),
                lastUserAnswer: Value(model.lastUserAnswer),
                updatedAt: Value(model.updatedAt),
                updatedAtHlc: Value(hlc),
                isDeleted: Value(isDeleted),
              ),
            );
      }

      // 5. Apply Exam Submissions
      for (final raw in examSubmissions) {
        final submission = ExamSubmissionModel.fromJson(raw);
        final answersJson = raw['answers_json'] is String
            ? raw['answers_json'] as String
            : jsonEncode(submission.answers);
        final hlc = raw['updated_at_hlc'] as String? ?? '';
        final isDeleted = raw['is_deleted'] as bool? ?? false;
        advanceRemoteHlc(hlc);

        final existing = await (_db.select(
          _db.examSubmissions,
        )..where((tbl) => tbl.id.equals(submission.id))).getSingleOrNull();

        if (!shouldApplyLww(existing?.updatedAtHlc, hlc)) continue;

        await _db
            .into(_db.examSubmissions)
            .insertOnConflictUpdate(
              ExamSubmissionsCompanion.insert(
                id: submission.id,
                examId: submission.examId,
                score: Value(submission.score),
                totalCorrect: Value(submission.totalCorrect),
                totalQuestions: Value(submission.totalQuestions),
                durationSeconds: Value(submission.durationSeconds),
                answersJson: Value(answersJson),
                submittedAt: Value(submission.submittedAt),
                updatedAtHlc: Value(hlc),
                isDeleted: Value(isDeleted),
              ),
            );
      }

      // 6. Apply Wrong Questions Notebook
      for (final raw in wrongQuestions) {
        final w = WrongQuestionModel.fromJson(raw);
        final hlc = raw['updated_at_hlc'] as String? ?? '';
        final isDeleted = raw['is_deleted'] as bool? ?? false;
        advanceRemoteHlc(hlc);

        final existing = await (_db.select(
          _db.wrongQuestionNotebook,
        )..where((tbl) => tbl.id.equals(w.id))).getSingleOrNull();

        if (!shouldApplyLww(existing?.updatedAtHlc, hlc)) continue;

        await _db
            .into(_db.wrongQuestionNotebook)
            .insertOnConflictUpdate(
              WrongQuestionNotebookCompanion.insert(
                id: w.id,
                examId: w.examId,
                questionId: w.questionId,
                userAnswer: w.userAnswer,
                explanation: Value(w.explanation),
                notes: Value(w.notes),
                status: Value(w.status.code),
                createdAt: Value(w.createdAt),
                updatedAt: Value(w.updatedAt),
                updatedAtHlc: Value(hlc),
                isDeleted: Value(isDeleted),
              ),
            );
      }

      // 7. Apply User Media
      for (final raw in userMedia) {
        final filename = raw['filename'] as String? ?? '';
        if (filename.isEmpty) continue;
        final hash = raw['hash_sha256'] as String? ?? '';
        final size = (raw['size_bytes'] as num?)?.toInt() ?? 0;
        final mime = raw['mime_type'] as String? ?? 'application/octet-stream';
        final hlc = raw['updated_at_hlc'] as String? ?? '';
        final isDeleted = raw['is_deleted'] as bool? ?? false;
        advanceRemoteHlc(hlc);

        final existing = await (_db.select(
          _db.userMedia,
        )..where((tbl) => tbl.filename.equals(filename))).getSingleOrNull();

        if (shouldApplyLww(existing?.updatedAtHlc, hlc)) {
          await _db
              .into(_db.userMedia)
              .insertOnConflictUpdate(
                UserMediaCompanion.insert(
                  filename: filename,
                  hashSha256: Value(hash),
                  sizeBytes: Value(size),
                  mimeType: Value(mime),
                  isUploaded: const Value(true),
                  updatedAtHlc: Value(hlc),
                  isDeleted: Value(isDeleted),
                  updatedAt: Value(DateTime.now()),
                ),
              );
        }
      }

      // 8. Apply User Settings
      for (final raw in userSettings) {
        final hlc = raw['updated_at_hlc'] as String? ?? '';
        advanceRemoteHlc(hlc);
        final localSettingsHlc = await getSyncCursor(
          SupabaseConfig.metaKeyUserSettingsHlc,
        );
        if (!shouldApplyLww(localSettingsHlc, hlc)) continue;

        final rawSettings = raw['settings_json'];
        final settingsStr = rawSettings is String
            ? rawSettings
            : jsonEncode(rawSettings ?? <String, dynamic>{});
        await setSyncCursor(
          SupabaseConfig.metaKeyUserSettingsJson,
          settingsStr,
        );
        await setSyncCursor(SupabaseConfig.metaKeyUserSettingsHlc, hlc);
        settingsUpdated = true;
      }
    });

    await _context.persistHlcState();
    // Reload cache to reflect remote changes immediately
    await _context.reloadCache();
    if (decks.isNotEmpty || cards.isNotEmpty) {
      await _context.recalculateAllDeckCounts();
    }
    if (settingsUpdated) {
      DataChangeBus.instance.notifySettings();
    }
  }

  /// Exports all database tables into a JSON-serializable Map for snapshot packaging.
  Future<Map<String, dynamic>> exportDatabaseSnapshot() async {
    final decks = _context.cachedDecks.map((d) => d.toJson()).toList();
    final cards = _context.cachedCards.map((c) => c.toJson()).toList();
    final reviewLogs = _context.cachedReviewLogs
        .map((r) => r.toJson())
        .toList();

    List<Map<String, dynamic>> grammar = [];
    List<Map<String, dynamic>> exams = [];
    List<Map<String, dynamic>> wrongs = [];
    List<Map<String, dynamic>> media = [];

    final grammarRows = await (_db.select(
      _db.grammarProgressEntries,
    )..where((t) => t.isDeleted.equals(false))).get();
    grammar = grammarRows
        .map(
          (g) => {
            'unit_id': g.unitId,
            'exercise_id': g.exerciseId,
            'stability': g.stability,
            'difficulty': g.difficulty,
            'due': g.due?.toIso8601String(),
            'last_studied': g.lastStudied?.toIso8601String(),
            'reps': g.reps,
            'lapses': g.lapses,
            'state': g.state.index,
            'is_ghost': g.isGhost,
            'is_completed': g.isCompleted,
            'last_user_answer': g.lastUserAnswer,
            'updated_at': g.updatedAt.toIso8601String(),
            'updated_at_hlc': g.updatedAtHlc,
          },
        )
        .toList();

    final examRows = await (_db.select(
      _db.examSubmissions,
    )..where((t) => t.isDeleted.equals(false))).get();
    exams = examRows
        .map(
          (e) => {
            'id': e.id,
            'exam_id': e.examId,
            'score': e.score,
            'total_correct': e.totalCorrect,
            'total_questions': e.totalQuestions,
            'duration_seconds': e.durationSeconds,
            'submitted_at': e.submittedAt.toIso8601String(),
            'answers_json': e.answersJson,
            'updated_at_hlc': e.updatedAtHlc,
          },
        )
        .toList();

    final wrongRows = await (_db.select(
      _db.wrongQuestionNotebook,
    )..where((t) => t.isDeleted.equals(false))).get();
    wrongs = wrongRows
        .map(
          (w) => {
            'id': w.id,
            'question_id': w.questionId,
            'exam_id': w.examId,
            'user_answer': w.userAnswer,
            'explanation': w.explanation,
            'notes': w.notes,
            'status': w.status,
            'updated_at_hlc': w.updatedAtHlc,
          },
        )
        .toList();

    final mediaRows = await (_db.select(
      _db.userMedia,
    )..where((t) => t.isDeleted.equals(false))).get();
    media = mediaRows
        .map(
          (m) => {
            'filename': m.filename,
            'hash_sha256': m.hashSha256,
            'size_bytes': m.sizeBytes,
            'mime_type': m.mimeType,
            'updated_at_hlc': m.updatedAtHlc,
          },
        )
        .toList();

    return {
      'decks': decks,
      'cards': cards,
      'review_logs': reviewLogs,
      'grammar_progress': grammar,
      'exam_submissions': exams,
      'wrong_questions': wrongs,
      'user_media': media,
    };
  }

  /// Restores database state from a snapshot Map directly into SQLite and memory caches.
  Future<void> restoreDatabaseSnapshot(Map<String, dynamic> data) async {
    final decks = (data['decks'] as List<dynamic>? ?? [])
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();
    final cards = (data['cards'] as List<dynamic>? ?? [])
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();
    final reviewLogs = (data['review_logs'] as List<dynamic>? ?? [])
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();
    final grammar = (data['grammar_progress'] as List<dynamic>? ?? [])
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();
    final exams = (data['exam_submissions'] as List<dynamic>? ?? [])
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();
    final wrongs = (data['wrong_questions'] as List<dynamic>? ?? [])
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();
    final media = (data['user_media'] as List<dynamic>? ?? [])
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();

    await applyRemoteDeltasBatch(
      decks: decks,
      cards: cards,
      reviewLogs: reviewLogs,
      grammarProgress: grammar,
      examSubmissions: exams,
      wrongQuestions: wrongs,
      userMedia: media,
    );
  }

  /// Clears all user-scoped tables, outbox mutations, and sync cursors on sign-out
  /// while preserving the device's persistent `_meta_node_id`.
  Future<void> clearUserDataForSignOut() async {
    await _db.transaction(() async {
      await _db.delete(_db.cards).go();
      await _db.delete(_db.decks).go();
      await _db.delete(_db.reviewLogs).go();
      await _db.delete(_db.grammarProgressEntries).go();
      await _db.delete(_db.examSubmissions).go();
      await _db.delete(_db.wrongQuestionNotebook).go();
      await _db.delete(_db.userMedia).go();
      await _db.delete(_db.syncOutbox).go();
      await (_db.delete(_db.syncCursors)..where(
            (t) => t.entityType.isNotValue(SupabaseConfig.metaKeyNodeId),
          ))
          .go();
    });
    await _context.reloadCache();
  }

  /// Ensures local DB belongs to [userId]. Preserves guest offline data on first login,
  /// and wipes prior user data if switching to a different account.
  Future<bool> ensureActiveUser(String userId) async {
    final lastUserId = await getSyncCursor(SupabaseConfig.metaKeyLastUserId);
    bool wiped = false;
    if (lastUserId != null && lastUserId.isNotEmpty && lastUserId != userId) {
      await clearUserDataForSignOut();
      wiped = true;
    }
    await setSyncCursor(SupabaseConfig.metaKeyLastUserId, userId);
    return wiped;
  }
}
