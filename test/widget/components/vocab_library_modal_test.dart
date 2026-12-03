import 'package:flutter_test/flutter_test.dart';
import 'package:flanki/core/localization/shadcn_localizations_vi.dart';
import 'package:flanki/core/models/deck.dart';
import 'package:flanki/core/widgets/flanki_filter_chip.dart';
import 'package:flanki/features/decks/data/public_vocab_repository.dart';
import 'package:flanki/features/decks/models/public_deck_models.dart';
import 'package:flanki/features/decks/providers/deck_notifier.dart';
import 'package:flanki/features/decks/providers/public_vocab_provider.dart';
import 'package:flanki/features/decks/ui/widgets/vocab_library_modal.dart';
import 'package:flanki/l10n/generated/app_localizations.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart';

import '../../helpers/overflow_test_helper.dart';

class _FakeDeckNotifier extends DeckNotifier {
  final List<DeckModel> initialDecks;
  _FakeDeckNotifier(this.initialDecks);

  @override
  List<DeckModel> build() => initialDecks;
}

List<PublicDeckModel> _sampleDecks() => const [
  PublicDeckModel(
    id: 'pub_500_1',
    title: 'ETS TOEIC::Core 500+ - Phần 1',
    description: 'Từ vựng nền tảng xuất hiện dày đặc trong 30 đề ETS (Part 1-5).',
    category: 'toeic_vocab',
    band: '500+',
    orderIndex: 1,
    cardCount: 99,
    version: 1,
  ),
  PublicDeckModel(
    id: 'pub_650_1',
    title: 'ETS TOEIC::Trung cấp 650+ - Phần 1',
    description: 'Từ vựng trung cấp thường gặp trong Part 5 và Part 7.',
    category: 'toeic_vocab',
    band: '650+',
    orderIndex: 2,
    cardCount: 120,
    version: 1,
  ),
  PublicDeckModel(
    id: 'pub_800_1',
    title: 'ETS TOEIC::Nâng cao 800+ - Phần 1',
    description: 'Từ vựng học thuật và collocations nâng cao.',
    category: 'toeic_vocab',
    band: '800+',
    orderIndex: 3,
    cardCount: 85,
    version: 1,
  ),
];

Widget _buildModalHarness({
  required bool isDesktop,
  List<DeckModel> localDecks = const [],
}) {
  return ProviderScope(
    overrides: [
      publicVocabDecksProvider.overrideWith((ref) async => _sampleDecks()),
      deckListProvider.overrideWith(() => _FakeDeckNotifier(localDecks)),
    ],
    child: ShadcnApp(
      locale: const Locale('vi'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        ...AppLocalizations.localizationsDelegates,
        ShadcnLocalizationsViDelegate(),
      ],
      home: Scaffold(
        child: Align(
          alignment: isDesktop ? Alignment.center : Alignment.bottomCenter,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: isDesktop ? 720 : double.infinity,
            ),
            child: VocabLibraryModal(isDesktop: isDesktop),
          ),
        ),
      ),
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('VocabLibraryModal layout & filtering', () {
    testWidgets('mobile renders FlankiFilterChip, cards, and Thêm/Đã thêm without overflow at 320px 1.3x',
        (WidgetTester tester) async {
      setTestViewport(
        tester,
        size: TestViewports.smallMobile,
        textScale: 1.3,
      );

      final importedDeck = DeckModel(
        id: PublicVocabRepository.toLocalDeckId('pub_650_1'),
        title: 'ETS TOEIC::Trung cấp 650+ - Phần 1',
      );

      await tester.pumpWidget(
        _buildModalHarness(isDesktop: false, localDecks: [importedDeck]),
      );
      await tester.pumpAndSettle();

      expect(find.byType(FlankiFilterChip), findsNWidgets(5));
      expect(find.text('Nghe chép'), findsOneWidget);
      expect(find.text('Thư viện Từ vựng'), findsOneWidget);
      expect(find.text('Core 500+ - Phần 1'), findsOneWidget);
      expect(find.text('Trung cấp 650+ - Phần 1'), findsOneWidget);
      expect(find.text('Thêm'), findsNWidgets(2));
      expect(find.text('Đã thêm'), findsOneWidget);

      // Scroll to and filter by 650+
      final chip650 = find.widgetWithText(FlankiFilterChip, 'Trung cấp 650+');
      await tester.ensureVisible(chip650);
      await tester.pumpAndSettle();
      await tester.tap(chip650);
      await tester.pumpAndSettle();
      expect(find.text('Trung cấp 650+ - Phần 1'), findsOneWidget);
      expect(find.text('Core 500+ - Phần 1'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('desktop renders comfortably inside 720px dialog without overflow',
        (WidgetTester tester) async {
      setTestViewport(tester, size: TestViewports.desktop);

      await tester.pumpWidget(_buildModalHarness(isDesktop: true));
      await tester.pumpAndSettle();

      expect(find.byType(FlankiFilterChip), findsNWidgets(5));
      expect(find.text('Nghe chép'), findsOneWidget);
      expect(find.text('Core 500+ - Phần 1'), findsOneWidget);
      expect(find.text('Nâng cao 800+ - Phần 1'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
