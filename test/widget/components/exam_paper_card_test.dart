import 'package:flutter_test/flutter_test.dart';
import 'package:flanki/core/localization/shadcn_localizations_vi.dart';
import 'package:flanki/features/exam/models/exam_models.dart';
import 'package:flanki/features/exam/providers/exam_catalog_notifier.dart';
import 'package:flanki/features/exam/ui/widgets/exam_paper_card.dart';
import 'package:flanki/l10n/generated/app_localizations.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart';

class _SpyExamCatalogNotifier extends ExamCatalogNotifier {
  final List<String> downloadCalls = [];

  @override
  ExamCatalogState build() => const ExamCatalogState();

  @override
  Future<void> downloadExam(String examId) async {
    downloadCalls.add(examId);
  }
}

ExamPaperModel _samplePaper({bool isDownloaded = false}) {
  return ExamPaperModel(
    id: 'toeic_2025_t10',
    title: 'ETS TOEIC 2025 - Test 10',
    description: 'Đề thi thử TOEIC chuẩn ETS 2025 Test 10.',
    category: ExamCategory.toeic,
    level: '750+',
    durationMinutes: 120,
    totalQuestions: 200,
    isDownloaded: isDownloaded,
    createdAt: DateTime.utc(2026, 1, 1),
    updatedAt: DateTime.utc(2026, 1, 1),
  );
}

Widget _wrapCard({
  required ExamPaperModel paper,
  required ExamCatalogNotifier notifier,
  bool isDownloading = false,
  bool isDesktop = false,
}) {
  return ShadcnApp(
    locale: const Locale('vi'),
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: const [
      ...AppLocalizations.localizationsDelegates,
      ShadcnLocalizationsViDelegate(),
    ],
    home: Scaffold(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: ExamPaperCard(
          paper: paper,
          notifier: notifier,
          isDesktop: isDesktop,
          isDownloading: isDownloading,
        ),
      ),
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('ExamPaperCard download state UI', () {
    testWidgets(
      'shows Đang tải... exactly once with CircularProgressIndicator and blocks repeat taps when isDownloading=true',
      (WidgetTester tester) async {
        final spy = _SpyExamCatalogNotifier();
        await tester.pumpWidget(
          _wrapCard(paper: _samplePaper(), notifier: spy, isDownloading: true),
        );
        await tester.pump();

        expect(find.text('Đang tải...'), findsOneWidget);
        expect(find.byType(CircularProgressIndicator), findsOneWidget);
        expect(find.text('Tải về'), findsNothing);
        expect(find.text('Chưa tải'), findsNothing);

        await tester.tap(find.text('Đang tải...'));
        await tester.pump();
        expect(spy.downloadCalls, isEmpty);
      },
    );

    testWidgets(
      'shows Chưa tải once in badge and Tải về once in CTA when isDownloading=false',
      (WidgetTester tester) async {
        final spy = _SpyExamCatalogNotifier();
        await tester.pumpWidget(
          _wrapCard(
            paper: _samplePaper(),
            notifier: spy,
            isDownloading: false,
          ),
        );
        await tester.pump();

        expect(find.text('Chưa tải'), findsOneWidget);
        expect(find.text('Tải về'), findsOneWidget);
        expect(find.text('Đang tải...'), findsNothing);

        await tester.tap(find.text('Tải về'));
        await tester.pump();
        expect(spy.downloadCalls, equals(['toeic_2025_t10']));
      },
    );

    testWidgets(
      'shows Đã tải once in badge and does not duplicate it in footer when downloaded without score',
      (WidgetTester tester) async {
        final spy = _SpyExamCatalogNotifier();
        await tester.pumpWidget(
          _wrapCard(
            paper: _samplePaper(isDownloaded: true),
            notifier: spy,
            isDownloading: false,
          ),
        );
        await tester.pump();

        expect(find.text('Đã tải'), findsOneWidget);
        expect(find.text('Vào thi'), findsOneWidget);
      },
    );
  });
}
