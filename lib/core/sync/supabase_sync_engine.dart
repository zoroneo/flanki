import 'dart:async';

import '../logging/error_severity.dart';
import '../logging/error_logger.dart';

import 'dart:convert';
import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../config/supabase_config.dart';
import '../database/app_database.dart';
import '../database/database_service.dart';
import '../models/exam_models.dart';
import '../services/exam_media_helper.dart';
import '../../l10n/generated/app_localizations.dart';
import 'payload_optimizer.dart';
import 'supabase_media_sync_service.dart';

/// Status of the sync operation.
enum SyncStatus { idle, syncing, synced, offline, unauthenticated, error }

/// Result metadata returned by a full sync cycle.
class SyncResult {
  final bool isSuccess;
  final bool isOffline;
  final bool isUnauthenticated;
  final int pushedCount;
  final int pulledCount;
  final int mediaUploadedCount;
  final int mediaDownloadedCount;
  final String? error;

  const SyncResult({
    required this.isSuccess,
    this.isOffline = false,
    this.isUnauthenticated = false,
    this.pushedCount = 0,
    this.pulledCount = 0,
    this.mediaUploadedCount = 0,
    this.mediaDownloadedCount = 0,
    this.error,
  });

  factory SyncResult.success({
    int pushed = 0,
    int pulled = 0,
    int mediaUploaded = 0,
    int mediaDownloaded = 0,
  }) => SyncResult(
    isSuccess: true,
    pushedCount: pushed,
    pulledCount: pulled,
    mediaUploadedCount: mediaUploaded,
    mediaDownloadedCount: mediaDownloaded,
  );

  factory SyncResult.offline() => const SyncResult(
    isSuccess: false,
    isOffline: true,
    error: SupabaseConfig.errNetworkUnavailable,
  );

  factory SyncResult.unauthenticated() => const SyncResult(
    isSuccess: false,
    isUnauthenticated: true,
    error: SupabaseConfig.errUserNotAuthenticated,
  );

  factory SyncResult.failure(String message) =>
      SyncResult(isSuccess: false, error: message);

  String? getLocalizedError(AppLocalizations l10n) {
    if (isSuccess) return null;
    if (isOffline) return l10n.networkUnavailable;
    if (isUnauthenticated) return l10n.authInvalidCredentials;
    return error;
  }

  @override
  String toString() =>
      'SyncResult(success: $isSuccess, offline: $isOffline, pushed: $pushedCount, pulled: $pulledCount, mediaUp: $mediaUploadedCount, mediaDown: $mediaDownloadedCount, error: $error)';
}

abstract class SupabaseRpcClient {
  User? get currentUser;
  Future<dynamic> rpc(String function, {Map<String, dynamic>? params});
}

class DefaultSupabaseRpcClient implements SupabaseRpcClient {
  final SupabaseClient _client;
  DefaultSupabaseRpcClient(this._client);

  @override
  User? get currentUser => _client.auth.currentUser;

  @override
  Future<dynamic> rpc(String function, {Map<String, dynamic>? params}) =>
      _client.rpc(function, params: params);
}

/// Core sync engine responsible for pushing local outbox mutations and pulling
/// remote deltas via Supabase RPCs.
class SupabaseSyncEngine {
  static const Map<String, String> _fkTableToEntityType = {
    SupabaseConfig.tableExamSubmissions: SupabaseConfig.entityExamSubmission,
    SupabaseConfig.tableWrongQuestionNotebook:
        SupabaseConfig.entityWrongQuestion,
  };

  final SupabaseRpcClient _client;
  final DatabaseService _dbService;
  final SupabaseMediaSyncService _mediaSyncService;

  SupabaseSyncEngine({
    SupabaseClient? client,
    SupabaseRpcClient? rpcClient,
    DatabaseService? dbService,
    SupabaseMediaSyncService? mediaSyncService,
  }) : _client =
           rpcClient ??
           DefaultSupabaseRpcClient(client ?? _getSupabaseClientSafe()),
       _dbService = dbService ?? DatabaseService.instance,
       _mediaSyncService =
           mediaSyncService ??
           SupabaseMediaSyncService(
             client: client,
             dbService: dbService ?? DatabaseService.instance,
             userIdProvider: () =>
                 (rpcClient?.currentUser ?? client?.auth.currentUser)?.id,
           );

  static SupabaseClient _getSupabaseClientSafe() {
    try {
      return Supabase.instance.client;
    } catch (_) {
      return SupabaseClient(
        SupabaseConfig.mockUrl,
        SupabaseConfig.mockAnonKey,
        authOptions: const AuthClientOptions(autoRefreshToken: false),
      );
    }
  }

  /// Pushes all pending mutations in the local outbox to Supabase Cloud in batches.
  Future<int> pushMutations({
    int batchLimit = SupabaseConfig.defaultPushBatchLimit,
  }) async {
    final user = _client.currentUser;
    if (user == null) {
      throw const AuthException(SupabaseConfig.errUserMustBeLoggedInToPush);
    }

    int totalPushed = 0;

    while (true) {
      final batch = await _dbService.getPendingOutboxBatch(limit: batchLimit);
      if (batch.isEmpty) break;

      final mutationsPayload = batch.map((item) {
        return OutboxItemPayload(
          id: item.id,
          entityType: item.entityType,
          entityId: item.entityId,
          op: item.operation,
          isDeleted: item.operation == SupabaseConfig.opDelete,
          payload: jsonDecode(item.payloadJson),
          hlc: item.hlc,
        ).toJson();
      }).toList();

      final rawBytes = utf8.encode(jsonEncode(mutationsPayload)).length;
      final optimizedPayload = SparsePayloadOptimizer.cleanMutations(
        mutationsPayload,
      );
      final sentBytes = utf8.encode(jsonEncode(optimizedPayload)).length;
      final savedBytes = rawBytes > sentBytes ? rawBytes - sentBytes : 0;

      final dynamic response;
      try {
        response = await _client.rpc(
          SupabaseConfig.rpcPushMutations,
          params: {SupabaseConfig.paramMutations: optimizedPayload},
        );
      } on PostgrestException catch (e) {
        if (e.code == '23503') {
          final orphanIds = await _findFkOrphanOutboxIds(batch, e.message);
          if (orphanIds.isNotEmpty) {
            await _dbService.acknowledgeOutboxBatch(orphanIds);
            continue;
          }
        }
        rethrow;
      }

      final respBytes = response != null
          ? utf8.encode(jsonEncode(response)).length
          : 0;
      SyncBandwidthTracker.instance.recordTransfer(
        sent: sentBytes,
        received: respBytes,
        saved: savedBytes,
      );

      final respMap = response is Map<String, dynamic>
          ? response
          : (response is String
                ? jsonDecode(response) as Map<String, dynamic>
                : <String, dynamic>{});

      final pushResponse = PushMutationsResponseDto.fromJson(respMap);
      final ackIds = pushResponse.ackIds.isNotEmpty
          ? pushResponse.ackIds
          : batch.map((b) => b.id).toList();

      await _dbService.acknowledgeOutboxBatch(ackIds);

      final serverTimestampStr = pushResponse.serverTimestamp;
      if (serverTimestampStr != null) {
        final serverTime = DateTime.tryParse(serverTimestampStr);
        if (serverTime != null) {
          _dbService.advanceHlc(wallTime: serverTime.millisecondsSinceEpoch);
        }
      }
      await _dbService.persistHlcState();

      final processed = pushResponse.processedCount ?? ackIds.length;
      totalPushed += processed;

      if (batch.length < batchLimit) break;
    }

    return totalPushed;
  }

  /// Pulls all pending deltas for all registered entities across paginated batches.
  Future<int> pullDeltas({
    int batchLimit = SupabaseConfig.defaultPullBatchLimit,
    int maxPages = 100,
  }) async {
    final user = _client.currentUser;
    if (user == null) {
      throw const AuthException(SupabaseConfig.errUserMustBeLoggedInToPull);
    }

    int totalPulled = 0;

    for (int page = 0; page < maxPages; page++) {
      final deckCursor =
          await _dbService.getSyncCursor(SupabaseConfig.entityDeck) ?? '';
      final cardCursor =
          await _dbService.getSyncCursor(SupabaseConfig.entityCard) ?? '';
      final grammarCursor =
          await _dbService.getSyncCursor(
            SupabaseConfig.entityGrammarProgress,
          ) ??
          '';
      final revlogCursor =
          await _dbService.getSyncCursor(SupabaseConfig.entityReviewLog) ??
          SupabaseConfig.initialReviewLogCursor;
      final examCursor =
          await _dbService.getSyncCursor(SupabaseConfig.entityExamSubmission) ??
          '';
      final wrongCursor =
          await _dbService.getSyncCursor(SupabaseConfig.entityWrongQuestion) ??
          '';
      final mediaCursor =
          await _dbService.getSyncCursor(SupabaseConfig.entityUserMedia) ?? '';
      final settingsCursor =
          await _dbService.getSyncCursor(SupabaseConfig.entityUserSettings) ??
          '';

      final cursorsPayload = {
        SupabaseConfig.entityDeck: deckCursor,
        SupabaseConfig.entityCard: cardCursor,
        SupabaseConfig.entityGrammarProgress: grammarCursor,
        SupabaseConfig.entityReviewLog: revlogCursor,
        SupabaseConfig.entityExamSubmission: examCursor,
        SupabaseConfig.entityWrongQuestion: wrongCursor,
        SupabaseConfig.entityUserMedia: mediaCursor,
        SupabaseConfig.entityUserSettings: settingsCursor,
      };

      final response = await _client.rpc(
        SupabaseConfig.rpcPullDeltas,
        params: {
          SupabaseConfig.paramCursors: cursorsPayload,
          SupabaseConfig.paramBatchLimit: batchLimit,
        },
      );

      final respBytes = response != null
          ? utf8.encode(jsonEncode(response)).length
          : 0;
      SyncBandwidthTracker.instance.recordTransfer(received: respBytes);

      final respMap = response is Map<String, dynamic>
          ? response
          : (response is String
                ? jsonDecode(response) as Map<String, dynamic>
                : <String, dynamic>{});

      final pullResponse = PullDeltasResponseDto.fromJson(respMap);
      final decks = pullResponse.decks;
      final cards = pullResponse.cards;
      final reviewLogs = pullResponse.reviewLogs;
      final grammarProgress = pullResponse.grammarProgress;
      final examSubmissions = pullResponse.examSubmissions;
      final wrongQuestions = pullResponse.wrongQuestions;
      final userMedia = pullResponse.userMedia;
      final userSettings = pullResponse.userSettings;

      await _dbService.applyRemoteDeltasBatch(
        decks: decks,
        cards: cards,
        reviewLogs: reviewLogs,
        grammarProgress: grammarProgress,
        examSubmissions: examSubmissions,
        wrongQuestions: wrongQuestions,
        userMedia: userMedia,
        userSettings: userSettings,
      );

      bool anyCursorAdvanced = false;

      if (decks.isNotEmpty) {
        final maxHlc = decks
            .map((d) => d['updated_at_hlc'] as String? ?? '')
            .reduce((a, b) => a.compareTo(b) > 0 ? a : b);
        if (maxHlc.isNotEmpty && maxHlc != deckCursor) {
          await _dbService.setSyncCursor(SupabaseConfig.entityDeck, maxHlc);
          anyCursorAdvanced = true;
        }
      }

      if (cards.isNotEmpty) {
        final maxHlc = cards
            .map((c) => c['updated_at_hlc'] as String? ?? '')
            .reduce((a, b) => a.compareTo(b) > 0 ? a : b);
        if (maxHlc.isNotEmpty && maxHlc != cardCursor) {
          await _dbService.setSyncCursor(SupabaseConfig.entityCard, maxHlc);
          anyCursorAdvanced = true;
        }
      }

      if (grammarProgress.isNotEmpty) {
        final maxHlc = grammarProgress
            .map((g) => g['updated_at_hlc'] as String? ?? '')
            .reduce((a, b) => a.compareTo(b) > 0 ? a : b);
        if (maxHlc.isNotEmpty && maxHlc != grammarCursor) {
          await _dbService.setSyncCursor(
            SupabaseConfig.entityGrammarProgress,
            maxHlc,
          );
          anyCursorAdvanced = true;
        }
      }

      if (reviewLogs.isNotEmpty) {
        int maxId = int.tryParse(revlogCursor) ?? 0;
        for (final r in reviewLogs) {
          final rawId = r['id'];
          final parsedId = rawId is num
              ? rawId.toInt()
              : int.tryParse(rawId?.toString() ?? '');
          if (parsedId != null && parsedId > maxId) {
            maxId = parsedId;
          }
        }
        final nextCursor = maxId.toString();
        if (maxId > 0 && nextCursor != revlogCursor) {
          await _dbService.setSyncCursor(
            SupabaseConfig.entityReviewLog,
            nextCursor,
          );
          anyCursorAdvanced = true;
        }
      }

      if (examSubmissions.isNotEmpty) {
        final maxHlc = examSubmissions
            .map((s) => s['updated_at_hlc'] as String? ?? '')
            .reduce((a, b) => a.compareTo(b) > 0 ? a : b);
        if (maxHlc.isNotEmpty && maxHlc != examCursor) {
          await _dbService.setSyncCursor(
            SupabaseConfig.entityExamSubmission,
            maxHlc,
          );
          anyCursorAdvanced = true;
        }
      }

      if (wrongQuestions.isNotEmpty) {
        final maxHlc = wrongQuestions
            .map((w) => w['updated_at_hlc'] as String? ?? '')
            .reduce((a, b) => a.compareTo(b) > 0 ? a : b);
        if (maxHlc.isNotEmpty && maxHlc != wrongCursor) {
          await _dbService.setSyncCursor(
            SupabaseConfig.entityWrongQuestion,
            maxHlc,
          );
          anyCursorAdvanced = true;
        }
      }

      if (userMedia.isNotEmpty) {
        final maxHlc = userMedia
            .map((m) => m['updated_at_hlc'] as String? ?? '')
            .reduce((a, b) => a.compareTo(b) > 0 ? a : b);
        if (maxHlc.isNotEmpty && maxHlc != mediaCursor) {
          await _dbService.setSyncCursor(
            SupabaseConfig.entityUserMedia,
            maxHlc,
          );
          anyCursorAdvanced = true;
        }
      }

      if (userSettings.isNotEmpty) {
        final maxHlc = userSettings
            .map((s) => s['updated_at_hlc'] as String? ?? '')
            .reduce((a, b) => a.compareTo(b) > 0 ? a : b);
        if (maxHlc.isNotEmpty && maxHlc != settingsCursor) {
          await _dbService.setSyncCursor(
            SupabaseConfig.entityUserSettings,
            maxHlc,
          );
          anyCursorAdvanced = true;
        }
      }

      totalPulled +=
          decks.length +
          cards.length +
          reviewLogs.length +
          grammarProgress.length +
          examSubmissions.length +
          wrongQuestions.length +
          userMedia.length +
          userSettings.length;

      final hasMore =
          decks.length >= batchLimit ||
          cards.length >= batchLimit ||
          reviewLogs.length >= batchLimit ||
          grammarProgress.length >= batchLimit ||
          examSubmissions.length >= batchLimit ||
          wrongQuestions.length >= batchLimit ||
          userMedia.length >= batchLimit ||
          userSettings.length >= batchLimit;

      if (!hasMore || !anyCursorAdvanced) break;
    }

    return totalPulled;
  }

  // --- Sparse Sync Operations (On-Demand Fetching) ---

  /// Fetches online exam catalog metadata from Supabase and caches it into Drift SQLite.
  Future<List<ExamPaperModel>> fetchExamCatalogOnline({
    ExamCategory? category,
    String? level,
  }) async {
    try {
      final params = <String, dynamic>{};
      if (category != null) {
        params[SupabaseConfig.paramCategory] = category.code;
      }
      if (level != null) {
        params[SupabaseConfig.paramLevel] = level;
      }

      final response = await _client.rpc(
        SupabaseConfig.rpcFetchExamCatalog,
        params: params,
      );

      final list = (response as List<dynamic>?) ?? [];
      final papers = list.map((item) {
        final map = Map<String, dynamic>.from(item as Map);
        return ExamPaperModel.fromJson(map);
      }).toList();

      final pruneMissing = category == null && level == null;
      final localPapers = await _dbService.getExamCatalog(
        category: category,
        level: level,
      );
      final localById = {for (final p in localPapers) p.id: p};
      final staleDownloadedIds = <String>[
        for (final remote in papers)
          if ((localById[remote.id]?.isDownloaded ?? false) &&
              remote.version > (localById[remote.id]?.version ?? 0))
            remote.id,
      ];

      if (papers.isNotEmpty) {
        await _dbService.saveExamCatalog(papers, pruneMissing: pruneMissing);
      }

      for (final staleId in staleDownloadedIds) {
        try {
          await downloadExamPaperOffline(staleId);
        } catch (_) {
          // Best-effort refresh; keep existing offline exam intact.
        }
      }

      return await _dbService.getExamCatalog(category: category, level: level);
    } catch (_) {
      // Fall back to local cached catalog
      return _dbService.getExamCatalog(category: category, level: level);
    }
  }

  /// Resolves outbox mutation IDs responsible for a Postgres 23503 FK violation
  /// against `exam_papers` so stale local rows do not deadlock sync.
  Future<List<String>> _findFkOrphanOutboxIds(
    List<SyncOutboxData> batch,
    String errorMessage,
  ) async {
    String? entityType;
    for (final entry in _fkTableToEntityType.entries) {
      if (errorMessage.contains(entry.key)) {
        entityType = entry.value;
        break;
      }
    }
    if (entityType == null) return const [];

    final candidates = batch
        .where((item) => item.entityType == entityType)
        .toList();
    if (candidates.isEmpty) return const [];

    final missingExamOrphans = <String>[];
    for (final item in candidates) {
      try {
        final payload = jsonDecode(item.payloadJson) as Map<String, dynamic>;
        final examId = payload['exam_id'] as String?;
        if (examId == null ||
            examId.isEmpty ||
            await _dbService.getExamPaperById(examId) == null) {
          missingExamOrphans.add(item.id);
        }
      } catch (_) {
        missingExamOrphans.add(item.id);
      }
    }

    if (missingExamOrphans.isNotEmpty) return missingExamOrphans;
    return candidates.map((item) => item.id).toList();
  }

  /// Downloads full questions & sections for an exam paper on-demand and saves into SQLite.
  Future<ExamPaperModel> downloadExamPaperOffline(String examId) async {
    final response = await _client.rpc(
      SupabaseConfig.rpcDownloadExamPaper,
      params: {SupabaseConfig.paramExamId: examId},
    );

    final respMap = response is Map<String, dynamic>
        ? response
        : (response is String
              ? jsonDecode(response) as Map<String, dynamic>
              : <String, dynamic>{});

    final details = ExamPaperDetailsDto.fromJson(respMap);
    final paper = details.paper.copyWith(isDownloaded: true);

    await _dbService.saveExamPaperWithQuestions(
      paper,
      details.sections,
      details.questions,
    );
    await _cacheExamMediaOffline(details.questions);
    return paper;
  }

  Future<void> _cacheExamMediaOffline(List<ExamQuestionModel> questions) async {
    await ExamMediaHelper.cacheMediaKeys(
      ExamMediaHelper.extractMediaKeys(questions),
    );
  }

  /// Executes a full synchronization cycle: Push local outbox -> Pull remote deltas.
  Future<SyncResult> sync() async {
    if (_client.currentUser == null) {
      return SyncResult.unauthenticated();
    }

    try {
      final pushedCount = await pushMutations();
      final pulledCount = await pullDeltas();

      // Binary media transfer with Supabase Storage
      final mediaSummary = await _mediaSyncService.syncMedia(
        userId: _client.currentUser?.id,
      );

      return SyncResult.success(
        pushed: pushedCount,
        pulled: pulledCount,
        mediaUploaded: mediaSummary.uploadedCount,
        mediaDownloaded: mediaSummary.downloadedCount,
      );
    } on SocketException {
      return SyncResult.offline();
    } on TimeoutException {
      return SyncResult.offline();
    } on AuthException catch (e, st) {
      ErrorLogger.instance.captureException(
        e,
        stackTrace: st,
        context: 'SupabaseSyncEngine.sync (AuthException)',
        severity: ErrorSeverity.warning,
      );
      return SyncResult.failure('${SupabaseConfig.errAuthPrefix}${e.message}');
    } catch (e, st) {
      final errStr = e.toString().toLowerCase();
      if (errStr.contains('socket') ||
          errStr.contains('network') ||
          errStr.contains('connection refused') ||
          errStr.contains('failed host lookup') ||
          errStr.contains('clientexception')) {
        return SyncResult.offline();
      }
      ErrorLogger.instance.captureException(
        e,
        stackTrace: st,
        context: 'SupabaseSyncEngine.sync (Unexpected failure)',
        severity: ErrorSeverity.error,
      );
      return SyncResult.failure(e.toString());
    }
  }
}
