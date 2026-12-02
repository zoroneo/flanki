import 'dart:io';

import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:material_ui/material_ui.dart' as m;
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:shadcn_flutter/shadcn_flutter.dart';

import 'package:flanki/core/database/database_service.dart';
import 'package:flanki/core/localization/shadcn_localizations_vi.dart';
import 'package:flanki/core/models/deck.dart';
import 'package:flanki/core/theme/app_tokens.dart';
import 'package:flanki/core/widgets/flanki_animated_emoji.dart';
import 'package:flanki/features/decks/ui/decks_screen.dart';
import 'package:flanki/features/decks/ui/widgets/deck_app_bar.dart';
import 'package:flanki/features/decks/ui/widgets/deck_desktop_header.dart';
import 'package:flanki/features/decks/ui/widgets/deck_stats_bar.dart';
import 'package:flanki/features/decks/ui/widgets/deck_toolbar.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory tempDir;

  setUp(() async {
    tempDir = Directory.systemTemp.createTempSync('decks_redesign_test_');
    await DatabaseService.instance.init(
      customPath: '${tempDir.path}/test.sqlite',
    );
  });

  tearDown(() async {
    await DatabaseService.instance.close();
    if (tempDir.existsSync()) {
      tempDir.deleteSync(recursive: true);
    }
  });

  Widget wrapScreen({required Widget child, Size size = const Size(390, 844)}) {
    return ProviderScope(
      child: ShadcnApp(
        locale: const Locale('vi'),
        localizationsDelegates: const [
          AppLocalizations.delegate,
          ShadcnLocalizationsViDelegate(),
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        theme: const ThemeData(
          colorScheme: ColorSchemes.lightZinc,
          radius: 0.5,
        ),
        builder: (context, inner) => MediaQuery(
          data: MediaQueryData(size: size),
          child: m.Theme(
            data: m.ThemeData(extensions: const [AppColorsExtension.light]),
            child: inner ?? const SizedBox.shrink(),
          ),
        ),
        home: child,
      ),
    );
  }

  testWidgets('DeckStatsBar renders flattened summary with daily progress', (
    tester,
  ) async {
    await tester.pumpWidget(
      wrapScreen(
        child: const Scaffold(
          child: Padding(
            padding: AppEdgeInsets.all16,
            child: DeckStatsBar(
              totalDue: 47,
              totalNew: 29,
              streakDays: 14,
              desiredRetention: 0.9,
              reviewedToday: 18,
              dailyGoal: 65,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('14 Ngày Streak'), findsOneWidget);
    expect(find.text('47'), findsOneWidget);
    expect(find.text('29'), findsOneWidget);
    expect(find.text('Đã ôn 18 / 65 thẻ hôm nay'), findsOneWidget);
    expect(find.text('28%'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('DecksScreen shows 1 primary CTA, sort button, and sorts decks', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    const decks = [
      DeckModel(
        id: 'd1',
        title: 'Từ vựng IELTS 7.5+',
        description: 'Academic',
        dueCount: 5,
        newCount: 7,
        totalCount: 145,
      ),
      DeckModel(
        id: 'd2',
        title: 'JLPT N2',
        description: 'Kanji',
        dueCount: 24,
        newCount: 10,
        totalCount: 320,
      ),
    ];
    await DatabaseService.instance.saveDecks(decks);

    await tester.pumpWidget(wrapScreen(child: const DecksScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Bộ thẻ (2)'), findsOneWidget);
    expect(find.text('Sắp xếp'), findsOneWidget);
    // Only top card has primary "Học ngay", second card has "Ôn tập"
    expect(find.text('Học ngay'), findsOneWidget);
    expect(find.text('Ôn tập'), findsOneWidget);

    // Tap sort button & select "Cần ôn nhiều nhất"
    await tester.tap(find.text('Sắp xếp'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cần ôn nhiều nhất'));
    await tester.pumpAndSettle();

    final ieltsTop = tester.getTopLeft(find.text('Từ vựng IELTS 7.5+')).dy;
    final jlptTop = tester.getTopLeft(find.text('JLPT N2')).dy;
    expect(jlptTop, lessThan(ieltsTop));
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'DeckStatsBar desktop renders 1-row summary without animated emoji',
    (tester) async {
      const desktopSize = Size(1280, 800);
      tester.view.physicalSize = desktopSize;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(
        wrapScreen(
          size: desktopSize,
          child: const Scaffold(
            child: Padding(
              padding: AppEdgeInsets.all24,
              child: DeckStatsBar(
                totalDue: 48,
                totalNew: 12,
                streakDays: 14,
                desiredRetention: 0.9,
                reviewedToday: 34,
                dailyGoal: 40,
                isDesktop: true,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(FlankiAnimatedEmoji), findsNothing);
      expect(find.text('14 Ngày Streak'), findsOneWidget);
      expect(find.text('48'), findsOneWidget);
      expect(find.text('12'), findsOneWidget);
      expect(find.text('34/40'), findsOneWidget);
      expect(find.text('85%'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('DecksScreen desktop renders unified header and 2-column grid', (
    tester,
  ) async {
    const desktopSize = Size(1280, 800);
    tester.view.physicalSize = desktopSize;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    const decks = [
      DeckModel(
        id: 'd1',
        title: 'Từ vựng IELTS 7.5+',
        description: 'Academic',
        dueCount: 28,
        newCount: 6,
        totalCount: 145,
      ),
      DeckModel(
        id: 'd2',
        title: 'JLPT N2',
        description: 'Kanji',
        dueCount: 14,
        newCount: 4,
        totalCount: 320,
      ),
    ];
    await DatabaseService.instance.saveDecks(decks);

    await tester.pumpWidget(
      wrapScreen(size: desktopSize, child: const DecksScreen()),
    );
    await tester.pumpAndSettle();

    expect(find.byType(DeckDesktopHeader), findsOneWidget);
    expect(find.byType(DeckAppBar), findsNothing);
    expect(find.byType(DeckToolbar), findsNothing);

    final firstPos = tester.getTopLeft(find.text('Từ vựng IELTS 7.5+'));
    final secondPos = tester.getTopLeft(find.text('JLPT N2'));
    expect(firstPos.dy, equals(secondPos.dy));
    expect(firstPos.dx, isNot(equals(secondPos.dx)));
    expect(tester.takeException(), isNull);
  });
}
