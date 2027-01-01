import 'dart:io';

import 'package:drift/native.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flanki/core/database/app_database.dart';
import 'package:flanki/core/database/database_service.dart';
import 'package:flanki/core/sync/supabase_sync_engine.dart';
import 'package:flanki/features/exam/data/exam_draft_service.dart';
import 'package:flanki/features/exam/data/exam_repository.dart';
import 'package:flanki/features/exam/models/exam_models.dart';
import 'package:flanki/features/exam/providers/exam_session_notifier.dart';
import 'package:flanki/l10n/generated/app_localizations.dart';

import '../../../helpers/virtual_sync_cluster.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase db;
  late DatabaseService dbService;
  late MockSupabaseCloudHub cloudHub;
  late SupabaseSyncEngine syncEngine;
  late ExamRepository repo;
  late Directory tempDraftDir;
  late ExamDraftService draftService;
  late ProviderContainer container;

  setUp(() async {
    tempDraftDir = Directory.systemTemp.createTempSync(
      'exam_session_draft_test_',
    );
    draftService = ExamDraftService(overrideDir: tempDraftDir);

    db = AppDatabase(NativeDatabase.memory());
    dbService = DatabaseService.forTest(db);
    dbService.configureNodeId('test_notifier_node');
    await dbService.init();

    cloudHub = MockSupabaseCloudHub();
    syncEngine = SupabaseSyncEngine(rpcClient: cloudHub, dbService: dbService);

    repo = ExamRepository(dbService: dbService, syncEngine: syncEngine);

    // Pre-populate test exam fixture
    await dbService.saveExamPaperWithQuestions(
      ExamPaperModel(
        id: 'jlpt_n3_mock_01',
        title: 'JLPT N3 Mock Exam 01',
        category: ExamCategory.jlpt,
        level: 'N3',
        durationMinutes: 30,
        totalQuestions: 3,
        passingScore: 60,
        isDownloaded: true,
        createdAt: DateTime(2026),
        updatedAt: DateTime(2026),
      ),
      const [
        ExamSectionModel(
          id: 'sec_01',
          examId: 'jlpt_n3_mock_01',
          title: 'Vocabulary',
          orderIndex: 0,
        ),
        ExamSectionModel(
          id: 'sec_02',
          examId: 'jlpt_n3_mock_01',
          title: 'Grammar',
          orderIndex: 1,
        ),
      ],
      const [
        ExamQuestionModel(
          id: 'q_01',
          examId: 'jlpt_n3_mock_01',
          sectionId: 'sec_01',
          questionNumber: 1,
          questionText: 'Q1',
          options: [
            ExamQuestionOption(id: 'A', text: 'A'),
            ExamQuestionOption(id: 'B', text: 'B'),
          ],
          correctAnswer: 'A',
          points: 10,
        ),
        ExamQuestionModel(
          id: 'q_02',
          examId: 'jlpt_n3_mock_01',
          sectionId: 'sec_01',
          questionNumber: 2,
          questionText: 'Q2',
          options: [
            ExamQuestionOption(id: 'A', text: 'A'),
            ExamQuestionOption(id: 'B', text: 'B'),
          ],
          correctAnswer: 'B',
          points: 10,
        ),
        ExamQuestionModel(
          id: 'q_03',
          examId: 'jlpt_n3_mock_01',
          sectionId: 'sec_02',
          questionNumber: 3,
          questionText: 'Q3',
          options: [
            ExamQuestionOption(id: 'A', text: 'A'),
            ExamQuestionOption(id: 'C', text: 'C'),
          ],
          correctAnswer: 'A',
          points: 10,
        ),
      ],
    );

    container = ProviderContainer(
      overrides: [
        examRepositoryProvider.overrideWithValue(repo),
        examDraftServiceProvider.overrideWithValue(draftService),
      ],
    );
    container.listen(examSessionProvider, (_, _) {});
  });

  tearDown(() async {
    container.dispose();
    await dbService.close();
    if (tempDraftDir.existsSync()) {
      for (var i = 0; i < 5; i++) {
        try {
          tempDraftDir.deleteSync(recursive: true);
          break;
        } on PathAccessException {
          await Future<void>.delayed(const Duration(milliseconds: 20));
        }
      }
    }
  });

  group('ExamSessionNotifier Unit Tests', () {
    test(
      'initSession loads paper, sections, questions and starts timer',
      () async {
        final notifier = container.read(examSessionProvider.notifier);
        await notifier.initSession('jlpt_n3_mock_01');

        final state = container.read(examSessionProvider);
        expect(state.isLoading, isFalse);
        expect(state.error, isNull);
        expect(state.paper, isNotNull);
        expect(state.paper!.id, equals('jlpt_n3_mock_01'));
        expect(state.sections.length, equals(2));
        expect(state.questions.length, equals(3));
        expect(state.currentIndex, equals(0));
        expect(state.remainingSeconds, equals(30 * 60));
        expect(state.totalDurationSeconds, equals(30 * 60));
        expect(state.isFinished, isFalse);
      },
    );

    test(
      'selectAnswer, toggleFlag, navigation update state appropriately',
      () async {
        final notifier = container.read(examSessionProvider.notifier);
        await notifier.initSession('jlpt_n3_mock_01');

        // Select answer for question 1
        final q1Id = container.read(examSessionProvider).questions[0].id;
        notifier.selectAnswer(q1Id, 'A');
        expect(
          container.read(examSessionProvider).selectedAnswers[q1Id],
          equals('A'),
        );
        expect(container.read(examSessionProvider).answeredCount, equals(1));

        // Toggle flag
        notifier.toggleFlag(q1Id);
        expect(
          container.read(examSessionProvider).flaggedQuestionIds.contains(q1Id),
          isTrue,
        );
        notifier.toggleFlag(q1Id);
        expect(
          container.read(examSessionProvider).flaggedQuestionIds.contains(q1Id),
          isFalse,
        );

        // Navigation
        notifier.nextQuestion();
        expect(container.read(examSessionProvider).currentIndex, equals(1));
        notifier.prevQuestion();
        expect(container.read(examSessionProvider).currentIndex, equals(0));
        notifier.jumpTo(2);
        expect(container.read(examSessionProvider).currentIndex, equals(2));
      },
    );

    test(
      'submitExam grades accurately and produces wrong questions list',
      () async {
        final notifier = container.read(examSessionProvider.notifier);
        await notifier.initSession('jlpt_n3_mock_01');

        // Answer 1 question correctly, 2 incorrectly
        final questions = container.read(examSessionProvider).questions;
        final q1 = questions[0]; // q1 correct is 'A'
        final q2 = questions[1]; // q2 correct is 'B'
        final q3 = questions[2]; // q3 correct is 'A'

        notifier.selectAnswer(q1.id, 'A'); // Correct (+10)
        notifier.selectAnswer(q2.id, 'A'); // Incorrect (user: A, correct: B)
        notifier.selectAnswer(q3.id, 'C'); // Incorrect (user: C, correct: A)

        await notifier.submitExam();

        final state = container.read(examSessionProvider);
        expect(state.isFinished, isTrue);
        expect(state.isSubmitting, isFalse);
        expect(state.submission, isNotNull);

        final sub = state.submission!;
        expect(sub.totalCorrect, equals(1));
        expect(sub.score, equals(10));
        expect(sub.totalQuestions, equals(3));
        expect(sub.isPassed, isFalse);

        // 2 questions wrong
        expect(state.wrongQuestions.length, equals(2));
        final wrongQ2 = state.wrongQuestions.firstWhere(
          (w) => w.questionId == q2.id,
        );
        expect(wrongQ2.userAnswer, equals('A'));
        expect(wrongQ2.status, equals(WrongQuestionStatus.newQuestion));

        // Check persisted into repository
        final submissions = await repo.getSubmissions('jlpt_n3_mock_01');
        expect(submissions.length, equals(1));
        expect(submissions.first.id, equals(sub.id));

        final wrongInDb = await repo.getWrongQuestions(
          examId: 'jlpt_n3_mock_01',
        );
        expect(wrongInDb.length, equals(2));
      },
    );

    test(
      'initSession with non-existent exam sets structured error code',
      () async {
        final notifier = container.read(examSessionProvider.notifier);
        await notifier.initSession('non_existent_id');

        final state = container.read(examSessionProvider);
        expect(state.isLoading, isFalse);
        expect(state.error, equals(ExamSessionNotifier.errExamNotFound));

        final l10nEn = await AppLocalizations.delegate.load(const Locale('en'));
        final l10nVi = await AppLocalizations.delegate.load(const Locale('vi'));
        expect(
          state.getLocalizedError(l10nEn),
          'Exam paper not found or deleted.',
        );
        expect(
          state.getLocalizedError(l10nVi),
          'Đề thi không tồn tại hoặc đã bị xóa.',
        );
      },
    );

    test(
      'submitExam with unanswered questions stores empty string in userAnswer',
      () async {
        final notifier = container.read(examSessionProvider.notifier);
        await notifier.initSession('jlpt_n3_mock_01');

        // Leave all unanswered
        await notifier.submitExam();

        final state = container.read(examSessionProvider);
        expect(state.isFinished, isTrue);
        expect(state.wrongQuestions.length, equals(3));
        for (final w in state.wrongQuestions) {
          expect(
            w.userAnswer,
            equals(''),
          ); // Empty string, no hardcoded Vietnamese!
        }
      },
    );

    test(
      'togglePause saves draft, resumeDraft restores answers, and drill auto-masters right answers',
      () async {
        final notifier = container.read(examSessionProvider.notifier);
        await notifier.initSession('jlpt_n3_mock_01');
        notifier.selectAnswer('q_01', 'A');
        notifier.togglePause();
        expect(container.read(examSessionProvider).isPaused, isTrue);

        // Wait for unawaited draft write to finish before resuming.
        for (var i = 0; i < 20; i++) {
          final saved = await draftService.loadDraft('jlpt_n3_mock_01');
          if (saved != null && saved.selectedAnswers['q_01'] == 'A') break;
          await Future<void>.delayed(const Duration(milliseconds: 10));
        }

        // Resume into fresh container / session call
        await notifier.initSession(
          'jlpt_n3_mock_01',
          config: const ExamLaunchConfig(resumeDraft: true),
        );
        expect(
          container.read(examSessionProvider).selectedAnswers['q_01'],
          equals('A'),
        );

        // Submit with q_01 right and q_02/q_03 wrong -> creates 2 wrong notebook entries
        await notifier.submitExam();
        final wrongsBefore = await repo.getWrongQuestions(
          examId: 'jlpt_n3_mock_01',
        );
        expect(wrongsBefore.length, equals(2));

        // Drill q_02 and answer correctly ('B' -> check actual correct answer in DB)
        final qs = await repo.getExamQuestions('jlpt_n3_mock_01');
        final q2 = qs.firstWhere((q) => q.id == 'q_02');
        notifier.initWrongNotebookDrill([q2]);
        notifier.selectAnswer(q2.id, q2.correctAnswer);
        await notifier.submitExam();

        final wrongsAfter = await repo.getWrongQuestions(
          examId: 'jlpt_n3_mock_01',
        );
        final wQ2 = wrongsAfter.firstWhere((w) => w.questionId == 'q_02');
        expect(wQ2.status, equals(WrongQuestionStatus.mastered));
      },
    );
  });
}
