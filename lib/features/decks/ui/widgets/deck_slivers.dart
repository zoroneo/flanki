import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/models/deck.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../router/app_router.dart';
import 'deck_card.dart';
import 'grouped_deck_card.dart';

class DeckSlivers extends StatelessWidget {
  final List<MapEntry<String, List<DeckModel>>> groupedEntries;
  final List<DeckModel> standaloneDecks;
  final String searchQuery;

  const DeckSlivers({
    super.key,
    required this.groupedEntries,
    required this.standaloneDecks,
    required this.searchQuery,
  });

  @override
  Widget build(BuildContext context) {
    return const SizedBox.shrink(); // Not used directly, helper creates list of slivers
  }

  static List<Widget> buildList({
    required BuildContext context,
    required List<MapEntry<String, List<DeckModel>>> groupedEntries,
    required List<DeckModel> standaloneDecks,
    required String searchQuery,
    bool isDesktop = false,
  }) {
    final horizontalPadding = EdgeInsets.symmetric(
      horizontal: isDesktop ? AppSpacing.xl : AppSpacing.md,
    );

    return [
      if (groupedEntries.isNotEmpty)
        SliverPadding(
          padding: horizontalPadding,
          sliver: SliverList.separated(
            itemCount: groupedEntries.length,
            separatorBuilder: (context, index) => AppGaps.v12,
            itemBuilder: (context, index) {
              final entry = groupedEntries[index];
              return GroupedDeckCard(
                key: AppWidgetKeys.deckGroup(entry.key),
                parentName: entry.key,
                subdecks: entry.value,
                autoExpand: searchQuery.isNotEmpty,
                isPrimaryCta: index == 0,
                onStudyDeck: (deckId) {
                  context.push(AppRoutes.study(deckId));
                },
              );
            },
          ),
        ),
      if (groupedEntries.isNotEmpty && standaloneDecks.isNotEmpty)
        const SliverToBoxAdapter(child: AppGaps.v12),
      if (standaloneDecks.isNotEmpty)
        SliverPadding(
          padding: horizontalPadding,
          sliver: isDesktop
              ? SliverGrid.builder(
                  itemCount: standaloneDecks.length,
                  gridDelegate:
                      const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        mainAxisSpacing: AppSpacing.md,
                        crossAxisSpacing: AppSpacing.md,
                        mainAxisExtent: 158,
                      ),
                  itemBuilder: (context, index) {
                    final deck = standaloneDecks[index];
                    return DeckCard(
                      key: AppWidgetKeys.deck(deck.id),
                      deckId: deck.id,
                      title: deck.title,
                      description: deck.description,
                      dueCount: deck.dueCount,
                      newCount: deck.newCount,
                      totalCount: deck.totalCount,
                      isPrimaryCta: groupedEntries.isEmpty && index == 0,
                      isDesktop: true,
                      onStudy: () {
                        context.push(AppRoutes.study(deck.id));
                      },
                    );
                  },
                )
              : SliverList.separated(
                  itemCount: standaloneDecks.length,
                  separatorBuilder: (context, index) => AppGaps.v12,
                  itemBuilder: (context, index) {
                    final deck = standaloneDecks[index];
                    return DeckCard(
                      key: AppWidgetKeys.deck(deck.id),
                      deckId: deck.id,
                      title: deck.title,
                      description: deck.description,
                      dueCount: deck.dueCount,
                      newCount: deck.newCount,
                      totalCount: deck.totalCount,
                      isPrimaryCta: groupedEntries.isEmpty && index == 0,
                      onStudy: () {
                        context.push(AppRoutes.study(deck.id));
                      },
                    );
                  },
                ),
        ),
    ];
  }
}
