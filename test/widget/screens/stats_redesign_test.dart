import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_test/flutter_test.dart';
import 'package:flanki/core/localization/shadcn_localizations_vi.dart';
import 'package:flanki/core/widgets/flanki_animated_emoji.dart';
import 'package:flanki/core/widgets/flanki_filter_chip.dart';
import 'package:flanki/features/settings/providers/settings_notifier.dart';
import 'package:flanki/features/stats/providers/exam_analytics_provider.dart';
import 'package:flanki/features/stats/providers/stats_notifier.dart';
import 'package:flanki/features/stats/providers/toeic_study_hub_provider.dart';
import 'package:flanki/features/stats/ui/stats_screen.dart';
import 'package:flanki/features/stats/ui/widgets/stats_heatmap_grid.dart';
import 'package:flanki/features/stats/ui/widgets/stats_maturity_card.dart';
import 'package:flanki/features/stats/ui/widgets/stats_retention_card.dart';
import 'package:flanki/l10n/generated/app_localizations.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:shadcn_flutter/shadcn_flutter.dart';

import '../../helpers/overflow_test_helper.dart';

class _FakeStatsNotifier extends StatsNotifier {
  final StatsData initialData;
  StatsPeriod? lastSelectedPeriod;

  _FakeStatsNotifier(this.initialData);

  @override
  StatsData build() => initialData;

  @override
  Future<void> refresh() async {}

  @override
  void setPeriod(StatsPeriod period) {
    lastSelectedPeriod = period;
    state = state.copyWith(period: period);
  }
}

class _FakeSettingsNotifier extends StudySettingsNotifier {
  final StudySettings initialSettings;

  _FakeSettingsNotifier(this.initialSettings);

  @override
  StudySettings build() => initialSettings;
}

StatsData _sampleStats({
  double retentionRate = 0.924,
  int reviewedToday = 65,
  int reviewedYesterday = 53,
  int studyTimeMinutes = 24,
  int avgSecondsPerCard = 22,
  int streakDays = 14,
  StatsPeriod period = StatsPeriod.days30,
  int matureCardsCount = 380,
  int learningCardsCount = 140,
  int newCardsCount = 115,
}) {
  return StatsData(
    retentionRate: retentionRate,
    reviewedToday: reviewedToday,
    totalReviews: 410,
    studyTimeMinutes: studyTimeMinutes,
    streakDays: streakDays,
    heatmapLevels: List.generate(
      16,
      (w) => List.generate(7, (d) => (w + d) % 4),
    ),
    period: period,
    reviewedYesterday: reviewedYesterday,
    avgSecondsPerCard: avgSecondsPerCard,
    matureCardsCount: matureCardsCount,
    learningCardsCount: learningCardsCount,
    newCardsCount: newCardsCount,
  );
}

Widget _buildStatsHarness({
  required _FakeStatsNotifier statsNotifier,
  double desiredRetention = 0.90,
  Locale locale = const Locale('vi'),
}) {
  return ProviderScope(
    overrides: [
      statsNotifierProvider.overrideWith(() => statsNotifier),
      studySettingsProvider.overrideWith(
        () => _FakeSettingsNotifier(
          StudySettings(desiredRetention: desiredRetention),
        ),
      ),
      toeicStudyHubProvider.overrideWithValue(
        computeToeicStudyHubSummary(
          band: ToeicTargetBand.band650,
          decks: const [],
          matureCards: statsNotifier.initialData.matureCardsCount,
          totalCards: statsNotifier.initialData.totalTrackedCards,
          grammarCompletedExercises: 0,
          grammarTotalExercises: 0,
          grammarGhostCount: 0,
          nextUnitId: null,
          nextUnitTitle: null,
          nextLessonId: null,
          bestToeicScore: 0,
          unmasteredWrongs: 0,
        ),
      ),
      examAnalyticsProvider.overrideWith(
        (ref) async => const ExamAnalyticsSummary.empty(),
      ),
    ],
    child: ShadcnApp(
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ShadcnLocalizationsViDelegate(),
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: const StatsScreen(),
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('StatsScreen Stitch redesign', () {
    testWidgets(
      'renders mobile unified hero, heatmap, maturity breakdown, and animated emojis',
      (WidgetTester tester) async {
        setTestViewport(tester, size: TestViewports.standardMobile);

        final fakeNotifier = _FakeStatsNotifier(_sampleStats());
        await tester.pumpWidget(
          _buildStatsHarness(statsNotifier: fakeNotifier),
        );
        await tester.pumpAndSettle();

        expect(find.byType(StatsRetentionCard), findsOneWidget);
        expect(find.byType(StatsHeatmapGrid), findsOneWidget);
        expect(find.byType(StatsMaturityCard), findsOneWidget);
        expect(find.byType(FlankiAnimatedEmoji), findsNWidgets(2));

        expect(find.text('92.4%'), findsOneWidget);
        expect(find.text('Đạt mục tiêu'), findsOneWidget);
        expect(find.text('65 thẻ'), findsOneWidget);
        expect(find.text('+12 so với hôm qua'), findsOneWidget);
        expect(find.text('24 phút'), findsOneWidget);
        expect(find.text('Trung bình 22s / thẻ'), findsOneWidget);
        expect(find.text('14 ngày liên tục'), findsOneWidget);

        // Card maturity totals & breakdown (380 + 140 + 115 = 635)
        expect(find.text('Trạng thái thẻ nhớ'), findsOneWidget);
        expect(find.text('635 thẻ'), findsOneWidget);
        expect(find.text('Thuộc vững (21+ ngày)'), findsOneWidget);
        expect(find.text('380 · 60%'), findsOneWidget);
        expect(find.text('140 · 22%'), findsOneWidget);
        expect(find.text('115 · 18%'), findsOneWidget);

        expect(tester.takeException(), isNull);
      },
    );

    testWidgets('mobile period pill opens modal and updates period', (
      WidgetTester tester,
    ) async {
      setTestViewport(tester, size: TestViewports.standardMobile);

      final fakeNotifier = _FakeStatsNotifier(_sampleStats());
      await tester.pumpWidget(_buildStatsHarness(statsNotifier: fakeNotifier));
      await tester.pumpAndSettle();

      expect(find.text('30 ngày qua'), findsOneWidget);
      await tester.tap(find.text('30 ngày qua'));
      await tester.pumpAndSettle();

      expect(find.text('Khoảng thời gian'), findsOneWidget);
      await tester.tap(find.text('7 ngày qua'));
      await tester.pumpAndSettle();

      expect(fakeNotifier.lastSelectedPeriod, StatsPeriod.days7);
      expect(find.text('7 ngày qua'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
      'desktop renders 2-pane overview card and inline period filter chips',
      (WidgetTester tester) async {
        setTestViewport(tester, size: TestViewports.desktop);

        final fakeNotifier = _FakeStatsNotifier(_sampleStats());
        await tester.pumpWidget(
          _buildStatsHarness(
            statsNotifier: fakeNotifier,
            locale: const Locale('en'),
          ),
        );
        await tester.pumpAndSettle();

        expect(
          find.byType(FlankiFilterChip),
          findsNWidgets(StatsPeriod.values.length),
        );
        expect(find.text('Last 7 days'), findsOneWidget);
        expect(find.text('Last 30 days'), findsOneWidget);
        expect(find.text('All time'), findsOneWidget);
        expect(find.text('410 reviews in period'), findsOneWidget);

        await tester.tap(find.text('All time'));
        await tester.pumpAndSettle();
        expect(fakeNotifier.lastSelectedPeriod, StatsPeriod.all);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets('handles empty stats without overflow or division by zero', (
      WidgetTester tester,
    ) async {
      setTestViewport(tester, size: TestViewports.smallMobile);

      final fakeNotifier = _FakeStatsNotifier(StatsData.initial());
      await tester.pumpWidget(_buildStatsHarness(statsNotifier: fakeNotifier));
      await tester.pumpAndSettle();

      expect(find.text('0.0%'), findsOneWidget);
      expect(find.text('Đang tiến bộ'), findsOneWidget);
      expect(find.text('0 thẻ'), findsAtLeast(1));
      expect(tester.takeException(), isNull);
    });
  });
}
