import 'package:flutter_test/flutter_test.dart';
import 'package:flanki/core/localization/shadcn_localizations_vi.dart';
import 'package:flanki/core/widgets/flanki_animated_emoji.dart';
import 'package:flanki/core/widgets/flanki_filter_chip.dart';
import 'package:flanki/features/exam/models/exam_models.dart';
import 'package:flanki/features/exam/providers/wrong_notebook_notifier.dart';
import 'package:flanki/features/exam/ui/exam_result_screen.dart';
import 'package:flanki/features/exam/ui/exam_taking_screen.dart';
import 'package:flanki/features/exam/ui/widgets/exam_question_cards.dart';
import 'package:flanki/features/exam/ui/widgets/wrong_notebook_card.dart';
import 'package:flanki/features/exam/ui/widgets/wrong_notebook_sidebar.dart';
import 'package:flanki/features/exam/ui/wrong_notebook_screen.dart';
import 'package:flanki/l10n/generated/app_localizations.dart';
import 'package:flanki/router/app_router.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart';

import '../../helpers/overflow_test_helper.dart';

class _FakeWrongNotebookNotifier extends WrongNotebookNotifier {
  final WrongNotebookState initialState;
  final List<({String id, WrongQuestionStatus status})> updates = [];

  _FakeWrongNotebookNotifier(this.initialState);

  @override
  WrongNotebookState build() => initialState;

  @override
  Future<void> loadNotebook() async {}

  @override
  void filterStatus(WrongQuestionStatus? status) {
    if (state.filterStatus == status) return;
    final filteredQuestions = status == null
        ? state.allItems.map((i) => i.wrong).toList()
        : state.allItems
              .where((i) => i.wrong.status == status)
              .map((i) => i.wrong)
              .toList();
    state = state.copyWith(filterStatus: status, questions: filteredQuestions);
  }

  @override
  Future<void> markStatus(String id, WrongQuestionStatus newStatus) async {
    updates.add((id: id, status: newStatus));
    final updatedAll = state.allItems
        .map(
          (i) => i.wrong.id == id
              ? i.copyWith(wrong: i.wrong.copyWith(status: newStatus))
              : i,
        )
        .toList();
    state = state.copyWith(allItems: updatedAll);
  }
}

WrongNotebookState _sampleState() {
  final now = DateTime(2026, 11, 29, 10);
  const q1 = ExamQuestionModel(
    id: 'q1',
    examId: 'n3_01',
    sectionId: 'sec1',
    questionNumber: 2,
    questionText: '会議の【予定】が変更になりました。',
    options: [
      ExamQuestionOption(id: 'A', text: 'よてい'),
      ExamQuestionOption(id: 'B', text: 'よて'),
      ExamQuestionOption(id: 'C', text: 'よってい'),
    ],
    correctAnswer: 'A',
    explanation: '「予定」(よてい) có trường âm い ở âm tiết cuối.',
  );
  const q2 = ExamQuestionModel(
    id: 'q2',
    examId: 'n2_01',
    sectionId: 'sec1',
    questionNumber: 14,
    questionText: '筆者が最も言いたいことは何か。',
    options: [
      ExamQuestionOption(id: 'B', text: '継続的な努力'),
      ExamQuestionOption(id: 'C', text: '経験の重視'),
    ],
    correctAnswer: 'B',
    explanation: 'Đoạn cuối nhấn mạnh duy trì thói quen hàng ngày.',
  );
  const q3 = ExamQuestionModel(
    id: 'q3',
    examId: 'n3_01',
    sectionId: 'sec1',
    questionNumber: 8,
    questionText: 'この書類は【重要】です。',
    options: [
      ExamQuestionOption(id: 'A', text: 'じゅうよう'),
      ExamQuestionOption(id: 'C', text: 'ちょうよう'),
    ],
    correctAnswer: 'A',
  );

  final items = [
    WrongNotebookItem(
      wrong: WrongQuestionModel(
        id: 'w1',
        examId: 'n3_01',
        questionId: 'q1',
        userAnswer: 'B',
        explanation: q1.explanation,
        status: WrongQuestionStatus.newQuestion,
        createdAt: now,
        updatedAt: now,
      ),
      question: q1,
      examTitle: 'JLPT N3 Mock 01',
      repeatCount: 2,
    ),
    WrongNotebookItem(
      wrong: WrongQuestionModel(
        id: 'w2',
        examId: 'n2_01',
        questionId: 'q2',
        userAnswer: 'C',
        explanation: q2.explanation,
        status: WrongQuestionStatus.reviewing,
        createdAt: now,
        updatedAt: now,
      ),
      question: q2,
      examTitle: 'JLPT N2 Đọc hiểu',
      repeatCount: 1,
    ),
    WrongNotebookItem(
      wrong: WrongQuestionModel(
        id: 'w3',
        examId: 'n3_01',
        questionId: 'q3',
        userAnswer: 'C',
        status: WrongQuestionStatus.mastered,
        createdAt: now,
        updatedAt: now,
      ),
      question: q3,
      examTitle: 'JLPT N3 Mock 01',
      repeatCount: 1,
    ),
  ];

  return WrongNotebookState(
    allItems: items,
    questions: items.map((i) => i.wrong).toList(),
  );
}

Widget _buildRouterHarness({
  required _FakeWrongNotebookNotifier notifier,
  Locale locale = const Locale('vi'),
}) {
  final router = GoRouter(
    initialLocation: AppRoutes.wrongNotebook,
    routes: [
      GoRoute(
        path: AppRoutes.wrongNotebook,
        builder: (_, _) => const WrongNotebookScreen(),
      ),
      GoRoute(
        path: AppRoutes.examTakingPattern,
        builder: (_, state) {
          final examId = state.pathParameters['examId'] ?? '';
          final drillQuestions = state.extra is List<ExamQuestionModel>
              ? state.extra! as List<ExamQuestionModel>
              : null;
          return ExamTakingScreen(
            examId: examId,
            drillQuestions: drillQuestions,
          );
        },
      ),
      GoRoute(
        path: AppRoutes.examResultPattern,
        builder: (_, state) {
          final examId = state.pathParameters['examId'] ?? '';
          final drillResult =
              state.extra
                  is ({
                    ExamSubmissionModel submission,
                    List<ExamQuestionModel> questions,
                  })
              ? state.extra!
                    as ({
                      ExamSubmissionModel submission,
                      List<ExamQuestionModel> questions,
                    })
              : null;
          return ExamResultScreen(examId: examId, drillResult: drillResult);
        },
      ),
    ],
  );

  return ProviderScope(
    overrides: [wrongNotebookProvider.overrideWith(() => notifier)],
    child: ShadcnApp.router(
      routerConfig: router,
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        ...AppLocalizations.localizationsDelegates,
        ShadcnLocalizationsViDelegate(),
      ],
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('WrongNotebookScreen Stitch redesign', () {
    testWidgets(
      'mobile renders enriched cards, answer contrast, filters, and transitions status',
      (WidgetTester tester) async {
        setTestViewport(tester, size: TestViewports.standardMobile);

        final fakeNotifier = _FakeWrongNotebookNotifier(_sampleState());
        await tester.pumpWidget(_buildRouterHarness(notifier: fakeNotifier));
        await tester.pumpAndSettle();

        expect(find.byType(WrongNotebookCard), findsNWidgets(3));
        expect(find.byType(FlankiFilterChip), findsNWidgets(4));

        // Header count + drill CTA
        expect(find.text('3 câu'), findsOneWidget);
        expect(find.text('Ôn tập ngay 2 câu chưa thuộc'), findsOneWidget);

        // Enriched prompt, contrast, repeat badge, explanation
        expect(find.text('会議の【予定】が変更になりました。'), findsOneWidget);
        expect(find.text('JLPT N3 Mock 01 · Câu 2'), findsOneWidget);
        expect(find.text('Sai 2 lần'), findsOneWidget);
        expect(find.text('B. よて'), findsOneWidget);
        expect(find.text('A. よてい'), findsOneWidget);

        // Status filter to New Mistake -> shows only 1 card
        await tester.tap(find.widgetWithText(FlankiFilterChip, 'Mới sai'));
        await tester.pumpAndSettle();
        expect(find.byType(WrongNotebookCard), findsOneWidget);

        // Move to Reviewing
        await tester.tap(find.text('Chuyển Đang ôn'));
        await tester.pumpAndSettle();
        expect(
          fakeNotifier.updates,
          contains((id: 'w1', status: WrongQuestionStatus.reviewing)),
        );
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets('renders without overflow on 320px at 1.3x text scale', (
      WidgetTester tester,
    ) async {
      setTestViewport(tester, size: TestViewports.smallMobile, textScale: 1.3);

      final fakeNotifier = _FakeWrongNotebookNotifier(_sampleState());
      await tester.pumpWidget(_buildRouterHarness(notifier: fakeNotifier));
      await tester.pumpAndSettle();

      expect(find.byType(WrongNotebookCard), findsWidgets);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
      'desktop renders 4:8 layout with sidebar summary and drill CTA',
      (WidgetTester tester) async {
        setTestViewport(tester, size: TestViewports.desktop);

        final fakeNotifier = _FakeWrongNotebookNotifier(_sampleState());
        await tester.pumpWidget(_buildRouterHarness(notifier: fakeNotifier));
        await tester.pumpAndSettle();

        expect(find.byType(WrongNotebookSidebar), findsOneWidget);
        expect(find.text('Phân loại câu hỏi'), findsOneWidget);
        expect(find.text('2 / 3 cần ôn'), findsOneWidget);
        expect(find.text('JLPT N3 Mock 01'), findsOneWidget);
        expect(find.text('29/11/2026'), findsOneWidget);
        expect(find.text('Ôn tập ngay 2 câu chưa thuộc'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'drill CTA launches ExamTakingScreen in drill mode without DB paper',
      (WidgetTester tester) async {
        setTestViewport(tester, size: TestViewports.standardMobile);

        final fakeNotifier = _FakeWrongNotebookNotifier(_sampleState());
        await tester.pumpWidget(_buildRouterHarness(notifier: fakeNotifier));
        await tester.pumpAndSettle();

        await tester.tap(find.text('Ôn tập ngay 2 câu chưa thuộc'));
        await tester.pumpAndSettle();

        expect(find.byType(ExamTakingScreen), findsOneWidget);
        expect(find.byType(ExamQuestionPromptCard), findsOneWidget);
        expect(find.text('よてい'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets('empty notebook shows animated emoji empty state', (
      WidgetTester tester,
    ) async {
      setTestViewport(tester, size: TestViewports.standardMobile);

      final fakeNotifier = _FakeWrongNotebookNotifier(
        const WrongNotebookState(),
      );
      await tester.pumpWidget(_buildRouterHarness(notifier: fakeNotifier));
      await tester.pumpAndSettle();

      expect(find.byType(FlankiAnimatedEmoji), findsOneWidget);
      expect(find.text('Không có câu sai nào!'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
