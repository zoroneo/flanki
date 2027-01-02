import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:shadcn_flutter/shadcn_flutter.dart';

import 'package:flanki/core/localization/shadcn_localizations_vi.dart';
import 'package:flanki/features/grammar/models/grammar_models.dart';
import 'package:flanki/l10n/generated/app_localizations.dart';
import 'package:flanki/features/grammar/ui/widgets/choice_question_widget.dart';
import 'package:flanki/features/grammar/ui/widgets/cloze_question_widget.dart';
import 'package:flanki/features/grammar/ui/widgets/error_id_question_widget.dart';
import 'package:flanki/features/grammar/ui/widgets/explanation_sheet.dart';
import 'package:flanki/features/grammar/ui/grammar_catalog_screen.dart';
import 'package:flanki/features/grammar/ui/grammar_theory_screen.dart';
import 'package:flanki/features/grammar/ui/widgets/grammar_cheatsheet_modal.dart';
import 'package:flanki/features/grammar/ui/widgets/grammar_concept_card_view.dart';
import 'package:flanki/features/grammar/ui/widgets/grammar_contrast_matrix.dart';
import 'package:flanki/features/grammar/ui/widgets/grammar_key_beautifier.dart';
import 'package:flanki/core/widgets/rich_card_content.dart';
import 'package:drift/native.dart';
import 'package:flanki/core/database/app_database.dart';
import 'package:flanki/features/grammar/data/grammar_repository.dart';
import 'package:flanki/features/grammar/data/grammar_service.dart';
import 'package:flanki/features/grammar/providers/grammar_session_notifier.dart';
import 'package:flanki/features/grammar/ui/grammar_practice_screen.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late AppDatabase db;
  late GrammarRepository repo;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    repo = GrammarRepository(db);
    await repo.init();
  });

  tearDown(() async {
    await db.close();
  });

  Widget wrapWithTheme(Widget child, [Locale locale = const Locale('vi')]) {
    return ShadcnApp(
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ShadcnLocalizationsViDelegate(),
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: Scaffold(child: child),
    );
  }

  Finder findRichText(String text) {
    return find.byWidgetPredicate((widget) {
      if (widget is RichText) {
        return widget.text.toPlainText().contains(text);
      }
      return false;
    });
  }

  group('Grammar Question Widgets Tests', () {
    testWidgets(
      'ChoiceQuestionWidget renders prompt and handles option selection',
      (tester) async {
        const ex = GrammarExercise(
          id: 'ex_01',
          type: GrammarExerciseType.choice,
          difficulty: GrammarDifficulty.recognition,
          prompt: 'He _______ hard every day.',
          options: ['works', 'is working', 'work', 'worked'],
          correctAnswer: 'works',
          explanation: GrammarExplanation(
            translation: 'Anh ấy làm việc chăm chỉ mỗi ngày.',
            keySignal: 'every day',
            rule: 'Hiện tại đơn chỉ thói quen',
            whyCorrect: 'Chủ ngữ He số ít',
          ),
        );

        String? selected;

        await tester.pumpWidget(
          wrapWithTheme(
            StatefulBuilder(
              builder: (context, setState) {
                return ChoiceQuestionWidget(
                  exercise: ex,
                  selectedAnswer: selected,
                  isSubmitted: false,
                  onSelectAnswer: (val) {
                    setState(() => selected = val);
                  },
                );
              },
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(findRichText('He _______ hard every day.'), findsOneWidget);
        expect(find.text('works'), findsOneWidget);
        expect(find.text('is working'), findsOneWidget);

        // Tap 'works'
        await tester.tap(find.text('works'));
        await tester.pumpAndSettle();

        expect(selected, equals('works'));
      },
    );

    testWidgets(
      'ErrorIdQuestionWidget renders interactive tags and handles selection',
      (tester) async {
        const ex = GrammarExercise(
          id: 'ex_06',
          type: GrammarExerciseType.errorId,
          difficulty: GrammarDifficulty.analysis,
          prompt: 'She [A] are [B] reading [C] a [D] book.',
          options: ['A', 'B', 'C', 'D'],
          correctAnswer: 'A',
          explanation: GrammarExplanation(
            translation: 'Cô ấy đang đọc một cuốn sách.',
            keySignal: 'Chủ ngữ She',
            rule: 'Hòa hợp chủ vị',
            whyCorrect: 'She đi với is, không phải are',
          ),
        );

        String? selected;

        await tester.pumpWidget(
          wrapWithTheme(
            StatefulBuilder(
              builder: (context, setState) {
                return ErrorIdQuestionWidget(
                  exercise: ex,
                  selectedAnswer: selected,
                  isSubmitted: false,
                  onSelectAnswer: (val) {
                    setState(() => selected = val);
                  },
                );
              },
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('[A]'), findsWidgets);
        expect(find.text('[B]'), findsWidgets);

        // Tap [A]
        await tester.tap(find.text('[A]').last);
        await tester.pumpAndSettle();

        expect(selected, equals('A'));
      },
    );

    testWidgets('ClozeQuestionWidget renders input field and handles typing', (
      tester,
    ) async {
      const ex = GrammarExercise(
        id: 'ex_11',
        type: GrammarExerciseType.cloze,
        difficulty: GrammarDifficulty.recognition,
        prompt: 'Water ________ (boil) at 100 degrees.',
        options: [],
        correctAnswer: 'boils',
        explanation: GrammarExplanation(
          translation: 'Nước sôi ở 100 độ C.',
          keySignal: 'Chân lý khoa học',
          rule: 'Hiện tại đơn',
          whyCorrect: 'Sự thật hiển nhiên',
        ),
      );

      String? currentInput;

      await tester.pumpWidget(
        wrapWithTheme(
          StatefulBuilder(
            builder: (context, setState) {
              return ClozeQuestionWidget(
                exercise: ex,
                selectedAnswer: currentInput,
                isSubmitted: false,
                isCorrect: null,
                onAnswerChanged: (val) {
                  setState(() => currentInput = val);
                },
                onSubmit: () {},
              );
            },
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        findRichText('Water ________ (boil) at 100 degrees.'),
        findsOneWidget,
      );

      await tester.enterText(find.byType(TextField), 'boils');
      await tester.pumpAndSettle();

      expect(currentInput, equals('boils'));
    });

    testWidgets(
      'ExplanationSheet displays translation, signals and distractor breakdowns',
      (tester) async {
        const ex = GrammarExercise(
          id: 'ex_01',
          type: GrammarExerciseType.choice,
          difficulty: GrammarDifficulty.recognition,
          prompt: 'Prompt',
          options: ['A', 'B'],
          correctAnswer: 'A',
          explanation: GrammarExplanation(
            translation: 'Dịch nghĩa mẫu',
            keySignal: 'Tín hiệu mẫu',
            rule: 'Quy tắc mẫu',
            whyCorrect: 'Lý do đúng',
            distractorBreakdown: {'Option B': 'Sai vì quá khứ'},
          ),
        );

        bool nextClicked = false;

        await tester.pumpWidget(
          wrapWithTheme(
            ExplanationSheet(
              exercise: ex,
              isCorrect: true,
              isLastQuestion: false,
              onNext: () => nextClicked = true,
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Chính xác! Rất tốt!'), findsOneWidget);
        expect(findRichText('Dịch nghĩa mẫu'), findsOneWidget);
        expect(findRichText('Tín hiệu mẫu'), findsOneWidget);
        expect(findRichText('Quy tắc mẫu'), findsOneWidget);
        expect(findRichText('Lý do đúng'), findsOneWidget);
        expect(findRichText('Đáp án B'), findsOneWidget);

        await tester.tap(find.text('Câu Tiếp Theo'));
        expect(nextClicked, isTrue);
      },
    );

    testWidgets(
      'GrammarTheoryScreen renders rich formatted sections via RichCardContent',
      (tester) async {
        const unit = GrammarUnit(
          unitId: 'test_unit_01',
          title: 'Present Simple vs Continuous',
          category: GrammarCategory.tenses,
          level: GrammarLevel.foundation,
          coreConcept:
              '<b>Hiện tại đơn</b> diễn tả chân lý:\n- Sự thật hiển nhiên',
          formulas: {
            'presentSimpleForm': 'Khẳng định: <code>S + V(s/es)</code>',
          },
          commonTraps: [
            GrammarTrap(
              trap: 'Bẫy 1: <span style="color: #f59e0b;">Stative verb</span>',
              exampleWrong: 'I am <b>knowing</b> you.',
              exampleRight: 'I <b>know</b> you.',
              note: 'Ghi chú: <span style="color:red">Không chia V-ing</span>',
            ),
          ],
          extraGuides: {
            'Stative Verbs': 'Các động từ chỉ trạng thái: <i>think, know</i>',
          },
          exercises: [],
        );

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              grammarUnitsProvider.overrideWith((ref) async => [unit]),
              grammarUnitProvider(unit.unitId)
                  .overrideWith((ref) async => unit),
              grammarRepositoryProvider.overrideWithValue(repo),
            ],
            child: wrapWithTheme(
              const GrammarTheoryScreen(unitId: 'test_unit_01'),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Present Simple vs Continuous'), findsWidgets);
        expect(findRichText('Hiện tại đơn diễn tả chân lý'), findsOneWidget);
        expect(find.byType(RichCardContent), findsWidgets);

        await tester.tap(find.text('Công thức & Tra cứu'));
        await tester.pumpAndSettle();
        expect(
          findRichText('Công thức thì Hiện tại đơn (Present Simple)'),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'GrammarTheoryScreen renders Two-Pane layout and TOC on desktop',
      (tester) async {
        tester.view.physicalSize = const Size(1280, 800);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        const unit = GrammarUnit(
          unitId: 'test_unit_01',
          title: 'Present Simple vs Continuous',
          category: GrammarCategory.tenses,
          level: GrammarLevel.foundation,
          coreConcept: 'Core concept',
          formulas: {'f1': 'formula 1'},
          commonTraps: [],
          extraGuides: {},
          exercises: [],
        );

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              grammarUnitsProvider.overrideWith((ref) async => [unit]),
              grammarUnitProvider(unit.unitId)
                  .overrideWith((ref) async => unit),
              grammarRepositoryProvider.overrideWithValue(repo),
            ],
            child: wrapWithTheme(
              const GrammarTheoryScreen(unitId: 'test_unit_01'),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Desktop shows Table of Contents sidebar with unified 3 tabs
        expect(find.text('Mục Lục Chuyên Đề'), findsOneWidget);
        expect(find.text('Học theo chặng'), findsWidgets);
        expect(find.text('Công thức & Tra cứu'), findsWidgets);
      },
    );

    testWidgets('GrammarTheoryScreen renders Sticky Bottom CTA on mobile', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(400, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      const unit = GrammarUnit(
        unitId: 'test_unit_01',
        title: 'Present Simple vs Continuous',
        category: GrammarCategory.tenses,
        level: GrammarLevel.foundation,
        coreConcept: 'Core concept',
        formulas: {},
        commonTraps: [],
        extraGuides: {},
        exercises: [],
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            grammarUnitsProvider.overrideWith((ref) async => [unit]),
            grammarUnitProvider(unit.unitId).overrideWith((ref) async => unit),
            grammarRepositoryProvider.overrideWithValue(repo),
          ],
          child: wrapWithTheme(
            const GrammarTheoryScreen(unitId: 'test_unit_01'),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Mobile does NOT show desktop TOC card
      expect(find.text('Mục Lục Chuyên Đề'), findsNothing);
      // Mobile renders Sticky Bottom Footer with 0/0 progress, Practice CTA & Bookmark toggle
      expect(find.text('0/0'), findsOneWidget);
      expect(find.text('Luyện Tập'), findsOneWidget);
      expect(find.byIcon(LucideIcons.bookmark), findsOneWidget);
      await tester.tap(find.byIcon(LucideIcons.bookmark));
      await tester.pumpAndSettle();
      expect(find.byIcon(LucideIcons.bookmarkCheck), findsOneWidget);
    });

    testWidgets(
      'GrammarTheoryMobileTabs allows switching tabs and viewing different sections',
      (tester) async {
        tester.view.physicalSize = const Size(400, 800);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        const unit = GrammarUnit(
          unitId: 'test_unit_tabs',
          title: 'Unit Tabs Test',
          category: GrammarCategory.tenses,
          level: GrammarLevel.foundation,
          coreConcept: 'Nội dung cốt lõi của bài',
          formulas: {'f1': 'Công thức số 1: S + V'},
          commonTraps: [
            GrammarTrap(
              trap: 'Bẫy thi thường gặp',
              exampleWrong: 'Wrong example',
              exampleRight: 'Right example',
              note: 'Ghi chú bẫy thi',
            ),
          ],
          extraGuides: {'Tip 1': 'Mẹo ghi nhớ nhanh'},
          exercises: [],
        );

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              grammarUnitsProvider.overrideWith((ref) async => [unit]),
              grammarUnitProvider(unit.unitId)
                  .overrideWith((ref) async => unit),
              grammarRepositoryProvider.overrideWithValue(repo),
            ],
            child: wrapWithTheme(
              const GrammarTheoryScreen(unitId: 'test_unit_tabs'),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Initially on Step-by-step tab (falls back to coreConcept when microLessons empty)
        expect(findRichText('Nội dung cốt lõi của bài'), findsOneWidget);

        // Tap on Compare & Traps tab
        final compareTab = find.text('So sánh & Bẫy');
        expect(compareTab, findsOneWidget);
        await tester.tap(compareTab);
        await tester.pumpAndSettle();
        expect(findRichText('Bẫy thi thường gặp'), findsOneWidget);

        // Tap on Formulas & Guide tab
        final referenceTab = find.text('Công thức & Tra cứu');
        expect(referenceTab, findsOneWidget);
        await tester.tap(referenceTab);
        await tester.pumpAndSettle();
        expect(findRichText('Công thức số 1: S + V'), findsOneWidget);
      },
    );

    testWidgets(
      'GrammarConceptCardView renders multi-part concepts into structured cards',
      (tester) async {
        const unit = GrammarUnit(
          unitId: 'test_structured_concept',
          title: 'Unit 01: Present Simple vs. Present Continuous',
          category: GrammarCategory.tenses,
          level: GrammarLevel.foundation,
          coreConcept: 'Tư duy cốt lõi về tính bền vững.\n\n1. Hiện tại đơn: Fact / Permanent\n- Chân lý\n\n2. Hiện tại tiếp diễn: Temporary\n- Đang diễn ra\n\n3. Sự đối lập bản chất: So sánh hai thì',
          formulas: {},
          commonTraps: [],
          extraGuides: {},
          exercises: [],
        );

        await tester.pumpWidget(
          wrapWithTheme(
            const SingleChildScrollView(
              child: GrammarConceptCardView(unit: unit, isMobile: true),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(
          find.byWidgetPredicate(
            (w) =>
                w is Text &&
                (w.data == 'Core Native Mindset' ||
                    w.data == 'Tư Duy Bản Xứ Cốt Lõi'),
          ),
          findsOneWidget,
        );
        expect(
          findRichText('Tư duy cốt lõi về tính bền vững.'),
          findsOneWidget,
        );

        // Contrast Matrix is present for unit-01
        expect(
          find.text('Bảng so sánh đối đầu (Quick Contrast)'),
          findsOneWidget,
        );
        // Hardcoded experimental widgets are cleanly removed
        expect(find.text('Tense Lab: Thử nghiệm thì'), findsNothing);
        expect(
          find.text('Thử thách phản xạ vi mô (Quick Check)'),
          findsNothing,
        );

        // Sections render directly on mobile Cốt lõi tab without redundant accordion
        expect(find.textContaining('Đọc chi tiết lý thuyết'), findsNothing);
        expect(
          findRichText('1. Hiện tại đơn: Fact / Permanent'),
          findsOneWidget,
        );
        expect(
          findRichText('2. Hiện tại tiếp diễn: Temporary'),
          findsOneWidget,
        );
        expect(
          findRichText('3. Sự đối lập bản chất: So sánh hai thì'),
          findsOneWidget,
        );
      },
    );

    test('CardContentParser anchors punctuation inside tags and strips spaces before punctuation', () {
      const input =
          '<mark>GÓC NHÌN VỀ TÍNH BỀN VỮNG</mark>: và <mark>CHUYỂN TIẾP</mark> , <mark>TẠM THỜI</mark> .';
      final parsed = CardContentParser.parse(input);
      expect(
        parsed.cleanHtml.contains('<mark>GÓC NHÌN VỀ TÍNH BỀN VỮNG:</mark>'),
        isTrue,
      );
      expect(parsed.cleanHtml.contains('<mark>CHUYỂN TIẾP,</mark>'), isTrue);
      expect(parsed.cleanHtml.contains('<mark>TẠM THỜI.</mark>'), isTrue);
      expect(parsed.cleanHtml.contains(' ,'), isFalse);
      expect(parsed.cleanHtml.contains(' .'), isFalse);
    });

    test('CardContentParser converts markdown tables and pseudo <br/> tables to HTML tables', () {
      const standardTable = '''
| Tiêu chí | Quá khứ đơn | Hiện tại hoàn thành |
| :--- | :--- | :--- |
| Thời gian | Đã đóng | Còn mở |
''';
      final parsedStandard = CardContentParser.parse(standardTable);
      expect(
        parsedStandard.cleanHtml.contains('<table class="grammar-table"'),
        isTrue,
      );
      expect(parsedStandard.cleanHtml.contains('>Tiêu chí</th>'), isTrue);
      expect(parsedStandard.cleanHtml.contains('>Đã đóng</td>'), isTrue);

      const pseudoTable = '''
| Ký tự<br/>Phân loại<br/>Ví dụ |
| :---<br/>:---<br/>:--- |
| O<br/>Opinion<br/>lovely |
''';
      final parsedPseudo = CardContentParser.parse(pseudoTable);
      expect(
        parsedPseudo.cleanHtml.contains('<table class="grammar-table"'),
        isTrue,
      );
      expect(parsedPseudo.cleanHtml.contains('>Phân loại</th>'), isTrue);
      expect(parsedPseudo.cleanHtml.contains('>lovely</td>'), isTrue);
    });

    test('GrammarKeyBeautifier formats mapped keys and unmapped camelCase keys properly', () {
      expect(
        GrammarKeyBeautifier.format('presentSimpleForm'),
        'Công thức thì Hiện tại đơn (Present Simple)',
      );
      expect(
        GrammarKeyBeautifier.format('presentPerfectSince'),
        'Cấu trúc phối thì với Since',
      );
      expect(
        GrammarKeyBeautifier.format('irregularVerbsGuide'),
        'Bảng Động từ Bất quy tắc (Irregular Verbs — 9 trang)',
      );
      expect(
        GrammarKeyBeautifier.format('unmappedSpecialSyntaxRule'),
        'Unmapped Special Syntax Rule',
      );
    });

    testWidgets(
      'GrammarConceptCardView does not render hardcoded interactive widgets for any units',
      (tester) async {
        const unit02 = GrammarUnit(
          unitId: 'unit-02-passive',
          title: 'Unit 02: Passive Voice',
          category: GrammarCategory.tenses,
          level: GrammarLevel.foundation,
          coreConcept: 'Tư duy cốt lõi về tính trọn vẹn.\n\n1. Quá khứ đơn: Completed\n- Đã xong\n\n2. Quá khứ tiếp diễn: In progress\n- Đang diễn ra',
          formulas: {},
          commonTraps: [],
          extraGuides: {},
          contrastMatrix: GrammarContrastData(
            left: GrammarContrastAspectData(
              title: 'Chủ động (Active)',
              subtitle: 'Subject performs action',
              nature: 'Chủ ngữ thực hiện hành động',
              example: 'The manager signed the contract.',
              meaning: 'Nhấn mạnh người thực hiện',
            ),
            right: GrammarContrastAspectData(
              title: 'Bị động (Passive)',
              subtitle: 'Subject receives action',
              nature: 'Chủ ngữ chịu tác động',
              example: 'The contract was signed.',
              meaning: 'Nhấn mạnh đối tượng chịu tác động',
            ),
          ),
          exercises: [],
        );

        await tester.pumpWidget(
          wrapWithTheme(
            const SingleChildScrollView(
              child: GrammarConceptCardView(unit: unit02, isMobile: true),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(
          find.byWidgetPredicate(
            (w) =>
                w is Text &&
                (w.data == 'Core Native Mindset' ||
                    w.data == 'Tư Duy Bản Xứ Cốt Lõi'),
          ),
          findsOneWidget,
        );
        expect(
          findRichText('Tư duy cốt lõi về tính trọn vẹn.'),
          findsOneWidget,
        );

        // Crucial check: Obsolete interactive widgets do not exist!
        expect(find.text('Tense Lab: Thử nghiệm thì'), findsNothing);
        expect(
          find.text('Thử thách phản xạ vi mô (Quick Check)'),
          findsNothing,
        );
        // Unit 02 benefits from shared Quick Contrast Matrix:
        expect(
          find.text('Bảng so sánh đối đầu (Quick Contrast)'),
          findsOneWidget,
        );

        // Theory sections render directly without nested accordion
        expect(find.textContaining('Đọc chi tiết lý thuyết'), findsNothing);
        expect(findRichText('1. Quá khứ đơn: Completed'), findsOneWidget);
      },
    );

    testWidgets(
      'GrammarConceptCardView parses Ms. Thanh bold-prefixed sections and shows contrastMatrix',
      (tester) async {
        const unit01Style = GrammarUnit(
          unitId: 'unit-01-tenses',
          title: 'Unit 01: Thì trong tiếng Anh (Tenses)',
          category: GrammarCategory.tenses,
          level: GrammarLevel.foundation,
          coreConcept:
              '<b>1. Nhóm thì Hiện tại (Present)</b><br/>- Hiện tại đơn: Chân lý.<br/><br/>'
              '<b>2. Nhóm thì Quá khứ (Past)</b><br/>- Quá khứ đơn: Đã kết thúc.',
          contrastMatrix: GrammarContrastData(
            left: GrammarContrastAspectData(
              title: 'Hiện tại đơn',
              subtitle: 'Thói quen',
              nature: 'Bền vững',
              example: 'He works here.',
              meaning: 'Lâu dài',
            ),
            right: GrammarContrastAspectData(
              title: 'Hiện tại tiếp diễn',
              subtitle: 'Tạm thời',
              nature: 'Đang diễn ra',
              example: 'He is working today.',
              meaning: 'Ngắn hạn',
            ),
          ),
          formulas: {},
          commonTraps: [],
          exercises: [],
        );

        await tester.pumpWidget(
          wrapWithTheme(
            const SingleChildScrollView(
              child: GrammarConceptCardView(unit: unit01Style, isMobile: true),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(
          find.text('Bảng so sánh đối đầu (Quick Contrast)'),
          findsOneWidget,
        );
        expect(find.textContaining('Đọc chi tiết lý thuyết'), findsNothing);
        expect(findRichText('1. Nhóm thì Hiện tại (Present)'), findsOneWidget);
      },
    );

    testWidgets(
      'GrammarContrastMatrix switches multiple pairs via pills, renders HTML tags cleanly, and resets on unitId change',
      (tester) async {
        const multiPairData = GrammarContrastData(
          left: GrammarContrastAspectData(
            title: 'Quá khứ đơn',
            subtitle: 'S + V2/ed',
            nature: 'Đã chấm dứt.',
            example: 'She watched TV.',
            meaning: 'Đã xem.',
          ),
          right: GrammarContrastAspectData(
            title: 'Hiện tại hoàn thành',
            subtitle: 'S + have/has + V3',
            nature: 'Kéo dài tới hiện tại.',
            example: 'We have expanded.',
            meaning: 'Đã mở rộng.',
          ),
          pairs: [
            GrammarContrastPair(
              label: 'QKĐ vs HTHT',
              left: GrammarContrastAspectData(
                title: 'Quá khứ đơn',
                subtitle: 'S + V2/ed',
                nature: 'Đã chấm dứt.',
                example: 'She watched TV.',
                meaning: 'Đã xem.',
              ),
              right: GrammarContrastAspectData(
                title: 'Hiện tại hoàn thành',
                subtitle: 'S + have/has + V3',
                nature: 'Kéo dài tới hiện tại.',
                example: 'We have expanded.',
                meaning: 'Đã mở rộng.',
              ),
            ),
            GrammarContrastPair(
              label: 'HTĐ vs HTTD',
              left: GrammarContrastAspectData(
                title: 'Hiện tại đơn',
                subtitle: 'S + V0/s',
                nature: 'Dùng sau <code>as soon as</code>.',
                example: 'She <u>lands</u> tomorrow.',
                meaning: 'Hạ cánh ngày mai.',
              ),
              right: GrammarContrastAspectData(
                title: 'Hiện tại tiếp diễn',
                subtitle: 'S + is + V-ing',
                nature: 'Đang diễn ra.',
                example: 'It is expanding.',
                meaning: 'Đang mở rộng.',
              ),
            ),
          ],
        );

        await tester.pumpWidget(
          wrapWithTheme(
            const SingleChildScrollView(
              child: GrammarContrastMatrix(
                unitId: 'unit-01-tenses',
                contrastData: multiPairData,
                isMobile: false,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('QKĐ vs HTHT'), findsOneWidget);
        expect(find.text('HTĐ vs HTTD'), findsOneWidget);
        expect(find.text('Quá khứ đơn'), findsOneWidget);
        expect(find.text('Hiện tại đơn'), findsNothing);

        await tester.tap(find.text('HTĐ vs HTTD'));
        await tester.pumpAndSettle();

        expect(find.text('Hiện tại đơn'), findsOneWidget);
        expect(findRichText('as soon as'), findsOneWidget);
        expect(find.textContaining('<code>'), findsNothing);

        // Changing unitId resets active pair back to index 0
        await tester.pumpWidget(
          wrapWithTheme(
            const SingleChildScrollView(
              child: GrammarContrastMatrix(
                unitId: 'unit-12-prepositions',
                contrastData: multiPairData,
                isMobile: false,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Quá khứ đơn'), findsOneWidget);
        expect(find.text('Hiện tại đơn'), findsNothing);
      },
    );

    testWidgets(
      'GrammarCatalogScreen renders 3-column grid and wrap filter on desktop',
      (tester) async {
        tester.view.physicalSize = const Size(1280, 800);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        const unit = GrammarUnit(
          unitId: 'u1',
          title: 'Present Simple',
          category: GrammarCategory.tenses,
          level: GrammarLevel.foundation,
          coreConcept: 'Core',
          formulas: {},
          commonTraps: [],
          exercises: [],
        );

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              grammarUnitsProvider.overrideWith((ref) async => [unit]),
              grammarUnitProvider(unit.unitId)
                  .overrideWith((ref) async => unit),
              grammarRepositoryProvider.overrideWithValue(repo),
            ],
            child: wrapWithTheme(const GrammarCatalogScreen()),
          ),
        );
        await tester.pumpAndSettle();

        // Appears in both the "Next recommended" banner and the unit grid card.
        expect(find.text('Present Simple'), findsNWidgets(2));
        expect(find.text('Bài học tiếp theo'), findsOneWidget);
        // On desktop, Wrap is used for level filters
        expect(find.byType(Wrap), findsOneWidget);
        // SliverGrid with 3 columns
        final gridFinder = find.byType(SliverGrid);
        expect(gridFinder, findsOneWidget);
        final sliverGrid = tester.widget<SliverGrid>(gridFinder);
        final delegate =
            sliverGrid.gridDelegate
                as SliverGridDelegateWithFixedCrossAxisCount;
        expect(delegate.crossAxisCount, equals(3));
      },
    );

    testWidgets('GrammarCatalogScreen renders 2-column grid on tablet', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(768, 1024);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      const unit = GrammarUnit(
        unitId: 'u1',
        title: 'Present Simple',
        category: GrammarCategory.tenses,
        level: GrammarLevel.foundation,
        coreConcept: 'Core',
        formulas: {},
        commonTraps: [],
        exercises: [],
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            grammarUnitsProvider.overrideWith((ref) async => [unit]),
            grammarUnitProvider(unit.unitId).overrideWith((ref) async => unit),
            grammarRepositoryProvider.overrideWithValue(repo),
          ],
          child: wrapWithTheme(const GrammarCatalogScreen()),
        ),
      );
      await tester.pumpAndSettle();

      final gridFinder = find.byType(SliverGrid);
      expect(gridFinder, findsOneWidget);
      final sliverGrid = tester.widget<SliverGrid>(gridFinder);
      final delegate =
          sliverGrid.gridDelegate as SliverGridDelegateWithFixedCrossAxisCount;
      expect(delegate.crossAxisCount, equals(2));
    });

    testWidgets(
      'GrammarCatalogScreen renders adaptive single-column list on mobile',
      (tester) async {
        tester.view.physicalSize = const Size(400, 800);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        const unit = GrammarUnit(
          unitId: 'u1',
          title: 'Unit 01: Present Simple (Hiện tại đơn)',
          category: GrammarCategory.tenses,
          level: GrammarLevel.foundation,
          coreConcept: 'Core',
          formulas: {},
          commonTraps: [],
          exercises: [],
        );

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              grammarUnitsProvider.overrideWith((ref) async => [unit]),
              grammarUnitProvider(unit.unitId)
                  .overrideWith((ref) async => unit),
              grammarRepositoryProvider.overrideWithValue(repo),
            ],
            child: wrapWithTheme(const GrammarCatalogScreen()),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(SliverList), findsOneWidget);
        expect(find.byType(SliverGrid), findsNothing);
        // On mobile, Wrap is not used for filter
        expect(find.byType(Wrap), findsNothing);
        // Unified Stitch progress + mistake status banner + clean split title
        expect(find.text('Không có lỗi sai cần ôn'), findsOneWidget);
        expect(find.text('Tất cả'), findsOneWidget);
        expect(find.text('Cơ bản'), findsOneWidget);
        // On mobile the banner renders the full title while the card splits off the parenthetical.
        expect(find.text('Present Simple'), findsOneWidget);
        expect(find.text('Bài học tiếp theo'), findsOneWidget);
        expect(find.text('Hiện tại đơn'), findsOneWidget);
        expect(find.text('0/15 · 0%'), findsOneWidget);
      },
    );

    testWidgets(
      'ExplanationSheet renders side panel layout when isSidePanel is true',
      (tester) async {
        const ex = GrammarExercise(
          id: 'ex_side_01',
          type: GrammarExerciseType.choice,
          difficulty: GrammarDifficulty.recognition,
          prompt: 'Prompt side panel',
          options: ['A', 'B'],
          correctAnswer: 'A',
          explanation: GrammarExplanation(
            translation: 'Bản dịch side panel',
            keySignal: 'Tín hiệu side panel',
            rule: 'Quy tắc side panel',
            whyCorrect: 'Lý do side panel',
          ),
        );

        await tester.pumpWidget(
          wrapWithTheme(
            const SizedBox(
              height: 600,
              width: 400,
              child: ExplanationSheet(
                exercise: ex,
                isCorrect: true,
                isLastQuestion: false,
                onNext: _noop,
                isSidePanel: true,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Chính xác! Rất tốt!'), findsOneWidget);
        expect(findRichText('Bản dịch side panel'), findsOneWidget);
        expect(findRichText('Tín hiệu side panel'), findsOneWidget);
        expect(find.text('Câu Tiếp Theo'), findsOneWidget);
      },
    );

    testWidgets(
      'GrammarPracticeScreen renders dual-column layout with shortcut guide on desktop',
      (tester) async {
        tester.view.physicalSize = const Size(1280, 800);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        const unit = GrammarUnit(
          unitId: 'u_practice_desktop',
          title: 'Present Perfect',
          category: GrammarCategory.tenses,
          level: GrammarLevel.intermediate,
          coreConcept: 'Experience',
          formulas: {},
          commonTraps: [],
          exercises: [
            GrammarExercise(
              id: 'ex_d1',
              type: GrammarExerciseType.choice,
              difficulty: GrammarDifficulty.recognition,
              prompt: 'Have you ever _______ to Japan?',
              options: ['been', 'went', 'go', 'gone'],
              correctAnswer: 'been',
              explanation: GrammarExplanation(
                translation: 'Bạn đã từng đến Nhật Bản chưa?',
                keySignal: 'ever',
                rule: 'Present Perfect',
                whyCorrect: 'been dùng cho trải nghiệm',
              ),
            ),
          ],
        );

        final container = ProviderContainer(
          overrides: [grammarRepositoryProvider.overrideWithValue(repo)],
        );
        addTearDown(container.dispose);
        container
            .read(grammarSessionNotifierProvider.notifier)
            .startUnitSession(unit);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: wrapWithTheme(
              const GrammarPracticeScreen(unitId: 'u_practice_desktop'),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // On desktop, the shortcuts guide is visible on the right column
        expect(find.byIcon(LucideIcons.keyboard), findsOneWidget);
        expect(find.text('Phím tắt & Hướng dẫn'), findsOneWidget);
        expect(find.text('1, 2, 3, 4'), findsOneWidget);
        expect(find.text('Enter / Space'), findsOneWidget);
      },
    );

    testWidgets(
      'GrammarPracticeScreen renders single-column layout without shortcut guide on mobile',
      (tester) async {
        tester.view.physicalSize = const Size(400, 800);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        const unit = GrammarUnit(
          unitId: 'u_practice_mobile',
          title: 'Past Simple',
          category: GrammarCategory.tenses,
          level: GrammarLevel.foundation,
          coreConcept: 'Finished past',
          formulas: {},
          commonTraps: [],
          exercises: [
            GrammarExercise(
              id: 'ex_m1',
              type: GrammarExerciseType.choice,
              difficulty: GrammarDifficulty.recognition,
              prompt: 'I _______ to school yesterday.',
              options: ['went', 'go', 'gone', 'going'],
              correctAnswer: 'went',
              explanation: GrammarExplanation(
                translation: 'Tôi đã đến trường hôm qua.',
                keySignal: 'yesterday',
                rule: 'Past Simple',
                whyCorrect: 'went là V2 của go',
              ),
            ),
          ],
        );

        final container = ProviderContainer(
          overrides: [grammarRepositoryProvider.overrideWithValue(repo)],
        );
        addTearDown(container.dispose);
        container
            .read(grammarSessionNotifierProvider.notifier)
            .startUnitSession(unit);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: wrapWithTheme(
              const GrammarPracticeScreen(unitId: 'u_practice_mobile'),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // On mobile, shortcut guide is NOT rendered
        expect(find.byIcon(LucideIcons.keyboard), findsNothing);
        expect(find.text('Phím tắt & Hướng dẫn'), findsNothing);
      },
    );

    testWidgets(
      'GrammarPracticeScreen renders expandable DraggableScrollableSheet on mobile when submitted',
      (tester) async {
        tester.view.physicalSize = const Size(400, 800);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        const unit = GrammarUnit(
          unitId: 'u_practice_sheet_mobile',
          title: 'Past Simple Sheet',
          category: GrammarCategory.tenses,
          level: GrammarLevel.foundation,
          coreConcept: 'Finished past',
          formulas: {},
          commonTraps: [],
          exercises: [
            GrammarExercise(
              id: 'ex_sheet_01',
              type: GrammarExerciseType.choice,
              difficulty: GrammarDifficulty.recognition,
              prompt: 'I _______ home yesterday.',
              options: ['went', 'go'],
              correctAnswer: 'went',
              explanation: GrammarExplanation(
                translation: 'Tôi đã về nhà hôm qua.',
                keySignal: 'yesterday',
                rule: 'Past Simple',
                whyCorrect: 'went là V2 của go',
              ),
            ),
            GrammarExercise(
              id: 'ex_sheet_02',
              type: GrammarExerciseType.choice,
              difficulty: GrammarDifficulty.recognition,
              prompt: 'She _______ yesterday.',
              options: ['saw', 'see'],
              correctAnswer: 'saw',
              explanation: GrammarExplanation(
                translation: 'Cô ấy đã thấy.',
                keySignal: 'yesterday',
                rule: 'Past Simple',
                whyCorrect: 'saw là V2',
              ),
            ),
          ],
        );

        final container = ProviderContainer(
          overrides: [grammarRepositoryProvider.overrideWithValue(repo)],
        );
        addTearDown(container.dispose);
        final notifier = container.read(
          grammarSessionNotifierProvider.notifier,
        );
        notifier.startUnitSession(unit);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: wrapWithTheme(
              const GrammarPracticeScreen(unitId: 'u_practice_sheet_mobile'),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Initially not submitted: no DraggableScrollableSheet
        expect(find.byType(DraggableScrollableSheet), findsNothing);

        // Select answer and submit
        notifier.selectAnswer('went');
        notifier.submitAnswer();
        await tester.pumpAndSettle();

        // After submit: DraggableScrollableSheet appears cleanly
        expect(find.byType(DraggableScrollableSheet), findsOneWidget);
        expect(find.text('Chính xác! Rất tốt!'), findsOneWidget);
        expect(find.text('Câu Tiếp Theo'), findsOneWidget);
        expect(findRichText('Tôi đã về nhà hôm qua.'), findsOneWidget);
      },
    );

    testWidgets(
      'GrammarPracticeScreen hides listening transcript pre-submit and reveals it post-submit',
      (tester) async {
        const listeningUnit = GrammarUnit(
          unitId: 'unit-16-listening-test',
          title: 'Unit 16: Listening Part 2',
          category: GrammarCategory.capstone,
          level: GrammarLevel.foundation,
          kind: GrammarUnitKind.listening,
          coreConcept: 'Part 2',
          formulas: {},
          commonTraps: [],
          exercises: [
            GrammarExercise(
              id: 'ex_01',
              type: GrammarExerciseType.listening,
              difficulty: GrammarDifficulty.recognition,
              prompt: '',
              options: ['A', 'B', 'C'],
              correctAnswer: 'B',
              audioUrl: 'toeic/foundation/audio/part2_test1.mp3',
              transcript: 'Where is the finance folder? B. On the top shelf.',
              explanation: GrammarExplanation(
                translation: 'Thư mục tài chính ở đâu?',
                keySignal: 'Where',
                rule: 'WH-question địa điểm',
                whyCorrect: 'B trả lời đúng địa điểm On the top shelf.',
              ),
            ),
          ],
        );

        final container = ProviderContainer(
          overrides: [grammarRepositoryProvider.overrideWithValue(repo)],
        );
        addTearDown(container.dispose);
        final notifier = container.read(
          grammarSessionNotifierProvider.notifier,
        );
        notifier.startUnitSession(listeningUnit);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: wrapWithTheme(
              const GrammarPracticeScreen(unitId: 'unit-16-listening-test'),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('LUYỆN NGHE'), findsOneWidget);
        expect(findRichText('Where is the finance folder?'), findsNothing);
        expect(find.text('C'), findsWidgets);
        expect(find.text('D'), findsNothing);

        notifier.selectAnswer('B');
        notifier.submitAnswer();
        await tester.pumpAndSettle();

        expect(find.text('Nội dung nghe (Transcript)'), findsOneWidget);
        expect(findRichText('Where is the finance folder?'), findsOneWidget);
      },
    );

    testWidgets(
      'GrammarCheatsheetModal filters 4 reference tables and formulas live',
      (tester) async {
        const refUnit = GrammarUnit(
          unitId: 'unit-01-tenses',
          title: 'Unit 01: Thì trong tiếng Anh',
          category: GrammarCategory.tenses,
          level: GrammarLevel.foundation,
          coreConcept: 'Core',
          formulas: {
            'presentSimpleForm': '<code>S + V(s/es)</code>',
            'pastSimpleForm': '<code>S + V2/Ved</code>',
          },
          commonTraps: [],
          extraGuides: {
            'irregularVerbsGuide':
                '<table><thead><tr><th>V1</th><th>V2</th><th>V3</th></tr></thead>'
                '<tbody><tr><td>abide</td><td>abode</td><td>abode</td></tr>'
                '<tr><td>arise</td><td>arose</td><td>arisen</td></tr></tbody></table>',
          },
          exercises: [],
        );

        await tester.pumpWidget(
          wrapWithTheme(const GrammarCheatsheetModal(units: [refUnit])),
        );
        await tester.pumpAndSettle();

        expect(find.text('Sổ tay Tra cứu Ngữ pháp'), findsOneWidget);
        expect(findRichText('abide'), findsOneWidget);
        expect(findRichText('arise'), findsWidgets);

        await tester.enterText(find.byType(TextField), 'abide');
        await tester.pumpAndSettle();
        expect(findRichText('abide'), findsOneWidget);
        expect(findRichText('arise'), findsNothing);

        await tester.tap(find.text('Công thức & Bẫy'));
        await tester.pumpAndSettle();
        await tester.enterText(find.byType(TextField), 'V2/Ved');
        await tester.pumpAndSettle();
        expect(
          find.text('Công thức thì Quá khứ đơn (Past Simple)'),
          findsOneWidget,
        );
        expect(
          find.text('Công thức thì Hiện tại đơn (Present Simple)'),
          findsNothing,
        );
      },
    );
  });
}

void _noop() {}
