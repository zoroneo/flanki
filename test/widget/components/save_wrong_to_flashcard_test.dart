import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:flanki/core/localization/shadcn_localizations_vi.dart';
import 'package:flanki/features/exam/models/exam_models.dart';
import 'package:flanki/features/exam/models/wrong_notebook_state.dart';
import 'package:flanki/features/exam/ui/widgets/exam_question_result_card.dart';
import 'package:flanki/features/exam/ui/widgets/save_wrong_to_flashcard_dialog.dart';
import 'package:flanki/features/exam/ui/widgets/wrong_notebook_card.dart';
import 'package:flanki/l10n/generated/app_localizations.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:shadcn_flutter/shadcn_flutter.dart';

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
    home: Scaffold(child: SingleChildScrollView(child: child)),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const sampleQuestion = ExamQuestionModel(
    id: 'q101',
    examId: 'ets-1',
    sectionId: 'part-5',
    questionNumber: 101,
    questionText: 'Ms. Lin ___ the report yesterday.',
    options: [
      ExamQuestionOption(id: 'A', text: 'submit'),
      ExamQuestionOption(id: 'B', text: 'submitted'),
    ],
    correctAnswer: 'B',
    explanation: '<b>yesterday</b> triggers Past Simple.',
  );

  test('buildExamFlashcardDraft strips HTML and formats front/back', () {
    final draft = buildExamFlashcardDraft(sampleQuestion);
    expect(draft.front, 'Ms. Lin ___ the report yesterday.');
    expect(draft.back, 'B. submitted\n\nyesterday triggers Past Simple.');
  });

  testWidgets('ExamQuestionResultCard shows Save card button on wrong answer', (
    tester,
  ) async {
    var saved = false;
    await tester.pumpWidget(
      _wrap(
        Builder(
          builder: (context) => ExamQuestionResultCard(
            question: sampleQuestion,
            userAnswer: 'A',
            l10n: AppLocalizations.of(context)!,
            onSaveToFlashcard: () => saved = true,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Lưu thẻ'), findsOneWidget);
    await tester.tap(find.text('Lưu thẻ'));
    await tester.pump();
    expect(saved, isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets('WrongNotebookCard shows Save card button and triggers callback', (
    tester,
  ) async {
    var saved = false;
    final item = WrongNotebookItem(
      wrong: WrongQuestionModel(
        id: 'w1',
        examId: 'ets-1',
        questionId: 'q101',
        userAnswer: 'A',
        createdAt: DateTime.utc(2027, 1, 1),
        updatedAt: DateTime.utc(2027, 1, 1),
      ),
      question: sampleQuestion,
      examTitle: 'ETS 2024 Test 01',
    );

    await tester.pumpWidget(
      _wrap(
        WrongNotebookCard(
          item: item,
          onMarkStatus: (_) {},
          onSaveToFlashcard: () => saved = true,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Lưu thẻ'), findsOneWidget);
    await tester.tap(find.text('Lưu thẻ'));
    await tester.pump();
    expect(saved, isTrue);
    expect(tester.takeException(), isNull);
  });
}
