import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/database/data_change_bus.dart';
import '../../../core/database/database_service.dart';
import '../../../core/models/card.dart';
import '../../../core/models/deck.dart';
import '../models/public_deck_models.dart';

/// Fetches public vocabulary decks from Supabase and clones them idempotently
/// into the user's local Drift SRS database without overwriting existing cards.
class PublicVocabRepository {
  static const String localDeckPrefix = 'pub_';

  final SupabaseClient? _client;
  final DatabaseService? _db;

  const PublicVocabRepository({this._client, this._db});

  SupabaseClient get _supabase => _client ?? Supabase.instance.client;
  DatabaseService get _database => _db ?? DatabaseService.instance;

  static String toLocalDeckId(String publicDeckId) =>
      '$localDeckPrefix$publicDeckId';

  static String toLocalCardId(String publicCardId) =>
      '$localDeckPrefix$publicCardId';

  static bool isDeckImported(String publicDeckId, List<DeckModel> localDecks) {
    final targetId = toLocalDeckId(publicDeckId);
    return localDecks.any((d) => d.id == targetId);
  }

  Future<List<PublicDeckModel>> fetchPublishedDecks() async {
    final rows = await _supabase
        .from('public_decks')
        .select(
          'id, title, description, category, band, order_index, card_count, version',
        )
        .eq('is_published', true)
        .order('order_index', ascending: true);

    return (rows as List<dynamic>)
        .map((r) => PublicDeckModel.fromJson(Map<String, dynamic>.from(r)))
        .toList(growable: false);
  }

  Future<List<PublicCardModel>> fetchDeckCards(String publicDeckId) async {
    final rows = await _supabase
        .from('public_cards')
        .select('id, deck_id, order_index, front, back, hint, tags')
        .eq('deck_id', publicDeckId)
        .order('order_index', ascending: true);

    return (rows as List<dynamic>)
        .map((r) => PublicCardModel.fromJson(Map<String, dynamic>.from(r)))
        .toList(growable: false);
  }

  /// Clones [deck] into local Drift storage, preserving SRS progress on cards
  /// that already exist locally.
  Future<({int addedCount, int totalCount})> importPublicDeck(
    PublicDeckModel deck, {
    List<PublicCardModel>? prefetchedCards,
  }) async {
    final remoteCards = prefetchedCards ?? await fetchDeckCards(deck.id);
    final localDeckId = toLocalDeckId(deck.id);
    final existingCards = _database.getCardsForDeck(localDeckId);
    final existingIds = existingCards.map((c) => c.id).toSet();

    final now = DateTime.now();
    final newCards = <CardModel>[];
    for (final rc in remoteCards) {
      final localCardId = toLocalCardId(rc.id);
      if (existingIds.contains(localCardId)) continue;
      newCards.add(
        CardModel(
          id: localCardId,
          deckId: localDeckId,
          front: rc.front,
          back: rc.back,
          hint: rc.hint,
          noteType: NoteType.basic,
          tags: rc.tags,
          createdAt: now,
        ),
      );
    }

    final totalCount = existingCards.length + newCards.length;
    final newCount =
        existingCards.where((c) => c.reps == 0).length + newCards.length;
    final dueCount =
        existingCards
            .where((c) => c.reps > 0 && c.due != null && c.due!.isBefore(now))
            .length +
        newCount;

    final existingDeck = _database
        .getAllDecks()
        .where((d) => d.id == localDeckId)
        .firstOrNull;

    await _database.saveDeck(
      DeckModel(
        id: localDeckId,
        title: deck.title,
        description: deck.description,
        dueCount: dueCount,
        newCount: newCount,
        totalCount: totalCount,
        lastStudied: existingDeck?.lastStudied,
        isSyncEnabled: existingDeck?.isSyncEnabled ?? true,
      ),
    );

    if (newCards.isNotEmpty) {
      await _database.saveCards(newCards);
    }

    DataChangeBus.instance.notify(DataScope.all);
    return (addedCount: newCards.length, totalCount: totalCount);
  }
}
