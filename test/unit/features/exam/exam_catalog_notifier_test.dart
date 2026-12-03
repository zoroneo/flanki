import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flanki/core/database/app_database.dart';
import 'package:flanki/core/database/database_service.dart';
import 'package:flanki/core/sync/supabase_sync_engine.dart';
import 'package:flanki/features/exam/data/exam_repository.dart';
import 'package:flanki/features/exam/models/exam_models.dart';
import 'package:flanki/features/exam/providers/exam_catalog_notifier.dart';

import '../../../helpers/virtual_sync_cluster.dart';

class _ControllableExamRepository extends ExamRepository {
  Completer<ExamPaperModel>? pendingDownload;
  int downloadCallCount = 0;

  _ControllableExamRepository({
    required super.dbService,
    required super.syncEngine,
  });

  @override
  Future<ExamPaperModel> downloadExamOffline(String examId) {
    downloadCallCount++;
    if (pendingDownload != null) {
      return pendingDownload!.future;
    }
    return super.downloadExamOffline(examId);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase db;
  late DatabaseService dbService;
  late MockSupabaseCloudHub cloudHub;
  late SupabaseSyncEngine syncEngine;
  late _ControllableExamRepository repo;
  late ProviderContainer container;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    dbService = DatabaseService.forTest(db);
    dbService.configureNodeId('test_catalog_node');
    await dbService.init();

    cloudHub = MockSupabaseCloudHub();
    syncEngine = SupabaseSyncEngine(rpcClient: cloudHub, dbService: dbService);
    repo = _ControllableExamRepository(
      dbService: dbService,
      syncEngine: syncEngine,
    );

    final paper = ExamPaperModel(
      id: 'toeic_test_01',
      title: 'ETS TOEIC 2024 - Test 01',
      category: ExamCategory.toeic,
      level: '750+',
      durationMinutes: 120,
      totalQuestions: 200,
      isDownloaded: false,
      createdAt: DateTime.utc(2026, 1, 1),
      updatedAt: DateTime.utc(2026, 1, 1),
    );
    await dbService.saveExamCatalog([paper]);

    container = ProviderContainer(
      overrides: [examRepositoryProvider.overrideWithValue(repo)],
    );
  });

  tearDown(() async {
    container.dispose();
    await dbService.close();
  });

  group('ExamCatalogNotifier downloadExam', () {
    test(
      'tracks downloadingIds while in-flight, blocks duplicate calls, and clears on completion',
      () async {
        // Trigger initial build & let microtask catalog load complete
        container.read(examCatalogProvider);
        await Future<void>.delayed(const Duration(milliseconds: 50));

        final notifier = container.read(examCatalogProvider.notifier);
        final completer = Completer<ExamPaperModel>();
        repo.pendingDownload = completer;

        final future1 = notifier.downloadExam('toeic_test_01');
        // Duplicate call while already downloading should be ignored
        final future2 = notifier.downloadExam('toeic_test_01');

        expect(repo.downloadCallCount, equals(1));
        expect(
          container.read(examCatalogProvider).downloadingIds,
          contains('toeic_test_01'),
        );

        completer.complete(
          ExamPaperModel(
            id: 'toeic_test_01',
            title: 'ETS TOEIC 2024 - Test 01',
            category: ExamCategory.toeic,
            level: '750+',
            durationMinutes: 120,
            totalQuestions: 200,
            isDownloaded: true,
            createdAt: DateTime.utc(2026, 1, 1),
            updatedAt: DateTime.utc(2026, 1, 1),
          ),
        );
        await Future.wait([future1, future2]);

        final finalState = container.read(examCatalogProvider);
        expect(finalState.downloadingIds, isEmpty);
        expect(
          finalState.papers
              .firstWhere((p) => p.id == 'toeic_test_01')
              .isDownloaded,
          isTrue,
        );
      },
    );

    test('clears downloadingIds and sets error when download fails', () async {
      container.read(examCatalogProvider);
      await Future<void>.delayed(const Duration(milliseconds: 50));

      final notifier = container.read(examCatalogProvider.notifier);
      final completer = Completer<ExamPaperModel>();
      repo.pendingDownload = completer;

      final future = notifier.downloadExam('toeic_test_01');
      expect(
        container.read(examCatalogProvider).downloadingIds,
        contains('toeic_test_01'),
      );

      completer.completeError(Exception('Network timeout'));
      await future;

      final finalState = container.read(examCatalogProvider);
      expect(finalState.downloadingIds, isEmpty);
      expect(
        finalState.error,
        startsWith(ExamCatalogNotifier.errExamDownloadPrefix),
      );
    });
  });
}
