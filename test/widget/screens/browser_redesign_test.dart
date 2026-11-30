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
import 'package:flanki/features/browser/ui/card_browser_screen.dart';
import 'package:flanki/features/browser/ui/widgets/desktop_card_detail_pane.dart';

Widget _buildTestApp(Size size) {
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
      theme: const ThemeData(colorScheme: ColorSchemes.lightZinc, radius: 0.5),
      builder: (context, inner) => MediaQuery(
        data: MediaQueryData(size: size),
        child: m.Theme(
          data: m.ThemeData(extensions: const [AppColorsExtension.light]),
          child: inner ?? const SizedBox.shrink(),
        ),
      ),
      home: const CardBrowserScreen(),
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory tempDir;

  setUp(() async {
    tempDir = Directory.systemTemp.createTempSync('browser_redesign_test_');
    await DatabaseService.instance.init(
      customPath: '${tempDir.path}/test.sqlite',
    );
    await DatabaseService.instance.saveDeck(
      const DeckModel(
        id: 'deck_ielts',
        title: '4000 Essential English Words - Book 1::Unit 01',
        description: 'Academic',
        dueCount: 1,
        newCount: 1,
        totalCount: 5,
      ),
    );
    final now = DateTime.now();
    await DatabaseService.instance.saveCards([
      CardModel(
        id: 'c_due',
        deckId: 'deck_ielts',
        front: '<b>Pervasive</b> <span>(adj)</span>[sound:pervasive.mp3]',
        back: '[[TYPE_RESULT:pervasive]] Lan tỏa khắp nơi, ảnh hưởng rộng.',
        flag: CardFlag.red,
        reps: 4,
        stability: 4.5,
        difficulty: 5.0,
        intervalDays: 4,
        due: now.subtract(const Duration(hours: 2)),
      ),
      CardModel(
        id: 'c_learning',
        deckId: 'deck_ielts',
        front: 'Conspicuous',
        back: 'Dễ thấy, nổi bật rõ ràng.',
        reps: 2,
        stability: 0.0,
        difficulty: 4.2,
        intervalDays: 3,
        due: now.add(const Duration(days: 3, hours: 2)),
      ),
      const CardModel(
        id: 'c_new',
        deckId: 'deck_ielts',
        front: 'Alleviate',
        back: 'Làm dịu đi, giảm bớt.',
        reps: 0,
      ),
      CardModel(
        id: 'c_mature',
        deckId: 'deck_ielts',
        front: 'Equilibrium',
        back: 'Trạng thái cân bằng.',
        reps: 10,
        stability: 38.0,
        difficulty: 2.5,
        intervalDays: 30,
        due: now.add(const Duration(days: 14, hours: 2)),
      ),
      const CardModel(
        id: 'c_suspended',
        deckId: 'deck_ielts',
        front: 'Obsolete',
        back: 'Lỗi thời, không còn được dùng.',
        isSuspended: true,
        reps: 5,
        stability: 12.0,
        difficulty: 6.0,
        intervalDays: 12,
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
    'Mobile browser renders Stitch header, filter counts, FSRS pills, and sort modal',
    (tester) async {
      const size = Size(390, 844);
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(_buildTestApp(size));
      await tester.pumpAndSettle();

      expect(find.text('Trình duyệt thẻ'), findsOneWidget);
      expect(find.text('5 thẻ'), findsOneWidget);

      expect(find.text('Tất cả'), findsOneWidget);
      expect(find.text('Cần ôn'), findsWidgets);
      expect(find.text('Thẻ mới'), findsWidgets);
      expect(find.text('Có cờ'), findsOneWidget);
      expect(find.text('Tạm dừng'), findsWidgets);

      expect(find.text('Pervasive (adj)'), findsOneWidget);
      expect(
        find.text('pervasive Lan tỏa khắp nơi, ảnh hưởng rộng.'),
        findsOneWidget,
      );
      expect(find.textContaining('TYPE_RESULT'), findsNothing);
      expect(find.text('Unit 01'), findsWidgets);
      final unitY = tester.getCenter(find.text('Unit 01').first).dy;
      final duePillY = tester.getCenter(find.text('Hôm nay').first).dy;
      expect((unitY - duePillY).abs(), lessThan(4.0));
      expect(find.text('Hôm nay'), findsOneWidget);
      expect(find.text('S: 4.5d'), findsOneWidget);
      expect(find.text('Đang học'), findsOneWidget);
      expect(find.text('D: 4.2/10'), findsOneWidget);
      expect(find.text('Chưa học'), findsOneWidget);

      await tester.drag(find.byType(CustomScrollView), const Offset(0, -350));
      await tester.pumpAndSettle();
      expect(find.text('Obsolete'), findsOneWidget);
      expect(find.text('Thuộc vững'), findsOneWidget);
      expect(find.text('S: 38.0d'), findsOneWidget);
      expect(find.text('S: 12.0d'), findsOneWidget);

      // Filter by Flagged chip (horizontal chip strip may scroll at 390px width)
      await tester.ensureVisible(find.text('Có cờ'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Có cờ'));
      await tester.pumpAndSettle();
      expect(find.text('Pervasive (adj)'), findsOneWidget);
      expect(find.text('Obsolete'), findsNothing);
      expect(find.text('1 thẻ'), findsOneWidget);

      // Reset to All, expand sticky header, and open sort modal
      await tester.ensureVisible(find.text('Tất cả'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Tất cả'));
      await tester.pumpAndSettle();
      await tester.drag(find.byType(CustomScrollView), const Offset(0, 350));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(LucideIcons.arrowUpDown));
      await tester.pumpAndSettle();
      expect(find.text('Mặt trước (A-Z)'), findsOneWidget);
      final sortTitleX = tester.getTopLeft(find.text('Sắp xếp')).dx;
      final sortOptionX = tester.getTopLeft(find.text('Mặt trước (A-Z)')).dx;
      expect((sortTitleX - sortOptionX).abs(), lessThan(2.0));
      await tester.tap(find.text('Mặt trước (A-Z)'));
      await tester.pumpAndSettle();

      final alleviateY = tester.getTopLeft(find.text('Alleviate')).dy;
      final conspicuousY = tester.getTopLeft(find.text('Conspicuous')).dy;
      expect(alleviateY, lessThan(conspicuousY));
    },
  );

  testWidgets(
    'Desktop browser keeps 2-pane layout with filter chips and sort',
    (tester) async {
      const size = Size(1200, 800);
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(_buildTestApp(size));
      await tester.pumpAndSettle();

      expect(find.text('5 thẻ'), findsOneWidget);
      expect(find.text('Sắp xếp'), findsOneWidget);
      expect(find.byType(DesktopCardDetailPane), findsOneWidget);
      expect(find.text('MẶT TRƯỚC'), findsOneWidget);
      expect(find.text('Hiện đáp án'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
