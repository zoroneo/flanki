import 'package:flutter_test/flutter_test.dart';
import 'package:flanki/core/localization/shadcn_localizations_vi.dart';
import 'package:flanki/core/widgets/flanki_filter_chip.dart';
import 'package:flanki/features/exam/models/exam_models.dart';
import 'package:flanki/features/exam/providers/exam_catalog_notifier.dart';
import 'package:flanki/features/exam/ui/exam_catalog_screen.dart';
import 'package:flanki/features/exam/ui/exam_result_screen.dart';
import 'package:flanki/features/exam/ui/exam_taking_screen.dart';
import 'package:flanki/features/exam/ui/widgets/exam_paper_card.dart';
import 'package:flanki/features/exam/ui/widgets/exam_question_cards.dart';
import 'package:flanki/features/exam/ui/widgets/exam_question_result_card.dart';
import 'package:flanki/features/exam/ui/widgets/exam_score_summary_card.dart';
import 'package:flanki/features/exam/ui/widgets/exam_taking_toolbar.dart';
import 'package:flanki/features/settings/ui/licenses_screen.dart';
import 'package:flanki/features/settings/ui/privacy_policy_screen.dart';
import 'package:flanki/features/sync/ui/anki_web_auth_screen.dart';
import 'package:flanki/l10n/generated/app_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart' as m;
import 'package:shadcn_flutter/shadcn_flutter.dart';

import '../../helpers/overflow_test_helper.dart';

class _FakeExamCatalogNotifier extends ExamCatalogNotifier {
  final ExamCatalogState initialState;
  _FakeExamCatalogNotifier(this.initialState);

  @override
  ExamCatalogState build() => initialState;

  @override
  Future<void> loadCatalog() async {}

  @override
  Future<void> refreshFromCloud() async {}

  @override
  void filterCategory(ExamCategory? category) {
    state = state.copyWith(selectedCategory: category);
  }
}

Widget _wrapApp(Widget child, {Locale locale = const Locale('vi')}) {
  return ShadcnApp(
    locale: locale,
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: const [
      ...AppLocalizations.localizationsDelegates,
      ShadcnLocalizationsViDelegate(),
    ],
    home: child,
  );
}

ExamCatalogState _sampleCatalog() {
  final now = DateTime(2026, 12, 1);
  return ExamCatalogState(
    unresolvedWrongCount: 7,
    latestScores: const {'toeic_01': 82},
    papers: [
      ExamPaperModel(
        id: 'n3_01',
        title: 'JLPT N3 Mock Exam 01',
        description: 'Đề thi thử JLPT N3 chuẩn cấu trúc.',
        category: ExamCategory.jlpt,
        level: 'N3',
        durationMinutes: 30,
        totalQuestions: 45,
        isDownloaded: true,
        createdAt: now,
        updatedAt: now,
      ),
      ExamPaperModel(
        id: 'toeic_01',
        title: 'TOEIC Part 5 & 6 Drill',
        description: 'Tổng hợp câu hỏi chọn từ loại và thì.',
        category: ExamCategory.toeic,
        level: '750+',
        durationMinutes: 45,
        totalQuestions: 100,
        isDownloaded: true,
        createdAt: now,
        updatedAt: now,
      ),
      ExamPaperModel(
        id: 'ielts_04',
        title: 'IELTS Reading Practice 04',
        description: 'Ba bài đọc học thuật chuẩn band 9.0.',
        category: ExamCategory.ielts,
        level: 'Academic',
        durationMinutes: 60,
        totalQuestions: 40,
        isDownloaded: false,
        createdAt: now,
        updatedAt: now,
      ),
    ],
  );
}

List<ExamQuestionModel> _sampleQuestions() {
  return const [
    ExamQuestionModel(
      id: 'q1',
      examId: 'toeic_01',
      sectionId: 'part5',
      questionNumber: 32,
      questionText: 'Where will the speakers most likely meet at 10:30 A.M.?',
      options: [
        ExamQuestionOption(id: 'A', text: 'In Hall A'),
        ExamQuestionOption(id: 'B', text: 'In Room 204'),
        ExamQuestionOption(id: 'C', text: 'In Room 108'),
      ],
      correctAnswer: 'B',
      explanation: 'Người nói nhắc tới Supply Chain Tech ở Room 204.',
      points: 5,
    ),
    ExamQuestionModel(
      id: 'q2',
      examId: 'toeic_01',
      sectionId: 'part5',
      questionNumber: 33,
      questionText:
          'Ms. Takahashi will review the report ------- submitting it.',
      options: [
        ExamQuestionOption(id: 'A', text: 'before'),
        ExamQuestionOption(id: 'B', text: 'during'),
      ],
      correctAnswer: 'A',
      points: 5,
    ),
  ];
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Exam Hub, Taking, Result & Secondary Screens Stitch redesign', () {
    testWidgets(
      'ExamCatalogScreen renders Wrong Notebook strip, FlankiFilterChip, and adaptive ExamPaperCards at 320px 1.3x',
      (WidgetTester tester) async {
        setTestViewport(
          tester,
          size: TestViewports.smallMobile,
          textScale: 1.3,
        );

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              examCatalogProvider.overrideWith(
                () => _FakeExamCatalogNotifier(_sampleCatalog()),
              ),
            ],
            child: _wrapApp(const ExamCatalogScreen()),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(ExamPaperCard), findsNWidgets(3));
        expect(
          find.byType(FlankiFilterChip),
          findsNWidgets(ExamCategory.values.length + 1),
        );
        expect(find.text('3 đề'), findsOneWidget);
        expect(find.text('7 câu hay làm sai từ đề thi thử'), findsOneWidget);
        expect(find.text('JLPT N3 Mock Exam 01'), findsOneWidget);
        expect(find.text('Lần trước: 82/100'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'ExamTakingScreen renders Stitch choice rows and toolbar cleanly on mobile',
      (WidgetTester tester) async {
        setTestViewport(tester, size: TestViewports.standardMobile);

        final questions = _sampleQuestions();
        await tester.pumpWidget(
          ProviderScope(
            child: _wrapApp(
              ExamTakingScreen(
                examId: 'wrong_notebook_drill',
                drillQuestions: questions,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(ExamQuestionPromptCard), findsOneWidget);
        expect(find.byType(ExamOptionCard), findsNWidgets(3));
        expect(find.byType(ExamTakingToolbar), findsOneWidget);

        await tester.tap(find.text('In Room 204'));
        await tester.pumpAndSettle();
        expect(find.text('1/2'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'ExamResultScreen renders score ledger, FlankiFilterChip, and question review cards',
      (WidgetTester tester) async {
        setTestViewport(tester, size: TestViewports.standardMobile);

        final questions = _sampleQuestions();
        final sub = ExamSubmissionModel(
          id: 'sub_1',
          examId: 'wrong_notebook_drill',
          score: 5,
          totalCorrect: 1,
          totalQuestions: 2,
          durationSeconds: 95,
          answers: const {'q1': 'A', 'q2': 'A'},
          submittedAt: DateTime(2026, 12, 1, 21, 35),
        );

        await tester.pumpWidget(
          ProviderScope(
            child: _wrapApp(
              ExamResultScreen(
                examId: 'wrong_notebook_drill',
                drillResult: (submission: sub, questions: questions),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(ExamScoreSummaryCard), findsOneWidget);
        expect(find.byType(ExamQuestionResultCard), findsOneWidget);
        expect(find.byType(FlankiFilterChip), findsNWidgets(4));
        expect(find.text('A. In Hall A'), findsOneWidget);
        expect(find.text('B. In Room 204'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'Secondary screens render without overflow at 320px 1.3x textScale',
      (WidgetTester tester) async {
        await pumpAndAssertNoOverflow(
          tester,
          ProviderScope(child: _wrapApp(const PrivacyPolicyScreen())),
          size: TestViewports.smallMobile,
          textScale: 1.3,
        );

        await pumpAndAssertNoOverflow(
          tester,
          ProviderScope(child: _wrapApp(const LicensesScreen())),
          size: TestViewports.smallMobile,
          textScale: 1.3,
        );

        await pumpAndAssertNoOverflow(
          tester,
          ProviderScope(child: _wrapApp(const AnkiWebAuthScreen())),
          size: TestViewports.smallMobile,
          textScale: 1.3,
        );
      },
    );

    testWidgets(
      'ExamTakingScreen confirm exit dialog dismisses cleanly without deactivated ancestor error',
      (WidgetTester tester) async {
        setTestViewport(tester, size: TestViewports.standardMobile);

        final questions = _sampleQuestions();
        final router = GoRouter(
          initialLocation: '/home',
          routes: [
            GoRoute(
              path: '/home',
              builder: (context, _) => Scaffold(
                child: Center(
                  child: PrimaryButton(
                    onPressed: () => context.push('/taking'),
                    child: const Text('Start'),
                  ),
                ),
              ),
            ),
            GoRoute(
              path: '/taking',
              builder: (_, _) => ExamTakingScreen(
                examId: 'wrong_notebook_drill',
                drillQuestions: questions,
              ),
            ),
          ],
        );

        await tester.pumpWidget(
          ProviderScope(
            child: ShadcnApp.router(
              routerConfig: router,
              locale: const Locale('en'),
              supportedLocales: AppLocalizations.supportedLocales,
              localizationsDelegates: const [
                ...AppLocalizations.localizationsDelegates,
                ShadcnLocalizationsViDelegate(),
                m.DefaultMaterialLocalizations.delegate,
              ],
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Start'));
        await tester.pumpAndSettle();
        expect(find.byType(ExamTakingScreen), findsOneWidget);

        await tester.tap(find.byIcon(LucideIcons.x));
        await tester.pumpAndSettle();
        expect(find.text('Exit Exam?'), findsOneWidget);

        await tester.tap(find.text('Exit'));
        await tester.pumpAndSettle();

        expect(find.byType(ExamTakingScreen), findsNothing);
        expect(find.text('Start'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  });
}
