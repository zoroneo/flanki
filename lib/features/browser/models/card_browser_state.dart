import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../core/models/card.dart';

part 'card_browser_state.freezed.dart';

enum CardFilterType { all, due, newCard, flagged, suspended }

enum CardSortOption {
  newest,
  dueSoonest,
  stabilityDesc,
  difficultyDesc,
  alphabetical,
}

@freezed
abstract class CardBrowserState with _$CardBrowserState {
  const CardBrowserState._();

  const factory CardBrowserState({
    @Default([]) List<CardModel> allCards,
    @Default('') String searchQuery,
    @Default(CardFilterType.all) CardFilterType filterType,
    @Default(CardSortOption.newest) CardSortOption sortOption,
    String? selectedDeckId,
  }) = _CardBrowserState;

  Iterable<CardModel> get _deckAndQueryFiltered {
    final q = searchQuery.trim().toLowerCase();
    return allCards.where((card) {
      if (selectedDeckId != null && card.deckId != selectedDeckId) {
        return false;
      }
      if (q.isNotEmpty) {
        final matchFront = card.front.toLowerCase().contains(q);
        final matchBack = card.back.toLowerCase().contains(q);
        final matchTags = card.tags.any((t) => t.toLowerCase().contains(q));
        if (!matchFront && !matchBack && !matchTags) return false;
      }
      return true;
    });
  }

  bool _matchesFilter(CardModel card, CardFilterType type, DateTime now) {
    return switch (type) {
      CardFilterType.all => true,
      CardFilterType.due => card.due != null && !card.due!.isAfter(now),
      CardFilterType.newCard => card.reps == 0,
      CardFilterType.flagged => card.hasFlag,
      CardFilterType.suspended => card.isSuspended,
    };
  }

  int countForFilter(CardFilterType type) {
    final now = DateTime.now();
    return _deckAndQueryFiltered
        .where((c) => _matchesFilter(c, type, now))
        .length;
  }

  int get allCount => _deckAndQueryFiltered.length;
  int get dueCount => countForFilter(CardFilterType.due);
  int get newCount => countForFilter(CardFilterType.newCard);
  int get flaggedCount => countForFilter(CardFilterType.flagged);
  int get suspendedCount => countForFilter(CardFilterType.suspended);

  List<CardModel> get filteredCards {
    final now = DateTime.now();
    final list = _deckAndQueryFiltered
        .where((card) => _matchesFilter(card, filterType, now))
        .toList();

    switch (sortOption) {
      case CardSortOption.newest:
        break;
      case CardSortOption.dueSoonest:
        list.sort((a, b) {
          final da = a.due;
          final db = b.due;
          if (da == null && db == null) return 0;
          if (da == null) return 1;
          if (db == null) return -1;
          return da.compareTo(db);
        });
      case CardSortOption.stabilityDesc:
        list.sort((a, b) => b.stability.compareTo(a.stability));
      case CardSortOption.difficultyDesc:
        list.sort((a, b) => b.difficulty.compareTo(a.difficulty));
      case CardSortOption.alphabetical:
        list.sort(
          (a, b) => a.front.toLowerCase().compareTo(b.front.toLowerCase()),
        );
    }
    return list;
  }
}
