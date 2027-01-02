import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:flanki/core/localization/shadcn_localizations_vi.dart';
import 'package:flanki/features/stats/models/exam_analytics_state.dart';
import 'package:flanki/features/stats/ui/widgets/exam_analytics_card.dart';
import 'package:flanki/l10n/generated/app_localizations.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:shadcn_flutter/shadcn_flutter.dart';

import '../../helpers/overflow_test_helper.dart';

Widget _wrap(Widget child) {
  return ShadcnApp(
    locale: const Locale('vi'),
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: const [
      AppLocalizations.delegate,
      ShadcnLocalizationsViDelegate(),
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    home: Scaffold(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: child,
      ),
    ),
  );
}

ExamAnalyticsSummary _sampleSummary() {
  return ExamAnalyticsSummary(
    scoreTrend: [
      ExamScorePoint(
        submissionId: 's1',
        examId: 't1',
        examTitle: 'ETS 2024 Test 01',
        submittedAt: DateTime.utc(2027, 1, 1),
        listeningScaled: 310,
        readingScaled: 245,
        totalScaled: 555,
        durationSeconds: 7000,
        totalQuestions: 200,
      ),
      ExamScorePoint(
        submissionId: 's2',
        examId: 't2',
        examTitle: 'ETS 2024 Test 02',
        submittedAt: DateTime.utc(2027, 1, 10),
        listeningScaled: 345,
        readingScaled: 280,
        totalScaled: 625,
        durationSeconds: 6800,
        totalQuestions: 200,
      ),
    ],
    partBreakdown: const [
      ToeicPartAnalytics(
        partNumber: 1,
        isListening: true,
        correctCount: 5,
        attemptedCount: 6,
      ),
      ToeicPartAnalytics(
        partNumber: 2,
        isListening: true,
        correctCount: 18,
        attemptedCount: 25,
      ),
      ToeicPartAnalytics(
        partNumber: 3,
        isListening: true,
        correctCount: 24,
        attemptedCount: 39,
      ),
      ToeicPartAnalytics(
        partNumber: 4,
        isListening: true,
        correctCount: 20,
        attemptedCount: 30,
      ),
      ToeicPartAnalytics(
        partNumber: 5,
        isListening: false,
        correctCount: 12,
        attemptedCount: 30,
        avgSecondsPerQuestion: 28.0,
      ),
      ToeicPartAnalytics(
        partNumber: 6,
        isListening: false,
        correctCount: 10,
        attemptedCount: 16,
      ),
      ToeicPartAnalytics(
        partNumber: 7,
        isListening: false,
        correctCount: 36,
        attemptedCount: 54,
      ),
    ],
    totalSubmissions: 3,
    fullTestCount: 2,
    avgSecondsPerQuestion: 34.5,
    latestDelta: 70,
    weakestPart: const ToeicPartAnalytics(
      partNumber: 5,
      isListening: false,
      correctCount: 12,
      attemptedCount: 30,
      avgSecondsPerQuestion: 28.0,
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('renders empty state CTA when no Full Tests exist', (
    tester,
  ) async {
    setTestViewport(tester, size: TestViewports.standardMobile);
    var openedExams = false;

    await tester.pumpWidget(
      _wrap(
        ExamAnalyticsCardView(
          summary: const ExamAnalyticsSummary.empty(),
          targetScore: 650,
          onOpenExams: () => openedExams = true,
          onPracticePart: (_) {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Chưa có Full Test nào'), findsOneWidget);
    await tester.tap(find.text('Vào luyện đề'));
    await tester.pump();
    expect(openedExams, isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets('switches between 990 Trend and Part 1-7 tabs and taps Part 5', (
    tester,
  ) async {
    setTestViewport(tester, size: TestViewports.standardMobile);
    int? tappedPart;

    await tester.pumpWidget(
      _wrap(
        ExamAnalyticsCardView(
          summary: _sampleSummary(),
          targetScore: 650,
          onOpenExams: () {},
          onPracticePart: (p) => tappedPart = p,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('625/990'), findsOneWidget);
    expect(find.text('+70'), findsOneWidget);
    expect(find.text('35s / câu'), findsOneWidget);

    await tester.tap(find.text('Part 1–7'));
    await tester.pumpAndSettle();

    expect(find.text('Part 1'), findsOneWidget);
    expect(find.text('Part 5'), findsOneWidget);
    expect(find.text('Part 7'), findsOneWidget);
    expect(find.text('28s/câu'), findsOneWidget);

    await tester.tap(find.text('Part 5'));
    await tester.pump();
    expect(tappedPart, 5);
    expect(tester.takeException(), isNull);
  });

  testWidgets('zero overflow on narrow 320px mobile and 1280px desktop', (
    tester,
  ) async {
    for (final size in [const Size(320, 740), const Size(1280, 800)]) {
      setTestViewport(tester, size: size);
      await tester.pumpWidget(
        _wrap(
          ExamAnalyticsCardView(
            summary: _sampleSummary(),
            targetScore: 650,
            isDesktop: size.width >= 950,
            onOpenExams: () {},
            onPracticePart: (_) {},
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      await tester.tap(find.text('Part 1–7'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
  });
}
