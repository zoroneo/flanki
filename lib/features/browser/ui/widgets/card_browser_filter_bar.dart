import 'package:shadcn_flutter/shadcn_flutter.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/flanki_filter_chip.dart';
import '../../models/card_browser_state.dart';

/// Horizontal scrollable filter chips shared by mobile and desktop browser.
class CardBrowserFilterChipsRow extends StatelessWidget {
  /// Shared sort picker options aligned across mobile & desktop card browser.
  static List<({CardSortOption value, String label})> buildSortOptions(
    AppLocalizations l10n,
  ) {
    return [
      (value: CardSortOption.newest, label: l10n.sortNewest),
      (value: CardSortOption.dueSoonest, label: l10n.sortDueSoonest),
      (value: CardSortOption.stabilityDesc, label: l10n.sortStabilityDesc),
      (value: CardSortOption.difficultyDesc, label: l10n.sortDifficultyDesc),
      (value: CardSortOption.alphabetical, label: l10n.sortAlphabetical),
    ];
  }

  final AppLocalizations l10n;
  final CardFilterType filterType;
  final ValueChanged<CardFilterType> onFilterChanged;
  final int allCount;
  final int dueCount;
  final int newCount;
  final int flaggedCount;
  final int suspendedCount;
  final EdgeInsetsGeometry padding;

  const CardBrowserFilterChipsRow({
    super.key,
    required this.l10n,
    required this.filterType,
    required this.onFilterChanged,
    required this.allCount,
    required this.dueCount,
    required this.newCount,
    required this.flaggedCount,
    required this.suspendedCount,
    this.padding = const EdgeInsets.symmetric(horizontal: AppSpacing.md),
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: padding,
      child: Row(
        children: [
          FlankiFilterChip(
            label: l10n.filterAll,
            count: allCount,
            isSelected: filterType == CardFilterType.all,
            onTap: () => onFilterChanged(CardFilterType.all),
          ),
          AppGaps.h8,
          FlankiFilterChip(
            label: l10n.filterDue,
            count: dueCount,
            isSelected: filterType == CardFilterType.due,
            onTap: () => onFilterChanged(CardFilterType.due),
          ),
          AppGaps.h8,
          FlankiFilterChip(
            label: l10n.filterNew,
            count: newCount,
            isSelected: filterType == CardFilterType.newCard,
            onTap: () => onFilterChanged(CardFilterType.newCard),
          ),
          AppGaps.h8,
          FlankiFilterChip(
            label: l10n.filterFlagged,
            count: flaggedCount,
            icon: LucideIcons.flag,
            isSelected: filterType == CardFilterType.flagged,
            onTap: () => onFilterChanged(CardFilterType.flagged),
          ),
          AppGaps.h8,
          FlankiFilterChip(
            label: l10n.filterSuspended,
            count: suspendedCount,
            isSelected: filterType == CardFilterType.suspended,
            onTap: () => onFilterChanged(CardFilterType.suspended),
          ),
        ],
      ),
    );
  }
}

class SearchHeaderDelegate extends SliverPersistentHeaderDelegate {
  final double topPadding;
  final Widget titleRow;
  final Widget searchBox;
  final Widget filterRow;
  final ThemeData theme;

  static const double _titleHeight = 46.0;
  static const double _searchHeight = 50.0;
  static const double _filterHeight = 42.0;
  static const double _bottomGap = 4.0;

  SearchHeaderDelegate({
    required this.topPadding,
    required this.titleRow,
    required this.searchBox,
    required this.filterRow,
    required this.theme,
  });

  @override
  double get minExtent =>
      topPadding + _searchHeight + _filterHeight + _bottomGap;

  @override
  double get maxExtent =>
      topPadding + _titleHeight + _searchHeight + _filterHeight + _bottomGap;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    final colors = context.colors;
    final progress = (shrinkOffset / _titleHeight).clamp(0.0, 1.0);
    final currentTop = (topPadding + _titleHeight - shrinkOffset).clamp(
      topPadding,
      topPadding + _titleHeight,
    );

    return Container(
      color: theme.colorScheme.background,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppDimensions.cardMaxWidth,
          ),
          child: Stack(
            clipBehavior: Clip.hardEdge,
            children: [
              Positioned(
                top: topPadding - (shrinkOffset * 0.8),
                left: 0,
                right: 0,
                height: _titleHeight,
                child: Opacity(
                  opacity: (1.0 - progress * 1.8).clamp(0.0, 1.0),
                  child: titleRow,
                ),
              ),
              Positioned(
                top: currentTop,
                left: 0,
                right: 0,
                height: _searchHeight,
                child: searchBox,
              ),
              Positioned(
                top: currentTop + _searchHeight,
                left: 0,
                right: 0,
                height: _filterHeight,
                child: filterRow,
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: Container(
                  height: AppDimensions.hairline,
                  color: colors.borderHairline,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  bool shouldRebuild(covariant SearchHeaderDelegate oldDelegate) {
    return oldDelegate.topPadding != topPadding ||
        oldDelegate.titleRow != titleRow ||
        oldDelegate.searchBox != searchBox ||
        oldDelegate.filterRow != filterRow ||
        oldDelegate.theme != theme;
  }
}
