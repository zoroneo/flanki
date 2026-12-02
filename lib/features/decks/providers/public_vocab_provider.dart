import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/public_vocab_repository.dart';
import '../models/public_deck_models.dart';

final publicVocabRepositoryProvider = Provider<PublicVocabRepository>((ref) {
  return const PublicVocabRepository();
});

final publicVocabDecksProvider =
    FutureProvider.autoDispose<List<PublicDeckModel>>((ref) async {
      final repo = ref.watch(publicVocabRepositoryProvider);
      return repo.fetchPublishedDecks();
    });

class ImportingPublicDecksNotifier extends Notifier<Set<String>> {
  @override
  Set<String> build() => const {};

  void setImporting(String deckId, bool active) {
    if (active) {
      state = {...state, deckId};
    } else {
      state = state.where((id) => id != deckId).toSet();
    }
  }
}

final importingPublicDeckIdsProvider =
    NotifierProvider<ImportingPublicDecksNotifier, Set<String>>(
      ImportingPublicDecksNotifier.new,
    );
