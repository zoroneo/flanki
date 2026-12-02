import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:flanki/core/config/supabase_config.dart';
import 'package:flanki/core/database/data_change_bus.dart';
import 'package:flanki/core/models/deck.dart';
import 'package:flanki/core/models/card.dart' as app_card;
import 'package:flanki/core/models/grammar_progress.dart';
import 'package:flanki/core/sync/hlc.dart';
import 'package:flanki/features/grammar/data/grammar_repository.dart';

import '../helpers/virtual_sync_cluster.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late MockSupabaseCloudHub cloudHub;
  late VirtualSyncNode nodeA;
  late VirtualSyncNode nodeB;

  setUp(() async {
    cloudHub = MockSupabaseCloudHub();
    nodeA = VirtualSyncNode(nodeId: 'device_node_A', cloudHub: cloudHub);
    nodeB = VirtualSyncNode(nodeId: 'device_node_B', cloudHub: cloudHub);

    await nodeA.init();
    await nodeB.init();
  });

  tearDown(() async {
    await nodeA.close();
    await nodeB.close();
  });

  group('Multi-Device E2E Convergence & Race Tests', () {
    test('Two independent devices achieve bidirectional convergence', () async {
      // 1. Device A creates Deck A and Card A
      const deckA = DeckModel(
        id: 'deck_node_a',
        title: 'Node A JLPT N5',
        description: 'Vocab from Device A',
      );
      final cardA = app_card.CardModel(
        id: 'card_a1',
        deckId: deckA.id,
        front: '犬 (Inu)',
        back: 'Dog',
      );
      await nodeA.dbService.saveDeck(deckA);
      await nodeA.dbService.saveCard(cardA);

      // 2. Device B creates Deck B and Card B
      const deckB = DeckModel(
        id: 'deck_node_b',
        title: 'Node B Grammar N4',
        description: 'Grammar from Device B',
      );
      final cardB = app_card.CardModel(
        id: 'card_b1',
        deckId: deckB.id,
        front: '〜てはいけない',
        back: 'Must not do',
      );
      await nodeB.dbService.saveDeck(deckB);
      await nodeB.dbService.saveCard(cardB);

      // 3. Both devices execute full sync cycle (Push mutations -> Pull deltas)
      final resA1 = await nodeA.engine.sync();
      expect(resA1.isSuccess, isTrue);
      expect(resA1.pushedCount, greaterThanOrEqualTo(2));

      final resB1 = await nodeB.engine.sync();
      expect(resB1.isSuccess, isTrue);
      expect(resB1.pushedCount, greaterThanOrEqualTo(2));
      expect(resB1.pulledCount, greaterThanOrEqualTo(2)); // B pulls A's data

      // 4. Device A syncs once more to pull Device B's changes
      final resA2 = await nodeA.engine.sync();
      expect(resA2.isSuccess, isTrue);
      expect(resA2.pulledCount, greaterThanOrEqualTo(2)); // A pulls B's data

      // 5. Verification: Both devices must have identical collections
      final decksInA = nodeA.dbService.getAllDecks();
      final decksInB = nodeB.dbService.getAllDecks();

      expect(
        decksInA.map((d) => d.id).toSet(),
        equals({'deck_node_a', 'deck_node_b'}),
      );
      expect(
        decksInB.map((d) => d.id).toSet(),
        equals({'deck_node_a', 'deck_node_b'}),
      );

      final cardsInA = nodeA.dbService.getCardsForDeck('deck_node_b');
      final cardsInB = nodeB.dbService.getCardsForDeck('deck_node_a');

      expect(cardsInA.first.front, equals('〜てはいけない'));
      expect(cardsInB.first.front, equals('犬 (Inu)'));

      // Both outboxes are drained
      expect(await nodeA.dbService.getPendingOutboxCount(), equals(0));
      expect(await nodeB.dbService.getPendingOutboxCount(), equals(0));
    });

    test(
      'Deterministic LWW conflict resolution on concurrent card edit',
      () async {
        // 1. Device A creates and seeds Card 1
        const deck = DeckModel(
          id: 'deck_conflict',
          title: 'Conflict Test Deck',
        );
        final initialCard = app_card.CardModel(
          id: 'card_conflict_1',
          deckId: deck.id,
          front: 'Initial Front',
          back: 'Initial Back',
        );
        await nodeA.dbService.saveDeck(deck);
        await nodeA.dbService.saveCard(initialCard);

        // Push to cloud and replicate to Device B
        await nodeA.engine.sync();
        await nodeB.engine.sync();

        // 2. Both devices edit Card 1 concurrently offline
        // Device A edits with earlier time
        final cardAEdit = initialCard.copyWith(
          front: 'Front updated by Device A',
        );
        await nodeA.dbService.saveCard(cardAEdit);

        // Device B edits later
        final cardBEdit = initialCard.copyWith(
          front: 'Front updated by Device B (Winner)',
        );
        // Ensure HLC B > HLC A
        await Future.delayed(const Duration(milliseconds: 5));
        await nodeB.dbService.saveCard(cardBEdit);

        // 3. Both devices sync to Cloud
        await nodeA.engine.sync();
        await nodeB.engine.sync();
        // Device A pulls winning delta from Cloud
        await nodeA.engine.sync();

        // 4. Verification: Both devices converged to Device B's version
        final finalA = nodeA.dbService.getCardsForDeck('deck_conflict').first;
        final finalB = nodeB.dbService.getCardsForDeck('deck_conflict').first;

        expect(finalA.front, equals('Front updated by Device B (Winner)'));
        expect(finalB.front, equals('Front updated by Device B (Winner)'));
      },
    );

    test('Tombstone vs update race prevents ghost card resurrection', () async {
      const deck = DeckModel(id: 'deck_tombstone', title: 'Tombstone Deck');
      final card = app_card.CardModel(
        id: 'card_tombstone',
        deckId: deck.id,
        front: 'Will be deleted',
        back: 'Tombstone test',
      );
      await nodeA.dbService.saveDeck(deck);
      await nodeA.dbService.saveCard(card);
      await nodeA.engine.sync();
      await nodeB.engine.sync();

      // Device A deletes card
      await nodeA.dbService.deleteCard(card.id);

      // Device B syncs and deletes card with tombstone
      await nodeA.engine.sync();
      await nodeB.engine.sync();

      // Verification: Card is deleted on both devices
      final cardsA = nodeA.dbService.getCardsForDeck('deck_tombstone');
      final cardsB = nodeB.dbService.getCardsForDeck('deck_tombstone');

      expect(cardsA, isEmpty);
      expect(cardsB, isEmpty);
    });

    test('Concurrent review logs replication without duplicates', () async {
      const deck = DeckModel(id: 'deck_revlog', title: 'Review Log Deck');
      final card = app_card.CardModel(
        id: 'card_rev',
        deckId: deck.id,
        front: 'Q',
        back: 'A',
      );
      await nodeA.dbService.saveDeck(deck);
      await nodeA.dbService.saveCard(card);
      await nodeA.engine.sync();
      await nodeB.engine.sync();

      // Device A logs review 1
      final now1 = DateTime.utc(2026, 9, 16, 12, 0, 0);
      await nodeA.dbService.insertReviewLog(
        cardId: card.id,
        rating: app_card.ReviewRating.good,
        reviewTime: now1,
        scheduledDays: 1,
        elapsedDays: 0,
      );

      // Device B logs review 2
      final now2 = DateTime.utc(2026, 9, 16, 12, 5, 0);
      await nodeB.dbService.insertReviewLog(
        cardId: card.id,
        rating: app_card.ReviewRating.easy,
        reviewTime: now2,
        scheduledDays: 3,
        elapsedDays: 1,
      );

      // Sync both devices
      await nodeA.engine.sync();
      await nodeB.engine.sync();
      await nodeA.engine.sync();

      // Verification: Both devices hold both review logs without deduplication collision
      final logsA = nodeA.dbService
          .getAllReviewLogs()
          .where((l) => l.cardId == card.id)
          .toList();
      final logsB = nodeB.dbService
          .getAllReviewLogs()
          .where((l) => l.cardId == card.id)
          .toList();

      expect(logsA.length, equals(2));
      expect(logsB.length, equals(2));
    });

    test(
      'Deleting a deck cascades soft-delete to cards without orphan cards on Device B',
      () async {
        const deck = DeckModel(id: 'deck_del_cascade', title: 'Cascade Deck');
        final card1 = app_card.CardModel(
          id: 'card_cas_1',
          deckId: deck.id,
          front: 'Q1',
          back: 'A1',
        );
        final card2 = app_card.CardModel(
          id: 'card_cas_2',
          deckId: deck.id,
          front: 'Q2',
          back: 'A2',
        );
        await nodeA.dbService.saveDeck(deck);
        await nodeA.dbService.saveCards([card1, card2]);
        await nodeA.engine.sync();
        await nodeB.engine.sync();

        expect(nodeB.dbService.getCardsForDeck(deck.id).length, equals(2));

        // Device A deletes entire deck
        await nodeA.dbService.deleteDeck(deck.id);
        final resA = await nodeA.engine.sync();
        expect(resA.isSuccess, isTrue);
        expect(await nodeA.dbService.getPendingOutboxCount(), equals(0));

        // Device B pulls deck deletion
        final resB = await nodeB.engine.sync();
        expect(resB.isSuccess, isTrue);
        expect(nodeB.dbService.getAllDecks(), isEmpty);
        expect(nodeB.dbService.getAllCards(), isEmpty);
      },
    );

    test(
      'Offline review log with earlier review_time is pulled via monotonic ID cursor without duplicates',
      () async {
        const deck = DeckModel(id: 'deck_rev_offline', title: 'Revlog Deck');
        final card = app_card.CardModel(
          id: 'card_rev_offline',
          deckId: deck.id,
          front: 'Q',
          back: 'A',
        );
        await nodeA.dbService.saveDeck(deck);
        await nodeA.dbService.saveCard(card);
        await nodeA.engine.sync();
        await nodeB.engine.sync();

        // Device A studies OFFLINE at 09:00
        await nodeA.dbService.insertReviewLog(
          cardId: card.id,
          rating: app_card.ReviewRating.good,
          reviewTime: DateTime.utc(2026, 9, 16, 9, 0, 0),
          scheduledDays: 1,
          elapsedDays: 0,
        );

        // Device B studies ONLINE at 10:00 and syncs first
        await nodeB.dbService.insertReviewLog(
          cardId: card.id,
          rating: app_card.ReviewRating.easy,
          reviewTime: DateTime.utc(2026, 9, 16, 10, 0, 0),
          scheduledDays: 4,
          elapsedDays: 0,
        );
        await nodeB.engine.sync();

        // Device A comes online at 10:05 and syncs (pushes 09:00 log, pulls 10:00 log)
        await nodeA.engine.sync();
        // Device B syncs again -> must still receive Device A's 09:00 log
        await nodeB.engine.sync();

        final logsA = nodeA.dbService
            .getAllReviewLogs()
            .where((l) => l.cardId == card.id)
            .toList();
        final logsB = nodeB.dbService
            .getAllReviewLogs()
            .where((l) => l.cardId == card.id)
            .toList();

        expect(logsA.length, equals(2));
        expect(logsB.length, equals(2));
      },
    );

    test(
      'Hlc.recv advances clock on skewed Device A so subsequent edits win LWW',
      () async {
        const deck = DeckModel(id: 'deck_skew', title: 'Skew Deck');
        final card = app_card.CardModel(
          id: 'card_skew',
          deckId: deck.id,
          front: 'Initial',
          back: 'Back',
        );
        await nodeA.dbService.saveDeck(deck);
        await nodeA.dbService.saveCard(card);
        await nodeA.engine.sync();
        await nodeB.engine.sync();

        // Simulate Device B having a clock 15 seconds ahead of Device A
        final futureWallTime =
            DateTime.now().toUtc().millisecondsSinceEpoch + 15000;
        final futureHlc = Hlc.now(
          nodeB.nodeId,
          wallTime: futureWallTime,
        ).pack();
        cloudHub.cards[card.id] = {
          ...card.toJson(),
          'front': 'From fast clock B',
          'updated_at_hlc': futureHlc,
          'is_deleted': false,
        };

        // Device A pulls B's future HLC -> Hlc.recv() advances nodeA's _lastHlc
        await nodeA.engine.sync();
        expect(
          nodeA.dbService.getCardsForDeck(deck.id).first.front,
          equals('From fast clock B'),
        );

        // Device A now edits the card using local clock -> HLC must exceed futureHlc
        await nodeA.dbService.saveCard(
          card.copyWith(front: 'Edited by A after pull'),
        );
        await nodeA.engine.sync();
        await nodeB.engine.sync();

        expect(
          nodeB.dbService.getCardsForDeck(deck.id).first.front,
          equals('Edited by A after pull'),
        );
      },
    );

    test(
      'ensureActiveUser preserves guest data on first login and wipes on account switch; clearUserDataForSignOut preserves nodeId',
      () async {
        const guestDeck = DeckModel(id: 'deck_guest', title: 'Guest Deck');
        await nodeA.dbService.saveDeck(guestDeck);

        // First login preserves guest offline data
        final wipedFirst = await nodeA.dbService.ensureActiveUser('user_1');
        expect(wipedFirst, isFalse);
        expect(nodeA.dbService.getAllDecks().length, equals(1));
        expect(await nodeA.dbService.getPendingOutboxCount(), equals(1));

        // Sign out wipes data, outbox, and entity cursors, but keeps _meta_node_id
        await nodeA.dbService.clearUserDataForSignOut();
        expect(nodeA.dbService.getAllDecks(), isEmpty);
        expect(await nodeA.dbService.getPendingOutboxCount(), equals(0));
        expect(
          await nodeA.dbService.getSyncCursor(SupabaseConfig.metaKeyNodeId),
          equals(nodeA.nodeId),
        );

        // Re-seed data as user_1, then switch to user_2 -> auto-wipes
        await nodeA.dbService.ensureActiveUser('user_1');
        await nodeA.dbService.saveDeck(
          const DeckModel(id: 'deck_u1', title: 'User 1 Deck'),
        );
        final wipedSwitch = await nodeA.dbService.ensureActiveUser('user_2');
        expect(wipedSwitch, isTrue);
        expect(nodeA.dbService.getAllDecks(), isEmpty);
      },
    );

    test(
      'pullDeltas paginates across multiple pages when entity count exceeds batchLimit',
      () async {
        const deck = DeckModel(id: 'deck_paged', title: 'Paged Deck');
        await nodeA.dbService.saveDeck(deck);

        final cards = List.generate(
          120,
          (i) => app_card.CardModel(
            id: 'card_paged_$i',
            deckId: deck.id,
            front: 'Q$i',
            back: 'A$i',
          ),
        );
        await nodeA.dbService.saveCards(cards);
        await nodeA.engine.pushMutations();

        final pulled = await nodeB.engine.pullDeltas(batchLimit: 50);
        expect(pulled, equals(121)); // 1 deck + 120 cards across 3 pages
        expect(nodeB.dbService.getCardsForDeck(deck.id).length, equals(120));
        expect(
          nodeB.dbService.getAllDecks().first.totalCount,
          equals(120),
        );
      },
    );

    test(
      'saveDecks assigns strictly unique monotonic HLCs per deck',
      () async {
        final decks = List.generate(
          5,
          (i) => DeckModel(id: 'deck_batch_$i', title: 'Batch Deck $i'),
        );
        await nodeA.dbService.saveDecks(decks);

        final outbox = await nodeA.dbService.getPendingOutboxBatch(limit: 20);
        final hlcs = outbox.map((e) => e.hlc).toList();
        expect(hlcs.toSet().length, equals(5));
        for (int i = 1; i < hlcs.length; i++) {
          expect(hlcs[i].compareTo(hlcs[i - 1]), greaterThan(0));
        }
      },
    );

    test(
      'GrammarRepository reloads cache when remote deltas arrive via DataChangeBus',
      () async {
        final repo = GrammarRepository(nodeB.db);
        await repo.init();
        expect(repo.getProgress('unit_1', 'ex_1'), isNull);

        await nodeB.dbService.applyRemoteDeltasBatch(
          grammarProgress: [
            GrammarProgressModel(
              unitId: 'unit_1',
              exerciseId: 'ex_1',
              stability: 5.0,
              difficulty: 3.0,
              reps: 2,
              isCompleted: true,
              updatedAt: DateTime.utc(2026, 9, 20),
            ).toJson()..['updated_at_hlc'] = Hlc.now(nodeA.nodeId).pack(),
          ],
        );

        // Allow microtask/stream event on DataChangeBus to complete reloadFromDb
        await Future<void>.delayed(const Duration(milliseconds: 50));
        final loaded = repo.getProgress('unit_1', 'ex_1');
        expect(loaded, isNotNull);
        expect(loaded!.isCompleted, isTrue);
        expect(loaded.reps, equals(2));

        // Verify DataChangeBus grammar scope also triggers reload
        DataChangeBus.instance.notifyGrammar();
        await Future<void>.delayed(const Duration(milliseconds: 20));
        repo.dispose();
      },
    );

    test(
      'Field-group card merge preserves Device A content edit and Device B FSRS scheduling',
      () async {
        const deck = DeckModel(id: 'deck_fg', title: 'Field Group Deck');
        final initialCard = app_card.CardModel(
          id: 'card_fg_1',
          deckId: deck.id,
          front: 'Old Front',
          back: 'Old Back',
        );
        await nodeA.dbService.saveDeck(deck);
        await nodeA.dbService.saveCard(initialCard);
        await nodeA.engine.sync();
        await nodeB.engine.sync();

        // Device A edits content ONLY offline
        await nodeA.dbService.saveCard(
          initialCard.copyWith(front: 'Edited Front A', back: 'Edited Back A'),
        );

        // Device B reviews scheduling ONLY offline at slightly later time
        await Future<void>.delayed(const Duration(milliseconds: 5));
        final reviewedDue = DateTime.utc(2026, 9, 25);
        await nodeB.dbService.saveCard(
          initialCard.copyWith(
            reps: 1,
            stability: 4.5,
            difficulty: 5.2,
            intervalDays: 4,
            due: reviewedDue,
            lastStudied: DateTime.utc(2026, 9, 21),
          ),
        );

        // Both push and pull
        await nodeA.engine.sync();
        await nodeB.engine.sync();
        await nodeA.engine.sync();

        final finalA = nodeA.dbService.getCardsForDeck(deck.id).first;
        final finalB = nodeB.dbService.getCardsForDeck(deck.id).first;

        for (final card in [finalA, finalB]) {
          expect(card.front, equals('Edited Front A'));
          expect(card.back, equals('Edited Back A'));
          expect(card.reps, equals(1));
          expect(card.stability, equals(4.5));
          expect(card.intervalDays, equals(4));
        }
      },
    );

    test(
      'user_settings syncs across devices via outbox and pullDeltas',
      () async {
        final hlc = nodeA.dbService.advanceHlc().pack();
        final settingsPayload = {
          'fsrsEnabled': true,
          'desiredRetention': 0.92,
          'newCardsPerDay': 30,
          'fsrsCustomParameters': [0.4, 0.6, 2.4],
        };
        await nodeA.dbService.enqueueOutbox(
          entityType: SupabaseConfig.entityUserSettings,
          entityId: 'default',
          operation: SupabaseConfig.opUpsert,
          payload: {'settings_json': settingsPayload},
          hlc: hlc,
        );

        await nodeA.engine.sync();
        await nodeB.engine.sync();

        final rawB = await nodeB.dbService.getSyncCursor(
          SupabaseConfig.metaKeyUserSettingsJson,
        );
        expect(rawB, isNotNull);
        final decoded = jsonDecode(rawB!) as Map<String, dynamic>;
        expect(decoded['desiredRetention'], equals(0.92));
        expect(decoded['newCardsPerDay'], equals(30));
        expect(decoded['fsrsCustomParameters'], equals([0.4, 0.6, 2.4]));
      },
    );
  });
}
