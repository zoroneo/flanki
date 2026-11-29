import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import 'package:flanki/core/database/database_service.dart';
import 'package:flanki/main.dart';

import 'package:flanki/features/grammar/models/grammar_models.dart';
import 'package:flanki/features/grammar/data/grammar_service.dart';
import 'package:flanki/core/localization/locale_notifier.dart';
import 'package:flanki/features/grammar/ui/grammar_theory_screen.dart';

class TestVietnameseLocaleNotifier extends LocaleNotifier {
  @override
  Locale? build() => const Locale('vi');
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory tempDir;

  setUp(() async {
    tempDir = Directory.systemTemp.createTempSync('flanki_grammar_nav_test_');
    await DatabaseService.instance.init(
      customPath: '${tempDir.path}/test_grammar_nav.db',
    );
  });

  tearDown(() async {
    await DatabaseService.instance.close();
    try {
      if (tempDir.existsSync()) {
        tempDir.deleteSync(recursive: true);
      }
    } catch (_) {}
  });

  testWidgets('Desktop: Navigating to Grammar tab renders catalog', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    const mockUnit = GrammarUnit(
      unitId: 'unit_01',
      title: 'Thì Hiện Tại & Quá Khứ Cơ Bản',
      category: GrammarCategory.tenses,
      level: GrammarLevel.foundation,
      coreConcept: 'Khái niệm thì',
      formulas: {},
      commonTraps: [],
      exercises: [],
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          grammarUnitsProvider.overrideWith((ref) async => [mockUnit]),
          localeNotifierProvider.overrideWith(TestVietnameseLocaleNotifier.new),
        ],
        child: const FlankiApp(),
      ),
    );
    await tester.pumpAndSettle();

    // Check that Grammar item exists in sidebar
    expect(find.text('Ngữ pháp'), findsWidgets);

    // Tap on Grammar nav item
    await tester.tap(find.text('Ngữ pháp').first);
    await tester.pumpAndSettle();

    // Verify catalog header & unit card are rendered
    expect(find.text('Ngữ pháp'), findsWidgets);
    expect(find.text('1 bài'), findsOneWidget);
    expect(find.text('Tất cả'), findsOneWidget);
    expect(find.text('Thì Hiện Tại & Quá Khứ Cơ Bản'), findsOneWidget);
  });

  testWidgets('Desktop: Ctrl+3 shortcut navigates to Grammar', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    const mockUnit = GrammarUnit(
      unitId: 'unit_01',
      title: 'Thì Hiện Tại & Quá Khứ Cơ Bản',
      category: GrammarCategory.tenses,
      level: GrammarLevel.foundation,
      coreConcept: 'Khái niệm thì',
      formulas: {},
      commonTraps: [],
      exercises: [],
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          grammarUnitsProvider.overrideWith((ref) async => [mockUnit]),
          localeNotifierProvider.overrideWith(TestVietnameseLocaleNotifier.new),
        ],
        child: const FlankiApp(),
      ),
    );
    await tester.pumpAndSettle();

    // Trigger Ctrl+3 shortcut to switch to Grammar tab
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.digit3);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await tester.pumpAndSettle();

    expect(find.text('Ngữ pháp'), findsWidgets);
    expect(find.text('1 bài'), findsOneWidget);
    expect(find.text('Thì Hiện Tại & Quá Khứ Cơ Bản'), findsOneWidget);
  });

  testWidgets('Mobile: Bottom bar navigation switches to Grammar tab', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    const mockUnit = GrammarUnit(
      unitId: 'unit_01',
      title: 'Thì Hiện Tại & Quá Khứ Cơ Bản',
      category: GrammarCategory.tenses,
      level: GrammarLevel.foundation,
      coreConcept: 'Khái niệm thì',
      formulas: {},
      commonTraps: [],
      exercises: [],
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          grammarUnitsProvider.overrideWith((ref) async => [mockUnit]),
          localeNotifierProvider.overrideWith(TestVietnameseLocaleNotifier.new),
        ],
        child: const FlankiApp(),
      ),
    );
    await tester.pumpAndSettle();

    // In bottom nav, find Grammar tab and tap it
    expect(find.text('Ngữ pháp'), findsWidgets);
    await tester.tap(find.text('Ngữ pháp').first);
    await tester.pumpAndSettle();

    expect(find.text('1 bài'), findsOneWidget);
    expect(find.text('Tất cả'), findsOneWidget);
    expect(find.text('Cơ bản'), findsOneWidget);
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -300));
    await tester.pumpAndSettle();
    expect(find.text('Thì Hiện Tại & Quá Khứ Cơ Bản'), findsOneWidget);
  });

  testWidgets('Mobile: Tapping Lý Thuyết navigates to GrammarTheoryScreen', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    const mockUnit = GrammarUnit(
      unitId: 'unit-01-present-simple-vs-continuous',
      title: 'Thì Hiện Tại & Quá Khứ Cơ Bản',
      category: GrammarCategory.tenses,
      level: GrammarLevel.foundation,
      coreConcept: 'Khái niệm thì',
      formulas: {},
      commonTraps: [],
      exercises: [],
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          grammarUnitsProvider.overrideWith((ref) async => [mockUnit]),
          grammarUnitProvider('unit-01-present-simple-vs-continuous')
              .overrideWith((ref) async => mockUnit),
          localeNotifierProvider.overrideWith(TestVietnameseLocaleNotifier.new),
        ],
        child: const FlankiApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Ngữ pháp').first);
    await tester.pumpAndSettle();

    await tester.drag(find.byType(CustomScrollView), const Offset(0, -300));
    await tester.pumpAndSettle();

    final theoryButton = find.text('Lý Thuyết');
    expect(theoryButton, findsOneWidget);
    await tester.tap(theoryButton);
    await tester.pumpAndSettle();

    expect(find.byType(GrammarTheoryScreen), findsOneWidget);
  });

  testWidgets('Mobile: Tapping card body navigates to GrammarTheoryScreen', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    const mockUnit = GrammarUnit(
      unitId: 'unit-01-present-simple-vs-continuous',
      title: 'Thì Hiện Tại & Quá Khứ Cơ Bản',
      category: GrammarCategory.tenses,
      level: GrammarLevel.foundation,
      coreConcept: 'Khái niệm thì',
      formulas: {},
      commonTraps: [],
      exercises: [],
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          grammarUnitsProvider.overrideWith((ref) async => [mockUnit]),
          grammarUnitProvider('unit-01-present-simple-vs-continuous')
              .overrideWith((ref) async => mockUnit),
          localeNotifierProvider.overrideWith(TestVietnameseLocaleNotifier.new),
        ],
        child: const FlankiApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Ngữ pháp').first);
    await tester.pumpAndSettle();

    await tester.drag(find.byType(CustomScrollView), const Offset(0, -300));
    await tester.pumpAndSettle();

    // Tap on the card title directly
    await tester.tap(find.text('Thì Hiện Tại & Quá Khứ Cơ Bản'));
    await tester.pumpAndSettle();

    expect(find.byType(GrammarTheoryScreen), findsOneWidget);
  });
}
