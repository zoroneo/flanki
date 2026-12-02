import 'package:go_router/go_router.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart';

import '../../../../core/models/card.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/flanki_sort_button.dart';
import '../../../../router/app_router.dart';
import '../../providers/card_browser_notifier.dart';
import 'card_browser_filter_bar.dart';
import 'card_browser_list_item.dart';
import 'desktop_card_detail_pane.dart';

class BrowserDesktopLayout extends StatelessWidget {
  final ThemeData theme;
  final AppLocalizations l10n;
  final CardFilterType filterType;
  final CardSortOption sortOption;
  final int allCount;
  final int dueCount;
  final int newCount;
  final int flaggedCount;
  final int suspendedCount;
  final CardBrowserNotifier browserNotifier;
  final List<dynamic> decks;
  final Map<String, String> deckMap;
  final List<CardModel> filteredCards;
  final ValueNotifier<String?> selectedCardId;
  final TextEditingController searchController;
  final void Function(CardModel card)? onEditCard;

  const BrowserDesktopLayout({
    super.key,
    required this.theme,
    required this.l10n,
    required this.filterType,
    required this.sortOption,
    required this.allCount,
    required this.dueCount,
    required this.newCount,
    required this.flaggedCount,
    required this.suspendedCount,
    required this.browserNotifier,
    required this.decks,
    required this.deckMap,
    required this.filteredCards,
    required this.selectedCardId,
    required this.searchController,
    this.onEditCard,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      child: Row(
        children: [
          SizedBox(
            width: AppDimensions.browserDetailPaneWidth,
            child: Column(
              children: [
                _buildLeftHeader(context),
                const Divider(height: AppDimensions.hairline),
                Expanded(child: _buildCardList()),
              ],
            ),
          ),
          const VerticalDivider(width: AppDimensions.hairline),
          Expanded(
            child: ValueListenableBuilder<String?>(
              valueListenable: selectedCardId,
              builder: (context, selectedId, _) {
                final currentSelectedCard = filteredCards
                    .cast<CardModel?>()
                    .firstWhere(
                      (c) => c?.id == selectedId,
                      orElse: () =>
                          filteredCards.isNotEmpty ? filteredCards.first : null,
                    );

                return currentSelectedCard != null
                    ? DesktopCardDetailPane(
                        key: ValueKey(currentSelectedCard.id),
                        card: currentSelectedCard,
                        deckTitle: deckMap[currentSelectedCard.deckId],
                        browserNotifier: browserNotifier,
                        onEdit: onEditCard != null
                            ? () => onEditCard!(currentSelectedCard)
                            : null,
                      )
                    : _buildEmptyPreview();
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLeftHeader(BuildContext context) {
    return Container(
      padding: AppEdgeInsets.all16,
      color: theme.colorScheme.background,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: AppDimensions.touchTargetMin,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: TextField(
                    controller: searchController,
                    features: [
                      InputFeature.leading(
                        Icon(
                          LucideIcons.search,
                          size: AppIconSize.md,
                          color: theme.colorScheme.mutedForeground,
                        ),
                      ),
                    ],
                    placeholder: Text(l10n.searchCardsPlaceholder),
                    onChanged: browserNotifier.setSearchQuery,
                  ),
                ),
                AppGaps.h8,
                Tooltip(
                  tooltip: (context) =>
                      TooltipContainer(child: Text(l10n.addCard)),
                  child: SizedBox(
                    width: AppDimensions.touchTargetMin,
                    height: AppDimensions.touchTargetMin,
                    child: IconButton.primary(
                      icon: const Icon(
                        LucideIcons.plus,
                        size: AppIconSize.md,
                      ),
                      onPressed: () => context.push(AppRoutes.editor),
                    ),
                  ),
                ),
              ],
            ),
          ),
          AppGaps.v12,
          CardBrowserFilterChipsRow(
            l10n: l10n,
            filterType: filterType,
            onFilterChanged: browserNotifier.setFilterType,
            allCount: allCount,
            dueCount: dueCount,
            newCount: newCount,
            flaggedCount: flaggedCount,
            suspendedCount: suspendedCount,
            padding: EdgeInsets.zero,
          ),
          AppGaps.v12,
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                l10n.browserCardCountPill(filteredCards.length),
                style: context.textStyles.xSmallMedium.copyWith(
                  color: theme.colorScheme.mutedForeground,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              FlankiSortButton<CardSortOption>(
                label: l10n.sortLabel,
                modalTitle: l10n.sortLabel,
                currentValue: sortOption,
                options: buildBrowserSortOptions(l10n),
                onSelected: browserNotifier.setSortOption,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCardList() {
    if (filteredCards.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              LucideIcons.searchX,
              size: 32,
              color: theme.colorScheme.mutedForeground,
            ),
            AppGaps.v8,
            Text(
              l10n.noCardsFound,
              style: theme.typography.small.copyWith(
                color: theme.colorScheme.mutedForeground,
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      itemCount: filteredCards.length,
      itemBuilder: (context, index) {
        final card = filteredCards[index];

        return ValueListenableBuilder<String?>(
          key: ValueKey(card.id),
          valueListenable: selectedCardId,
          builder: (context, selectedId, _) {
            final isSelected = card.id == selectedId;
            return DesktopCardRowItem(
              card: card,
              deckTitle: deckMap[card.deckId],
              isSelected: isSelected,
              onTap: () => selectedCardId.value = card.id,
            );
          },
        );
      },
    );
  }

  Widget _buildEmptyPreview() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            LucideIcons.fileQuestion,
            size: AppSpacing.xxxl,
            color: theme.colorScheme.mutedForeground,
          ),
          AppGaps.v12,
          Text(
            l10n.noCardSelected,
            style: TextStyle(color: theme.colorScheme.mutedForeground),
          ),
        ],
      ),
    );
  }
}
