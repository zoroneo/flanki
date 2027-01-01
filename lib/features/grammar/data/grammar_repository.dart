import 'dart:async';
import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/config/app_config.dart';
import '../../../core/config/supabase_config.dart';
import '../../../core/database/app_database.dart';
import '../../../core/database/data_change_bus.dart';
import '../../../core/database/database_service.dart';
import '../models/grammar_models.dart';

part 'grammar_repository.g.dart';

@Riverpod(keepAlive: true)
GrammarRepository grammarRepository(Ref ref) {
  final db = DatabaseService.instance.db;
  final repo = GrammarRepository(db);
  ref.onDispose(repo.dispose);
  return repo;
}

final grammarProgressChangesProvider = StreamProvider<int>((ref) {
  final repo = ref.watch(grammarRepositoryProvider);
  return repo.changes;
});

final grammarBookmarksProvider =
    NotifierProvider<GrammarBookmarksNotifier, Set<String>>(
      GrammarBookmarksNotifier.new,
    );

class GrammarBookmarksNotifier extends Notifier<Set<String>> {
  @override
  Set<String> build() {
    final repo = ref.watch(grammarRepositoryProvider);
    Future.microtask(() async {
      await repo.init();
      if (ref.mounted) {
        state = repo.bookmarkedUnitIds;
      }
    });
    return repo.bookmarkedUnitIds;
  }

  Future<void> toggle(String unitId) async {
    final updated = Set<String>.from(state);
    if (!updated.add(unitId)) {
      updated.remove(unitId);
    }
    state = Set.unmodifiable(updated);
    final repo = ref.read(grammarRepositoryProvider);
    await repo.toggleUnitBookmark(unitId);
  }
}

class GrammarRepository {
  final AppDatabase _db;
  final FlutterSecureStorage _storage;

  // In-memory cache keyed by "unitId:exerciseId" for zero-latency synchronous reads
  final Map<String, GrammarProgressModel> _cache = {};
  final Set<String> _bookmarkedUnitIds = {};
  final StreamController<int> _changesController =
      StreamController<int>.broadcast();
  StreamSubscription<DataScope>? _dataChangeSub;
  int _revision = 0;
  bool _isInitialized = false;

  GrammarRepository(this._db, {FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage() {
    _dataChangeSub = DataChangeBus.instance.stream.listen((scope) {
      if (scope == DataScope.all || scope == DataScope.grammar) {
        unawaited(reloadFromDb());
      }
    });
  }

  Stream<int> get changes => _changesController.stream;

  void _notifyChanged() {
    if (!_changesController.isClosed) {
      _changesController.add(++_revision);
    }
  }

  void clearMemoryCache() {
    _cache.clear();
    _isInitialized = false;
    _notifyChanged();
    DatabaseService.instance.onMutationEnqueued?.call();
  }

  void dispose() {
    _dataChangeSub?.cancel();
    _changesController.close();
  }

  String _cacheKey(String unitId, String exerciseId) =>
      '$unitId${GrammarConstants.cacheKeySeparator}$exerciseId';

  Set<String> get bookmarkedUnitIds => Set.unmodifiable(_bookmarkedUnitIds);

  bool isUnitBookmarked(String unitId) => _bookmarkedUnitIds.contains(unitId);

  Future<void> toggleUnitBookmark(String unitId) async {
    if (_bookmarkedUnitIds.contains(unitId)) {
      _bookmarkedUnitIds.remove(unitId);
    } else {
      _bookmarkedUnitIds.add(unitId);
    }
    try {
      await _storage.write(
        key: AppConfig.storageKeyGrammarBookmarks,
        value: jsonEncode(_bookmarkedUnitIds.toList()),
      );
    } catch (_) {}
  }

  /// Preload all progress entries into memory cache
  Future<void> init() async {
    if (_isInitialized) return;
    await reloadFromDb();
    try {
      final rawBookmarks = await _storage.read(
        key: AppConfig.storageKeyGrammarBookmarks,
      );
      if (rawBookmarks != null && rawBookmarks.isNotEmpty) {
        final decoded = jsonDecode(rawBookmarks);
        if (decoded is List) {
          _bookmarkedUnitIds
            ..clear()
            ..addAll(decoded.map((e) => e.toString()));
        }
      }
    } catch (_) {}
  }

  /// Reloads all non-deleted grammar progress entries from SQLite into memory cache.
  Future<void> reloadFromDb() async {
    try {
      final entries = await (_db.select(
        _db.grammarProgressEntries,
      )..where((tbl) => tbl.isDeleted.equals(false))).get();
      _cache.clear();
      for (final entry in entries) {
        final model = _toModel(entry);
        _cache[_cacheKey(model.unitId, model.exerciseId)] = model;
      }
      _isInitialized = true;
      _notifyChanged();
    } catch (_) {
      // Ignore if database has been closed during test teardown.
    }
  }

  /// Synchronous retrieval of a single exercise's progress
  GrammarProgressModel? getProgress(String unitId, String exerciseId) {
    return _cache[_cacheKey(unitId, exerciseId)];
  }

  /// Get all progress entries for a specific unit
  List<GrammarProgressModel> getUnitProgressList(String unitId) {
    return _cache.values.where((p) => p.unitId == unitId).toList();
  }

  /// Calculate unit mastery and review summary with dynamic [totalExercises]
  /// (defaults to fallback only when caller does not supply unit count)
  UnitProgressSummary getUnitSummary(
    String unitId, {
    int totalExercises = GrammarConstants.defaultExercisesPerUnitFallback,
  }) {
    final list = getUnitProgressList(unitId);
    int completed = 0;
    int ghosts = 0;
    int dues = 0;
    double totalStabilityRatio = 0.0;

    for (final p in list) {
      if (p.isCompleted) completed++;
      if (p.isGhost) ghosts++;
      if (p.isDue) dues++;

      // Mastery: capped at masteryStabilityCapDays = 100%
      final itemMastery =
          (p.stability / GrammarConstants.masteryStabilityCapDays).clamp(
            0.0,
            1.0,
          ) *
          100.0;
      totalStabilityRatio += itemMastery;
    }

    final mastery = totalExercises > 0
        ? (totalStabilityRatio / totalExercises).clamp(0.0, 100.0)
        : 0.0;

    return UnitProgressSummary(
      unitId: unitId,
      totalExercises: totalExercises,
      completedCount: completed,
      ghostCount: ghosts,
      dueCount: dues,
      masteryPercentage: mastery,
    );
  }

  /// Whether every exercise in [lesson] has been completed without an active Ghost flag.
  bool isMicroLessonCompleted(String unitId, GrammarMicroLesson lesson) {
    if (lesson.exerciseIds.isEmpty) return false;
    for (final exId in lesson.exerciseIds) {
      final p = getProgress(unitId, exId);
      if (p == null || !p.isCompleted || p.isGhost) return false;
    }
    return true;
  }

  /// Counts how many micro-lessons in [unit] are completed.
  int countCompletedMicroLessons(GrammarUnit unit) =>
      unit.microLessons.where((ml) => isMicroLessonCompleted(unit.unitId, ml)).length;

  /// Picks the first incomplete non-reference unit sorted by level then unitId.
  GrammarUnit? getNextRecommendedUnit(List<GrammarUnit> units) {
    final candidates = units.where((u) => !u.isReferenceOnly).toList()
      ..sort((a, b) {
        final byLevel = a.level.index.compareTo(b.level.index);
        if (byLevel != 0) return byLevel;
        return a.unitId.compareTo(b.unitId);
      });
    if (candidates.isEmpty) return null;
    for (final unit in candidates) {
      final summary = getUnitSummary(
        unit.unitId,
        totalExercises: unit.totalExercises,
      );
      if (summary.completedCount < unit.totalExercises) {
        return unit;
      }
    }
    return candidates.first;
  }

  /// Save or update an exercise progress entry (in-memory + SQLite)
  Future<void> saveProgress(GrammarProgressModel model) async {
    // 1. Update in-memory cache immediately
    _cache[_cacheKey(model.unitId, model.exerciseId)] = model;

    final hlcStr = DatabaseService.instance.advanceHlc().pack();

    // 2. Persist to SQLite + SyncOutbox in transaction
    await _db.transaction(() async {
      final companion = GrammarProgressEntriesCompanion(
        unitId: Value(model.unitId),
        exerciseId: Value(model.exerciseId),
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
        updatedAt: Value(DateTime.now().toUtc()),
        updatedAtHlc: Value(hlcStr),
        isDeleted: const Value(false),
      );

      await _db
          .into(_db.grammarProgressEntries)
          .insertOnConflictUpdate(companion);

      await _db
          .into(_db.syncOutbox)
          .insertOnConflictUpdate(
            SyncOutboxCompanion.insert(
              id: IdHelper.outboxId(
                prefix: 'grammar',
                entityId: '${model.unitId}_${model.exerciseId}',
                hlc: hlcStr,
              ),
              entityType: SupabaseConfig.entityGrammarProgress,
              entityId: '${model.unitId}_${model.exerciseId}',
              operation: SupabaseConfig.opUpsert,
              payloadJson: jsonEncode(model.toJson()),
              hlc: hlcStr,
            ),
          );
    });
    _notifyChanged();
    DatabaseService.instance.onMutationEnqueued?.call();
  }

  Iterable<GrammarProgressModel> _activeValues([Set<String>? validUnitIds]) {
    if (validUnitIds == null || validUnitIds.isEmpty) {
      return _cache.values;
    }
    return _cache.values.where((p) => validUnitIds.contains(p.unitId));
  }

  /// Get all active Ghost reviews across all (or [validUnitIds]) units
  List<GrammarProgressModel> getAllGhosts({Set<String>? validUnitIds}) {
    return _activeValues(validUnitIds).where((p) => p.isGhost).toList();
  }

  /// Get all Due reviews across all (or [validUnitIds]) units
  List<GrammarProgressModel> getAllDue({Set<String>? validUnitIds}) {
    return _activeValues(validUnitIds).where((p) => p.isDue).toList();
  }

  int countCompleted({Set<String>? validUnitIds}) =>
      _activeValues(validUnitIds).where((p) => p.isCompleted).length;

  int countGhosts({Set<String>? validUnitIds}) =>
      _activeValues(validUnitIds).where((p) => p.isGhost).length;

  int countDue({Set<String>? validUnitIds}) =>
      _activeValues(validUnitIds).where((p) => p.isDue).length;

  /// Total count of completed exercises across all units
  int get totalCompletedCount => countCompleted();

  /// Total count of active ghosts across all units
  int get totalGhostCount => countGhosts();

  /// Total count of due items across all units
  int get totalDueCount => countDue();

  /// Clear all progress for a unit (e.g. user chooses to reset unit)
  Future<void> resetUnit(String unitId) async {
    final toRemove = _cache.values.where((v) => v.unitId == unitId).toList();
    _cache.removeWhere((k, v) => v.unitId == unitId);

    await _db.transaction(() async {
      await _softDeleteAndEnqueue(toRemove);
    });
    _notifyChanged();
    DatabaseService.instance.onMutationEnqueued?.call();
  }

  /// Soft-deletes orphan progress records whose [unitId] is no longer in [validUnitIds].
  Future<int> pruneStaleUnits(Set<String> validUnitIds) async {
    if (validUnitIds.isEmpty) return 0;
    final stale = _cache.values
        .where((v) => !validUnitIds.contains(v.unitId))
        .toList();
    if (stale.isEmpty) return 0;

    _cache.removeWhere((_, v) => !validUnitIds.contains(v.unitId));

    await _db.transaction(() async {
      await _softDeleteAndEnqueue(stale);
    });
    _notifyChanged();
    DatabaseService.instance.onMutationEnqueued?.call();
    return stale.length;
  }

  Future<void> _softDeleteAndEnqueue(List<GrammarProgressModel> entries) async {
    for (final entry in entries) {
      final entryHlc = DatabaseService.instance.advanceHlc().pack();
      await (_db.update(_db.grammarProgressEntries)..where(
            (tbl) =>
                tbl.unitId.equals(entry.unitId) &
                tbl.exerciseId.equals(entry.exerciseId),
          ))
          .write(
            GrammarProgressEntriesCompanion(
              isDeleted: const Value(true),
              updatedAtHlc: Value(entryHlc),
            ),
          );

      await _db
          .into(_db.syncOutbox)
          .insertOnConflictUpdate(
            SyncOutboxCompanion.insert(
              id: IdHelper.outboxId(
                prefix: 'grammar_del',
                entityId: '${entry.unitId}_${entry.exerciseId}',
                hlc: entryHlc,
              ),
              entityType: SupabaseConfig.entityGrammarProgress,
              entityId: '${entry.unitId}_${entry.exerciseId}',
              operation: SupabaseConfig.opDelete,
              payloadJson: jsonEncode(
                GrammarUnitDeletePayload(
                  unitId: entry.unitId,
                  exerciseId: entry.exerciseId,
                ).toJson(),
              ),
              hlc: entryHlc,
            ),
          );
    }
  }

  GrammarProgressModel _toModel(GrammarProgressEntry entry) {
    return GrammarProgressModel(
      unitId: entry.unitId,
      exerciseId: entry.exerciseId,
      stability: entry.stability,
      difficulty: entry.difficulty,
      due: entry.due,
      lastStudied: entry.lastStudied,
      reps: entry.reps,
      lapses: entry.lapses,
      state: entry.state,
      isGhost: entry.isGhost,
      isCompleted: entry.isCompleted,
      lastUserAnswer: entry.lastUserAnswer,
      updatedAt: entry.updatedAt,
    );
  }
}
