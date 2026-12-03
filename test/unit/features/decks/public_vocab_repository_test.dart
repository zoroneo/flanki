import 'dart:io';

import 'package:flanki/core/database/database_service.dart';
import 'package:flanki/features/decks/data/public_vocab_repository.dart';
import 'package:flanki/features/decks/models/public_deck_models.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tempDir;
  late PublicVocabRepository repo;

  setUp(() async {
    tempDir = Directory.systemTemp.createTempSync('flanki_pub_vocab_test_');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (MethodCall methodCall) async => tempDir.path,
        );
    await DatabaseService.instance.init(
      customPath: '${tempDir.path}/test_pub_vocab.db',
    );
    repo = PublicVocabRepository(db: DatabaseService.instance);
  });

  tearDown(() async {
    await DatabaseService.instance.close();
    if (tempDir.existsSync()) {
      tempDir.deleteSync(recursive: true);
    }
  });

  test(
    'importPublicDeck creates local deck & cards with pub_ prefix',
    () async {
      const deck = PublicDeckModel(
        id: 'ets_vocab_500_01',
        title: 'ETS TOEIC Vocab::Core 500+ - Phần 1',
        description: 'Core words',
        category: 'toeic_vocab',
        band: '500+',
        orderIndex: 1,
        cardCount: 2,
        version: 1,
      );
      const cards = [
        PublicCardModel(
          id: 'ets_vocab_500_01_c001',
          deckId: 'ets_vocab_500_01',
          orderIndex: 1,
          front: '<b>invoice</b>',
          back: '<b>hóa đơn</b>',
          hint: '/ˈɪnvɔɪs/ · n.',
          tags: ['ets-toeic', 'band-500'],
        ),
        PublicCardModel(
          id: 'ets_vocab_500_01_c002',
          deckId: 'ets_vocab_500_01',
          orderIndex: 2,
          front: '<b>submit</b>',
          back: '<b>nộp</b>',
          hint: '/səbˈmɪt/ · v.',
          tags: ['ets-toeic', 'band-500'],
        ),
      ];

      final res = await repo.importPublicDeck(deck, prefetchedCards: cards);
      expect(res.addedCount, 2);
      expect(res.totalCount, 2);

      final localDecks = DatabaseService.instance.getAllDecks();
      expect(
        PublicVocabRepository.isDeckImported('ets_vocab_500_01', localDecks),
        isTrue,
      );

      final savedCards = DatabaseService.instance.getCardsForDeck(
        'pub_ets_vocab_500_01',
      );
      expect(savedCards.length, 2);
      expect(savedCards.first.id, 'pub_ets_vocab_500_01_c001');
    },
  );

  test('importPublicDeck preserves SRS progress when re-importing', () async {
    const deck = PublicDeckModel(
      id: 'ets_vocab_650_01',
      title: 'ETS TOEIC Vocab::Intermediate 650+ - Phần 1',
      description: 'Intermediate words',
      category: 'toeic_vocab',
      band: '650+',
      orderIndex: 5,
      cardCount: 2,
      version: 2,
    );
    const initialCards = [
      PublicCardModel(
        id: 'ets_vocab_650_01_c001',
        deckId: 'ets_vocab_650_01',
        orderIndex: 1,
        front: '<b>proposal</b>',
        back: '<b>đề xuất</b>',
      ),
    ];

    await repo.importPublicDeck(deck, prefetchedCards: initialCards);

    // Simulate user studying c001 with FSRS progress
    final existing = DatabaseService.instance
        .getCardsForDeck('pub_ets_vocab_650_01')
        .first;
    await DatabaseService.instance.saveCard(
      existing.copyWith(reps: 4, stability: 12.5, difficulty: 4.2),
    );

    // Re-import with 1 existing card + 1 new card
    const updatedCards = [
      PublicCardModel(
        id: 'ets_vocab_650_01_c001',
        deckId: 'ets_vocab_650_01',
        orderIndex: 1,
        front: '<b>proposal (edited)</b>',
        back: '<b>đề xuất mới</b>',
      ),
      PublicCardModel(
        id: 'ets_vocab_650_01_c002',
        deckId: 'ets_vocab_650_01',
        orderIndex: 2,
        front: '<b>mandatory</b>',
        back: '<b>bắt buộc</b>',
      ),
    ];

    final res = await repo.importPublicDeck(
      deck,
      prefetchedCards: updatedCards,
    );
    expect(res.addedCount, 1);
    expect(res.totalCount, 2);

    final afterCards = DatabaseService.instance.getCardsForDeck(
      'pub_ets_vocab_650_01',
    );
    final preserved = afterCards.firstWhere(
      (c) => c.id == 'pub_ets_vocab_650_01_c001',
    );
    expect(preserved.reps, 4);
    expect(preserved.stability, 12.5);
    expect(preserved.front, '<b>proposal</b>');
  });

  test('importPublicDeck attaches [sound:...] to existing cards while preserving SRS progress', () async {
    const deck = PublicDeckModel(
      id: 'ets_vocab_500_02',
      title: 'ETS TOEIC Vocab::Core 500+ - Phần 2',
      description: 'Core words',
      category: 'toeic_vocab',
      band: '500+',
      orderIndex: 2,
      cardCount: 1,
      version: 2,
    );
    const initialCards = [
      PublicCardModel(
        id: 'ets_vocab_500_02_c001',
        deckId: 'ets_vocab_500_02',
        orderIndex: 1,
        front: '<b>invoice</b>',
        back: '<b>hóa đơn</b>',
      ),
    ];

    await repo.importPublicDeck(deck, prefetchedCards: initialCards);

    final existing = DatabaseService.instance
        .getCardsForDeck('pub_ets_vocab_500_02')
        .first;
    await DatabaseService.instance.saveCard(
      existing.copyWith(reps: 4, stability: 12.5),
    );

    const audioCards = [
      PublicCardModel(
        id: 'ets_vocab_500_02_c001',
        deckId: 'ets_vocab_500_02',
        orderIndex: 1,
        front: '<b>invoice</b><br>[sound:toeic/vocab/audio/invoice.mp3]',
        back: '<b>hóa đơn</b>',
      ),
    ];

    final res = await repo.importPublicDeck(deck, prefetchedCards: audioCards);
    expect(res.addedCount, 1);
    expect(res.totalCount, 1);

    final updated = DatabaseService.instance
        .getCardsForDeck('pub_ets_vocab_500_02')
        .first;
    expect(updated.front, contains('[sound:toeic/vocab/audio/invoice.mp3]'));
    expect(updated.reps, 4);
    expect(updated.stability, 12.5);
  });
}
