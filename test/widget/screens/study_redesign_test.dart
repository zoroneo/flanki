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
import 'package:flanki/core/models/card.dart';
import 'package:flanki/core/models/deck.dart';
import 'package:flanki/core/theme/app_tokens.dart';
import 'package:flanki/features/study/ui/study_session_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory tempDir;

  setUp(() async {
    tempDir = Directory.systemTemp.createTempSync('study_redesign_test_');
    await DatabaseService.instance.init(
      customPath: '${tempDir.path}/test.sqlite',
    );
    await DatabaseService.instance.saveDeck(
      const DeckModel(
        id: 'deck_ielts',
        title: 'Từ vựng IELTS 7.5+',
        description: 'Academic',
        dueCount: 1,
        newCount: 1,
        totalCount: 2,
      ),
    );
    await DatabaseService.instance.saveCards([
      CardModel(
        id: 'c_due',
        deckId: 'deck_ielts',
        front: 'Pervasive',
        back: 'Lan tỏa khắp nơi, tràn ngập.',
        hint: 'per + vadere',
        flag: CardFlag.blue,
        reps: 3,
        stability: 4.5,
        difficulty: 3.2,
        intervalDays: 4,
        due: DateTime.now().subtract(const Duration(hours: 2)),
        lastStudied: DateTime.now().subtract(const Duration(days: 2)),
      ),
      const CardModel(
        id: 'c_new',
        deckId: 'deck_ielts',
        front: 'Ubiquitous',
        back: 'Có mặt ở khắp mọi nơi.',
        reps: 0,
      ),
    ]);
  });

  tearDown(() async {
    await DatabaseService.instance.close();
    if (tempDir.existsSync()) {
      tempDir.deleteSync(recursive: true);
    }
  });

  testWidgets(
    'StudySessionScreen renders redesigned front, back, and rating bar',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(
        ProviderScope(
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
              data: const MediaQueryData(size: Size(390, 844)),
              child: m.Theme(
                data: m.ThemeData(extensions: const [AppColorsExtension.light]),
                child: inner ?? const SizedBox.shrink(),
              ),
            ),
            home: const StudySessionScreen(deckId: 'deck_ielts'),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('1 / 2 thẻ'), findsOneWidget);
      expect(find.text('Cờ xanh'), findsOneWidget);
      expect(find.text('Mặt trước'), findsOneWidget);
      expect(find.text('Từ vựng IELTS 7.5+'), findsOneWidget);
      expect(find.text('Pervasive', findRichText: true), findsOneWidget);
      expect(find.text('Gợi nhớ: per + vadere'), findsOneWidget);
      expect(find.text('Hàng đợi: 1 cần ôn'), findsOneWidget);
      expect(find.text('1 thẻ mới'), findsOneWidget);
      expect(find.text('Hiển thị đáp án'), findsOneWidget);

      await tester.tap(find.text('Hiển thị đáp án'));
      await tester.pumpAndSettle();

      expect(find.text('Đáp án'), findsOneWidget);
      expect(
        find.text('Lan tỏa khắp nơi, tràn ngập.', findRichText: true),
        findsOneWidget,
      );
      expect(find.text('4.5d'), findsOneWidget);
      expect(find.text('3.2/10'), findsOneWidget);
      expect(find.text('Lần học trước: 2 ngày'), findsOneWidget);
      expect(find.text('Học lại'), findsOneWidget);
      expect(find.text('Khó'), findsOneWidget);
      expect(find.text('Tốt'), findsOneWidget);
      expect(find.text('Dễ'), findsOneWidget);
      expect(
        find.text('Vuốt thẻ sang trái hoặc phải để đánh giá nhanh'),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'StudySessionScreen handles fill-in apkg cards cleanly without raw HTML hint or duplicate front',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await DatabaseService.instance.saveDeck(
        const DeckModel(
          id: 'deck_4000',
          title: '4000 Essential English Words - Book 1::Unit 01',
          description: '',
          dueCount: 0,
          newCount: 1,
          totalCount: 1,
        ),
      );
      await DatabaseService.instance.saveCard(
        const CardModel(
          id: 'c_fill',
          deckId: 'deck_4000',
          front: '<div>Book 1 - Card No.: 2</div><div>a_ _ _ _ _</div><div>To [...] is to say yes.</div>[[TYPE_INPUT:agree]]',
          back: '<div>Book 1 - Card No.: 2</div>[[TYPE_RESULT:agree]]<div>[ə\'griː]</div><div>To agree is to say yes.</div>',
          hint: '<div>a_ _ _ _ _</div>',
          reps: 0,
        ),
      );

      await tester.pumpWidget(
        ProviderScope(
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
              data: const MediaQueryData(size: Size(390, 844)),
              child: m.Theme(
                data: m.ThemeData(extensions: const [AppColorsExtension.light]),
                child: inner ?? const SizedBox.shrink(),
              ),
            ),
            home: const StudySessionScreen(deckId: 'deck_4000'),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Raw HTML tags must never leak in hint strip, and duplicated front hint is suppressed
      expect(find.textContaining('<div>'), findsNothing);
      expect(find.textContaining('Gợi nhớ:'), findsNothing);

      await tester.tap(find.text('Hiển thị đáp án'));
      await tester.pumpAndSettle();

      // Back view must not duplicate Book 1 header or TYPE_INPUT box
      expect(find.text('Đáp án'), findsOneWidget);
      expect(
        find.text('Book 1 - Card No.: 2', findRichText: true),
        findsOneWidget,
      );
      expect(find.text('agree', findRichText: true), findsAtLeast(1));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'StudySessionScreen desktop renders distraction-free header, 760px stage, and shortcut legend',
    (tester) async {
      const desktopSize = Size(1280, 800);
      tester.view.physicalSize = desktopSize;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(
        ProviderScope(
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
              data: const MediaQueryData(size: desktopSize),
              child: m.Theme(
                data: m.ThemeData(extensions: const [AppColorsExtension.light]),
                child: inner ?? const SizedBox.shrink(),
              ),
            ),
            home: const StudySessionScreen(deckId: 'deck_ielts'),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Desktop header keycaps, deck title, and compact counter
      expect(find.text('Esc'), findsOneWidget);
      expect(find.text('1 / 2'), findsOneWidget);
      expect(find.text('Từ vựng IELTS 7.5+'), findsWidgets);

      // Keyboard shortcut legend in bottom action area
      expect(find.text('Space'), findsOneWidget);
      expect(find.text('1-4'), findsOneWidget);
      expect(find.text('Z'), findsAtLeast(1));

      // Flip card and verify 4 FSRS rating buttons render with shortcuts 1-4
      await tester.tap(find.text('Hiển thị đáp án  [Space]'));
      await tester.pumpAndSettle();

      expect(find.text('Học lại'), findsOneWidget);
      expect(find.text('Khó'), findsOneWidget);
      expect(find.text('Tốt'), findsOneWidget);
      expect(find.text('Dễ'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
