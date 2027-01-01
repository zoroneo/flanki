import 'package:flutter_test/flutter_test.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart';

import 'package:flanki/core/localization/shadcn_localizations_vi.dart';
import 'package:flanki/core/models/deck.dart';
import 'package:flanki/features/decks/ui/widgets/toeic_study_hub_banner.dart';
import 'package:flanki/features/grammar/models/grammar_models.dart';
import 'package:flanki/features/stats/providers/toeic_study_hub_provider.dart';
import 'package:flanki/features/stats/ui/widgets/toeic_study_hub_card.dart';
import 'package:flanki/l10n/generated/app_localizations.dart';
import 'package:flanki/router/app_router.dart';

DeckModel _deck(String id, String title, int dueCount) => DeckModel(
  id: id,
  title: title,
  description: '',
  dueCount: dueCount,
  newCount: 0,
  totalCount: 50,
);

Widget _wrap(Widget child, {double width = 320}) {
  return ShadcnApp(
    locale: const Locale('vi'),
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: const [
      ...AppLocalizations.localizationsDelegates,
      ShadcnLocalizationsViDelegate(),
    ],
    home: Scaffold(
      child: SingleChildScrollView(
        child: Center(
          child: SizedBox(width: width, child: child),
        ),
      ),
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('ToeicTargetBand', () {
    test('filters grammar levels per band', () {
      expect(
        ToeicTargetBand.band450.includesGrammarLevel(GrammarLevel.foundation),
        isTrue,
      );
      expect(
        ToeicTargetBand.band450.includesGrammarLevel(GrammarLevel.intermediate),
        isFalse,
      );
      expect(
        ToeicTargetBand.band650.includesGrammarLevel(GrammarLevel.intermediate),
        isTrue,
      );
      expect(
        ToeicTargetBand.band650.includesGrammarLevel(GrammarLevel.advanced),
        isFalse,
      );
      expect(
        ToeicTargetBand.band800.includesGrammarLevel(GrammarLevel.advanced),
        isTrue,
      );
    });
  });

  group('computeToeicStudyHubSummary', () {
    test('computes 3-pillar progress and overall average accurately', () {
      final summary = computeToeicStudyHubSummary(
        band: ToeicTargetBand.band650,
        decks: [_deck('d1', 'Core', 0)],
        matureCards: 300, // 300 / 600 = 0.5
        totalCards: 800,
        grammarCompletedExercises: 50, // 50 / 100 = 0.5
        grammarTotalExercises: 100,
        grammarGhostCount: 0,
        nextUnitId: 'unit-01-tenses',
        nextUnitTitle: 'Unit 01',
        nextLessonId: 'unit-01-tenses-ml-01',
        bestToeicScore: 325, // 325 / 650 = 0.5
        unmasteredWrongs: 0,
      );

      expect(summary.vocabProgress, closeTo(0.5, 0.001));
      expect(summary.grammarProgress, closeTo(0.5, 0.001));
      expect(summary.examProgress, closeTo(0.5, 0.001));
      expect(summary.overallPercent, 50);
    });

    test('priority 1: vocab due picks deck with highest dueCount', () {
      final s = computeToeicStudyHubSummary(
        band: ToeicTargetBand.band650,
        decks: [_deck('d1', 'Small', 3), _deck('d2', 'Big', 12)],
        matureCards: 0,
        totalCards: 100,
        grammarCompletedExercises: 0,
        grammarTotalExercises: 10,
        grammarGhostCount: 5,
        nextUnitId: 'u1',
        nextUnitTitle: 'Unit 1',
        nextLessonId: 'u1-ml-01',
        bestToeicScore: 0,
        unmasteredWrongs: 4,
      );

      expect(s.nextAction.kind, StudyHubActionKind.reviewVocabDue);
      expect(s.nextAction.count, 15);
      expect(s.nextAction.route, AppRoutes.study('d2'));
    });

    test('priority 2: grammar ghosts when no vocab due', () {
      final s = computeToeicStudyHubSummary(
        band: ToeicTargetBand.band650,
        decks: [_deck('d1', 'Deck', 0)],
        matureCards: 0,
        totalCards: 100,
        grammarCompletedExercises: 0,
        grammarTotalExercises: 10,
        grammarGhostCount: 4,
        nextUnitId: 'u1',
        nextUnitTitle: 'Unit 1',
        nextLessonId: 'u1-ml-01',
        bestToeicScore: 0,
        unmasteredWrongs: 3,
      );

      expect(s.nextAction.kind, StudyHubActionKind.clearGrammarGhosts);
      expect(s.nextAction.count, 4);
      expect(
        s.nextAction.route,
        AppRoutes.grammarPractice(
          GrammarConstants.globalReviewUnitId,
          mode: GrammarPracticeMode.ghost.value,
        ),
      );
    });

    test('priority 3: wrong notebook when no due vocab or ghosts', () {
      final s = computeToeicStudyHubSummary(
        band: ToeicTargetBand.band650,
        decks: const [],
        matureCards: 0,
        totalCards: 0,
        grammarCompletedExercises: 0,
        grammarTotalExercises: 10,
        grammarGhostCount: 0,
        nextUnitId: 'u1',
        nextUnitTitle: 'Unit 1',
        nextLessonId: 'u1-ml-01',
        bestToeicScore: 0,
        unmasteredWrongs: 6,
      );

      expect(s.nextAction.kind, StudyHubActionKind.clearWrongNotebook);
      expect(s.nextAction.count, 6);
      expect(s.nextAction.route, AppRoutes.wrongNotebook);
    });

    test('priority 4: next grammar micro-lesson when no mistakes', () {
      final s = computeToeicStudyHubSummary(
        band: ToeicTargetBand.band650,
        decks: const [],
        matureCards: 0,
        totalCards: 0,
        grammarCompletedExercises: 5,
        grammarTotalExercises: 10,
        grammarGhostCount: 0,
        nextUnitId: 'unit-02-passive-voice',
        nextUnitTitle: 'Unit 02',
        nextLessonId: 'unit-02-passive-voice-ml-01',
        bestToeicScore: 0,
        unmasteredWrongs: 0,
      );

      expect(s.nextAction.kind, StudyHubActionKind.studyNextGrammar);
      expect(
        s.nextAction.route,
        AppRoutes.grammarPractice(
          'unit-02-passive-voice',
          lessonId: 'unit-02-passive-voice-ml-01',
        ),
      );
    });

    test('priority 5: fallback to mock exams tab', () {
      final s = computeToeicStudyHubSummary(
        band: ToeicTargetBand.band650,
        decks: const [],
        matureCards: 0,
        totalCards: 0,
        grammarCompletedExercises: 10,
        grammarTotalExercises: 10,
        grammarGhostCount: 0,
        nextUnitId: null,
        nextUnitTitle: null,
        nextLessonId: null,
        bestToeicScore: 500,
        unmasteredWrongs: 0,
      );

      expect(s.nextAction.kind, StudyHubActionKind.takeMockExam);
      expect(s.nextAction.route, AppRoutes.exams);
      expect(s.nextAction.isTabRoute, isTrue);
    });
  });

  group('Study Hub responsive widgets (320px)', () {
    final sampleSummary = computeToeicStudyHubSummary(
      band: ToeicTargetBand.band650,
      decks: [_deck('d1', 'TOEIC 650+', 8)],
      matureCards: 120,
      totalCards: 600,
      grammarCompletedExercises: 40,
      grammarTotalExercises: 100,
      grammarGhostCount: 2,
      nextUnitId: 'unit-01-tenses',
      nextUnitTitle: 'Unit 01',
      nextLessonId: 'unit-01-tenses-ml-01',
      bestToeicScore: 520,
      unmasteredWrongs: 3,
    );

    testWidgets(
      'ToeicStudyHubCardView renders 3 pillars and switches band on 320px',
      (tester) async {
        ToeicTargetBand? selected;
        await tester.pumpWidget(
          _wrap(
            ToeicStudyHubCardView(
              summary: sampleSummary,
              onBandChanged: (b) => selected = b,
            ),
            width: 320,
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Lộ trình mục tiêu TOEIC'), findsOneWidget);
        expect(find.text('450+'), findsOneWidget);
        expect(find.text('650+'), findsOneWidget);
        expect(find.text('800+'), findsOneWidget);
        expect(find.text('Từ vựng'), findsOneWidget);
        expect(find.text('Ngữ pháp'), findsOneWidget);
        expect(find.text('Luyện đề'), findsOneWidget);

        await tester.tap(find.text('800+'));
        await tester.pump();
        expect(selected, ToeicTargetBand.band800);
      },
    );

    testWidgets('ToeicStudyHubBannerView renders without overflow on 320px', (
      tester,
    ) async {
      var tapped = false;
      await tester.pumpWidget(
        _wrap(
          ToeicStudyHubBannerView(
            summary: sampleSummary,
            onOpenHub: () => tapped = true,
          ),
          width: 320,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('TOEIC 650+'), findsOneWidget);
      await tester.tap(find.text('Lộ trình'));
      await tester.pump();
      expect(tapped, isTrue);
    });
  });
}
