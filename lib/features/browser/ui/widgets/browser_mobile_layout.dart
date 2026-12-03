import 'package:animated_emoji/animated_emoji.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart';

import '../../../../core/models/card.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/flanki_animated_emoji.dart';
import '../../../../core/widgets/flanki_sort_button.dart';
import '../../../../core/widgets/flanki_status_pill.dart';
import '../../../../router/app_router.dart';
import '../../providers/card_browser_notifier.dart';
import 'card_browser_filter_bar.dart';
import 'card_browser_list_item.dart';

class BrowserMobileLayout extends StatelessWidget {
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
  final TextEditingController searchController;
  final double topPadding;
  final int visibleCount;
  final bool hasMore;
  final ValueNotifier<int> displayedCount;
  final void Function(CardModel) openCardDetail;

  const BrowserMobileLayout({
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
    required this.searchController,
    required this.topPadding,
    required this.visibleCount,
    required this.hasMore,
    required this.displayedCount,
    required this.openCardDetail,
  });

  @override
  Widget build(BuildContext context) {
    final mediaPadding = MediaQuery.paddingOf(context);
    final bottomPadding = mediaPadding.bottom;
    final keyboardBottom = MediaQuery.viewInsetsOf(context).bottom;
    final isKeyboardOpen = keyboardBottom > 0;

    return Scaffold(
      resizeToAvoidBottomInset: false,
      child: Stack(
        children: [
          CustomScrollView(
            slivers: [
              SliverPersistentHeader(
                pinned: true,
                delegate: SearchHeaderDelegate(
                  topPadding: topPadding,
                  theme: theme,
                  titleRow: _buildTitleRow(context),
                  searchBox: _buildSearchBox(),
                  filterRow: _buildFilterRow(),
                ),
              ),
              _buildCardListSliver(),
              SliverToBoxAdapter(
                child: SizedBox(
                  height:
                      AppDimensions.bottomNavClearance +
                      bottomPadding +
                      keyboardBottom,
                ),
              ),
            ],
          ),
          if (!isKeyboardOpen)
            Positioned(
              bottom: bottomPadding + AppSpacing.xl,
              right: AppSpacing.lg,
              child: Semantics(
                button: true,
                label: l10n.browserAddCardTooltip,
                child: GestureDetector(
                  onTap: () {
                    HapticFeedback.lightImpact();
                    context.push(AppRoutes.editor);
                  },
                  child: MouseRegion(
                    cursor: SystemMouseCursors.click,
                    child: Container(
                      width: AppDimensions.fabMobileSize,
                      height: AppDimensions.fabMobileSize,
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primary,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: theme.colorScheme.primary.withValues(
                              alpha: 0.25,
                            ),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Center(
                        child: Icon(
                          LucideIcons.plus,
                          color: theme.colorScheme.primaryForeground,
                          size: AppIconSize.lg,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildTitleRow(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Semantics(
            button: true,
            label: l10n.browserBackTooltip,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                minWidth: AppDimensions.touchTargetMin,
                minHeight: AppDimensions.touchTargetMin,
              ),
              child: Center(
                child: IconButton.ghost(
                  icon: const Icon(LucideIcons.arrowLeft, size: AppIconSize.md),
                  onPressed: () {
                    if (context.canPop()) {
                      context.pop();
                    } else {
                      context.go(AppRoutes.decks);
                    }
                  },
                ),
              ),
            ),
          ),
          AppGaps.h4,
          Expanded(
            child: Row(
              children: [
                Flexible(
                  child: Text(
                    l10n.browserScreenTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.textStyles.largeBold.copyWith(
                      letterSpacing: -0.36,
                    ),
                  ),
                ),
                AppGaps.h8,
                FlankiStatusPill(
                  label: l10n.browserCardCountPill(filteredCards.length),
                  tone: FlankiPillTone.neutral,
                  foregroundColor: theme.colorScheme.mutedForeground,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: AppSpacing.xxs + 1,
                  ),
                  borderRadius: AppRadius.borderFull,
                  fontWeight: FontWeight.w500,
                ),
              ],
            ),
          ),
          FlankiSortButton<CardSortOption>(
            label: l10n.browserSortTooltip,
            modalTitle: l10n.sortLabel,
            iconOnly: true,
            currentValue: sortOption,
            options: CardBrowserFilterChipsRow.buildSortOptions(l10n),
            onSelected: browserNotifier.setSortOption,
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBox() {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs,
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          minHeight: AppDimensions.touchTargetMin,
        ),
        child: TextField(
          controller: searchController,
          features: [
            InputFeature.leading(
              Icon(
                LucideIcons.search,
                size: AppIconSize.sm,
                color: theme.colorScheme.mutedForeground,
              ),
            ),
          ],
          placeholder: Text(l10n.searchCardsPlaceholder),
          onChanged: browserNotifier.setSearchQuery,
        ),
      ),
    );
  }

  Widget _buildFilterRow() {
    return Align(
      alignment: Alignment.centerLeft,
      child: CardBrowserFilterChipsRow(
        l10n: l10n,
        filterType: filterType,
        onFilterChanged: browserNotifier.setFilterType,
        allCount: allCount,
        dueCount: dueCount,
        newCount: newCount,
        flaggedCount: flaggedCount,
        suspendedCount: suspendedCount,
      ),
    );
  }

  Widget _buildCardListSliver() {
    if (filteredCards.isEmpty) {
      return SliverFillRemaining(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const FlankiAnimatedEmoji(emoji: AnimatedEmojis.eyes, size: 48.0),
              AppGaps.v12,
              Text(
                l10n.noCardsFound,
                style: theme.typography.small.copyWith(
                  color: theme.colorScheme.mutedForeground,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return SliverPadding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.smPlus,
      ),
      sliver: SliverList(
        delegate: SliverChildBuilderDelegate((context, index) {
          if (index == visibleCount) {
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
              child: Center(
                child: OutlineButton(
                  child: Text(l10n.loadMoreCards),
                  onPressed: () => displayedCount.value += 30,
                ),
              ),
            );
          }

          final card = filteredCards[index];
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppDimensions.cardMaxWidth,
              ),
              child: MobileCardRowItem(
                key: AppWidgetKeys.card(card.id),
                card: card,
                deckTitle: deckMap[card.deckId],
                onTap: () => openCardDetail(card),
              ),
            ),
          );
        }, childCount: visibleCount + (hasMore ? 1 : 0)),
      ),
    );
  }
}
