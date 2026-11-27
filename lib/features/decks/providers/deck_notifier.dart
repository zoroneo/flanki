import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/config/app_config.dart';
import '../../../core/models/custom_study_mode.dart';
import '../../../core/models/deck.dart';
import '../../../core/database/data_change_bus.dart';
import '../../../core/database/database_service.dart';

part 'deck_notifier.g.dart';

/// Provider exposing total due count across all decks.
/// Isolated so app shell navigation does not re-render full layouts.
final totalDueCountProvider = Provider<int>((ref) {
  return ref.watch(
    deckListProvider.select(
      (decks) => decks.fold<int>(0, (sum, d) => sum + d.dueCount),
    ),
  );
});

enum DeckSortOption {
  defaultOrder,
  dueDesc,
  titleAsc,
  totalDesc,
  lastStudiedDesc,
}

final deckSortOptionProvider =
    NotifierProvider<DeckSortOptionNotifier, DeckSortOption>(
      DeckSortOptionNotifier.new,
    );

class DeckSortOptionNotifier extends Notifier<DeckSortOption> {
  @override
  DeckSortOption build() => DeckSortOption.defaultOrder;

  void setOption(DeckSortOption option) => state = option;
}

final sortedDeckListProvider = Provider<List<DeckModel>>((ref) {
  final decks = ref.watch(deckListProvider);
  final sort = ref.watch(deckSortOptionProvider);
  if (sort == DeckSortOption.defaultOrder) return decks;
  final copy = List<DeckModel>.from(decks);
  switch (sort) {
    case DeckSortOption.defaultOrder:
      break;
    case DeckSortOption.dueDesc:
      copy.sort((a, b) => b.dueCount.compareTo(a.dueCount));
    case DeckSortOption.titleAsc:
      copy.sort(
        (a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()),
      );
    case DeckSortOption.totalDesc:
      copy.sort((a, b) => b.totalCount.compareTo(a.totalCount));
    case DeckSortOption.lastStudiedDesc:
      copy.sort((a, b) {
        final da = a.lastStudied;
        final db = b.lastStudied;
        if (da == null && db == null) return 0;
        if (da == null) return 1;
        if (db == null) return -1;
        return db.compareTo(da);
      });
  }
  return copy;
});

/// Daily review progress across all decks (reviewedToday / (reviewedToday + totalDue)).
final dailyStudyProgressProvider =
    Provider<({int reviewedToday, int totalGoal, double ratio})>((ref) {
      // Recompute whenever deck list / counts change (which also updates on review)
      final totalDue = ref.watch(totalDueCountProvider);
      final now = DateTime.now();
      final todayStart = DateTime(now.year, now.month, now.day);
      final logs = DatabaseService.instance.getAllReviewLogs();
      final reviewedToday = logs
          .where((l) => !l.reviewTime.isBefore(todayStart))
          .length;
      final totalGoal = reviewedToday + totalDue;
      final ratio = totalGoal > 0
          ? (reviewedToday / totalGoal).clamp(0.0, 1.0)
          : 0.0;
      return (reviewedToday: reviewedToday, totalGoal: totalGoal, ratio: ratio);
    });

class DeckTreeNode {
  final DeckModel deck;
  final String shortName;
  final int level;
  final List<DeckTreeNode> children;
  bool isExpanded;

  DeckTreeNode({
    required this.deck,
    required this.shortName,
    required this.level,
    this.children = const [],
    this.isExpanded = true,
  });
}

@Riverpod(keepAlive: true, name: 'deckListProvider')
class DeckNotifier extends _$DeckNotifier {
  @override
  List<DeckModel> build() {
    final sub = DataChangeBus.instance.stream.listen((scope) {
      if (scope == DataScope.all ||
          scope == DataScope.decks ||
          scope == DataScope.cards) {
        state = DatabaseService.instance.getAllDecks();
      }
    });
    ref.onDispose(sub.cancel);
    return DatabaseService.instance.getAllDecks();
  }

  Future<void> refresh() async {
    await DatabaseService.instance.deduplicateDecks();
    state = DatabaseService.instance.getAllDecks();
    await DatabaseService.instance.recalculateAllDeckCounts();
    if (ref.mounted) {
      state = DatabaseService.instance.getAllDecks();
    }
  }

  Future<void> addDecks(List<DeckModel> decks) async {
    await DatabaseService.instance.saveDecks(decks);
    await refresh();
  }

  Future<void> addDeck(DeckModel deck) async {
    await DatabaseService.instance.saveDeck(deck);
    await refresh();
  }

  void createCramDeck({
    required String name,
    required String filterTag,
    int cardLimit = AppConfig.defaultCramLimit,
    CustomStudyMode mode = CustomStudyMode.byTag,
    String? title,
    String? description,
  }) {
    final encodedTag = Uri.encodeComponent(
      filterTag.isNotEmpty ? filterTag : AppConfig.defaultCramTag,
    );
    final actualCount = DatabaseService.instance.countCardsForCustomStudy(
      mode: mode,
      tag: filterTag,
    );
    final count = actualCount > cardLimit ? cardLimit : actualCount;

    final cramTitle = title ?? _defaultCramTitle(name, filterTag);

    final cramDeck = DeckModel(
      id: IdHelper.cramDeckId(
        mode: mode.value,
        encodedTag: encodedTag,
        cardLimit: cardLimit,
      ),
      title: cramTitle,
      description: description ?? _defaultCramDescription(),
      dueCount: count,
      newCount: 0,
      totalCount: count,
      lastStudied: DateTime.now(),
    );
    DatabaseService.instance.saveDeck(cramDeck);
    refresh();
  }

  static String _defaultCramTitle(String name, String filterTag) {
    final l10n = AppConfig.getL10n();
    return filterTag.isNotEmpty
        ? l10n.cramDeckTitleWithTag(name, filterTag)
        : l10n.cramDeckTitlePrefix(name);
  }

  static String _defaultCramDescription() {
    return AppConfig.getL10n().cramDeckDefaultDesc;
  }

  void updateDueCount(String deckId, {int? dueCount, int? newCount}) {
    state = state.map((deck) {
      if (deck.id == deckId) {
        final updated = deck.copyWith(
          dueCount: dueCount ?? deck.dueCount,
          newCount: newCount ?? deck.newCount,
          lastStudied: DateTime.now(),
        );
        DatabaseService.instance.saveDeck(updated);
        return updated;
      }
      return deck;
    }).toList();
  }

  void recordStudyProgress(String deckId) {
    state = state.map((deck) {
      if (deck.id == deckId) {
        final remaining = (deck.dueCount > 0) ? deck.dueCount - 1 : 0;
        final updated = deck.copyWith(
          dueCount: remaining,
          lastStudied: DateTime.now(),
        );
        DatabaseService.instance.saveDeck(updated);
        return updated;
      }
      return deck;
    }).toList();
  }

  void deleteDeck(String deckId) {
    DatabaseService.instance.deleteDeck(deckId);
    refresh();
  }

  Future<void> toggleDeckSync(String deckId, bool enabled) async {
    await DatabaseService.instance.toggleDeckSync(deckId, enabled);
    await refresh();
  }
}
