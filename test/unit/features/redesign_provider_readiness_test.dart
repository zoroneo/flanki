import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flanki/core/database/app_database.dart';
import 'package:flanki/core/database/database_service.dart';
import 'package:flanki/core/models/card.dart';
import 'package:flanki/core/models/deck.dart';
import 'package:flanki/core/sync/supabase_sync_engine.dart';
import 'package:flanki/features/browser/models/card_browser_state.dart';
import 'package:flanki/features/decks/providers/deck_notifier.dart';
import 'package:flanki/features/editor/providers/note_editor_notifier.dart';
import 'package:flanki/features/exam/data/exam_repository.dart';
import 'package:flanki/features/exam/models/exam_models.dart';
import 'package:flanki/features/exam/providers/exam_catalog_notifier.dart';
import 'package:flanki/features/exam/providers/exam_session_notifier.dart';
import 'package:flanki/features/exam/providers/wrong_notebook_notifier.dart';
import 'package:flanki/features/grammar/data/grammar_repository.dart';
import 'package:flanki/features/grammar/providers/grammar_session_notifier.dart';
import 'package:flanki/features/stats/providers/stats_notifier.dart';

import '../../helpers/virtual_sync_cluster.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Browser, Editor & Deck Sort State', () {
    test('CardBrowserState computes filter counts and sorts cards', () {
      final now = DateTime.now();
      final cards = [
        CardModel(
          id: 'c1',
          deckId: 'd1',
          front: 'Bravo',
          back: 'b',
          reps: 2,
          stability: 5.0,
          difficulty: 4.0,
          due: now.subtract(const Duration(hours: 1)),
          flag: CardFlag.green,
        ),
        const CardModel(
          id: 'c2',
          deckId: 'd1',
          front: 'Alpha',
          back: 'a',
          reps: 0,
          stability: 0.0,
          difficulty: 0.0,
          isSuspended: true,
        ),
      ];

      final state = CardBrowserState(
        allCards: cards,
        sortOption: CardSortOption.alphabetical,
      );

      expect(state.allCount, 2);
      expect(state.dueCount, 1);
      expect(state.newCount, 1);
      expect(state.flaggedCount, 1);
      expect(state.suspendedCount, 1);
      expect(state.filteredCards.map((c) => c.id).toList(), ['c2', 'c1']);
    });

    test(
      'NoteEditorNotifier tracks cloze count, char count, and sticky tags',
      () {
        final container = ProviderContainer();
        addTearDown(container.dispose);

        final notifier = container.read(noteEditorProvider.notifier);
        notifier.setNoteType(NoteType.cloze);
        notifier.setSelectedDeck('deck_1');
        notifier.addTag('ielts');
        notifier.addTag('academic');
        notifier.updateFrontMetrics('Remote {{c1::sensing}} and {{c2::data}}.');

        var state = container.read(noteEditorProvider);
        expect(state.clozeCardCount, 2);
        expect(state.frontCharCount, 40);
        expect(state.tags, ['ielts', 'academic']);

        notifier.toggleKeepDeckAndTags(true);
        notifier.resetAfterSave(defaultDeckId: 'deck_default');
        state = container.read(noteEditorProvider);
        expect(state.selectedDeckId, 'deck_1');
        expect(state.tags, ['ielts', 'academic']);

        notifier.toggleKeepDeckAndTags(false);
        notifier.resetAfterSave(defaultDeckId: 'deck_default');
        state = container.read(noteEditorProvider);
        expect(state.selectedDeckId, 'deck_default');
        expect(state.tags, isEmpty);
      },
    );

    test('sortedDeckListProvider sorts by dueDesc and titleAsc', () {
      const d1 = DeckModel(id: '1', title: 'Zeta', dueCount: 2);
      const d2 = DeckModel(id: '2', title: 'Alpha', dueCount: 10);
      final container = ProviderContainer(
        overrides: [
          deckListProvider.overrideWithValue([d1, d2]),
        ],
      );
      addTearDown(container.dispose);

      container
          .read(deckSortOptionProvider.notifier)
          .setOption(DeckSortOption.dueDesc);
      expect(container.read(sortedDeckListProvider).map((d) => d.id), [
        '2',
        '1',
      ]);

      container
          .read(deckSortOptionProvider.notifier)
          .setOption(DeckSortOption.titleAsc);
      expect(container.read(sortedDeckListProvider).map((d) => d.id), [
        '2',
        '1',
      ]);
    });
  });

  group('Stats, Grammar, Exam & WrongNotebook Integration', () {
    late AppDatabase db;
    late DatabaseService dbService;
    late ExamRepository examRepo;
    late GrammarRepository grammarRepo;
    late ProviderContainer container;

    setUp(() async {
      db = AppDatabase(NativeDatabase.memory());
      dbService = DatabaseService.forTest(db);
      await dbService.init();

      final cloudHub = MockSupabaseCloudHub();
      final syncEngine = SupabaseSyncEngine(
        rpcClient: cloudHub,
        dbService: dbService,
      );
      examRepo = ExamRepository(dbService: dbService, syncEngine: syncEngine);
      grammarRepo = GrammarRepository(db);
      await grammarRepo.init();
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
            sectionId: 'sec_01',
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
          examRepositoryProvider.overrideWithValue(examRepo),
          grammarRepositoryProvider.overrideWithValue(grammarRepo),
        ],
      );
    });

    tearDown(() async {
      container.dispose();
      await dbService.close();
    });

    test(
      'StatsNotifier computes card maturity breakdown and period filter',
      () async {
        final tempDir = await Directory.systemTemp.createTemp('stats_test_');
        addTearDown(() async {
          await DatabaseService.instance.close();
          if (tempDir.existsSync()) tempDir.deleteSync(recursive: true);
        });
        await DatabaseService.instance.init(
          customPath: '${tempDir.path}/stats.sqlite',
        );
        await DatabaseService.instance.saveCards([
          const CardModel(id: 'm1', deckId: 'd1', reps: 5, intervalDays: 30),
          const CardModel(id: 'l1', deckId: 'd1', reps: 2, intervalDays: 5),
          const CardModel(id: 'n1', deckId: 'd1', reps: 0, intervalDays: 0),
          const CardModel(
            id: 's1',
            deckId: 'd1',
            reps: 0,
            intervalDays: 0,
            isSuspended: true,
          ),
        ]);

        final statsNotifier = container.read(statsNotifierProvider.notifier);
        statsNotifier.setPeriod(StatsPeriod.days7);
        final stats = container.read(statsNotifierProvider);

        expect(stats.period, StatsPeriod.days7);
        expect(stats.matureCardsCount, 1);
        expect(stats.learningCardsCount, 1);
        expect(stats.newCardsCount, 1);
        expect(stats.totalTrackedCards, 3);
      },
    );

    test('GrammarSessionNotifier toggles exercise flag', () {
      final notifier = container.read(grammarSessionNotifierProvider.notifier);
      notifier.toggleExerciseFlag('ex_01');
      expect(
        container.read(grammarSessionNotifierProvider).flaggedExerciseIds,
        contains('ex_01'),
      );
      notifier.toggleExerciseFlag('ex_01');
      expect(
        container.read(grammarSessionNotifierProvider).flaggedExerciseIds,
        isEmpty,
      );
    });

    test(
      'ExamCatalog, WrongNotebook enrichment, and Drill mode work',
      () async {
        final sessionSub = container.listen(examSessionProvider, (_, _) {});
        addTearDown(sessionSub.close);
        final sessionNotifier = container.read(examSessionProvider.notifier);
        await sessionNotifier.initSession('jlpt_n3_mock_01');
        final questions = container.read(examSessionProvider).questions;
        sessionNotifier.selectAnswer(questions[0].id, 'A'); // correct
        sessionNotifier.selectAnswer(questions[1].id, 'A'); // wrong
        sessionNotifier.selectAnswer(questions[2].id, 'C'); // wrong
        await sessionNotifier.submitExam();

        final catalogNotifier = container.read(examCatalogProvider.notifier);
        await catalogNotifier.loadCatalog();
        final catalogState = container.read(examCatalogProvider);
        expect(catalogState.latestScores['jlpt_n3_mock_01'], 10);
        expect(catalogState.unresolvedWrongCount, 2);

        final wrongNotifier = container.read(wrongNotebookProvider.notifier);
        await wrongNotifier.loadNotebook();
        final wrongState = container.read(wrongNotebookProvider);
        expect(wrongState.totalCount, 2);
        expect(wrongState.newCount, 2);
        expect(wrongState.unmasteredCount, 2);
        expect(wrongState.allItems.first.question, isNotNull);
        expect(wrongState.allItems.first.examTitle, isNotEmpty);

        // Drill mode grades without writing fake submission
        final drillQuestions = wrongState.unmasteredItems
            .map((i) => i.question!)
            .toList();
        sessionNotifier.initWrongNotebookDrill(drillQuestions);
        expect(container.read(examSessionProvider).isDrillMode, isTrue);
        sessionNotifier.selectAnswer(
          drillQuestions.first.id,
          drillQuestions.first.correctAnswer,
        );
        await sessionNotifier.submitExam();
        expect(container.read(examSessionProvider).isFinished, isTrue);
        expect((await examRepo.getSubmissions('jlpt_n3_mock_01')).length, 1);
      },
    );
  });
}
