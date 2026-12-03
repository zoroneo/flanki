import 'package:shadcn_flutter/shadcn_flutter.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/flanki_hairline_card.dart';
import '../../models/stats_state.dart';

/// Card maturity breakdown displaying segmented distribution bar and
/// hairline-divided Mature / Learning / New counts.
class StatsMaturityCard extends StatelessWidget {
  final StatsData stats;
  final bool isDesktop;

  const StatsMaturityCard({
    super.key,
    required this.stats,
    this.isDesktop = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.colors;
    final l10n = context.l10n;
    final total = stats.totalTrackedCards;

    final newDotColor = theme.colorScheme.mutedForeground.withValues(
      alpha: 0.45,
    );

    final hairline = Divider(
      height: AppDimensions.hairline,
      thickness: AppDimensions.hairline,
      color: colors.borderHairline,
    );

    return FlankiHairlineCard(
      padding: AppEdgeInsets.zero,
      clipAntiAlias: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: isDesktop
            ? MainAxisAlignment.spaceBetween
            : MainAxisAlignment.start,
        children: [
          Padding(
            padding: isDesktop ? AppEdgeInsets.all20 : AppEdgeInsets.all16,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.statsCardMaturityTitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.textStyles.smallSemiBold,
                      ),
                    ),
                    AppGaps.h8,
                    Text(
                      l10n.cardsCount(total),
                      style: context.textStyles.xSmallMuted.copyWith(
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
                AppGaps.v12,
                ClipRRect(
                  borderRadius: AppRadius.borderFull,
                  child: Container(
                    height: AppSpacing.sm,
                    width: double.infinity,
                    color: colors.surfaceSubtle,
                    child: total == 0
                        ? const SizedBox.shrink()
                        : Row(
                            children: [
                              if (stats.matureCardsCount > 0)
                                Expanded(
                                  flex: stats.matureCardsCount,
                                  child: ColoredBox(color: colors.ratingEasy),
                                ),
                              if (stats.learningCardsCount > 0)
                                Expanded(
                                  flex: stats.learningCardsCount,
                                  child: ColoredBox(color: colors.ratingGood),
                                ),
                              if (stats.newCardsCount > 0)
                                Expanded(
                                  flex: stats.newCardsCount,
                                  child: ColoredBox(color: newDotColor),
                                ),
                            ],
                          ),
                  ),
                ),
              ],
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              hairline,
              _MaturityRow(
                dotColor: colors.ratingEasy,
                label: l10n.statsMatureDetailLabel,
                count: stats.matureCardsCount,
                total: total,
                isDesktop: isDesktop,
              ),
              hairline,
              _MaturityRow(
                dotColor: colors.ratingGood,
                label: l10n.cardStateLearning,
                count: stats.learningCardsCount,
                total: total,
                isDesktop: isDesktop,
              ),
              hairline,
              _MaturityRow(
                dotColor: newDotColor,
                label: l10n.statsNewCardsLabel,
                count: stats.newCardsCount,
                total: total,
                isDesktop: isDesktop,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MaturityRow extends StatelessWidget {
  final Color dotColor;
  final String label;
  final int count;
  final int total;
  final bool isDesktop;

  const _MaturityRow({
    required this.dotColor,
    required this.label,
    required this.count,
    required this.total,
    this.isDesktop = false,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final percent = total == 0 ? 0 : (count * 100 / total).round();

    return Padding(
      padding: isDesktop
          ? const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.smPlus,
            )
          : AppEdgeInsets.h16v12,
      child: Row(
        children: [
          Container(
            width: AppDimensions.statusDotSize,
            height: AppDimensions.statusDotSize,
            decoration: BoxDecoration(
              color: dotColor,
              borderRadius: AppRadius.borderFull,
            ),
          ),
          AppGaps.h8,
          Expanded(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.textStyles.small,
            ),
          ),
          AppGaps.h8,
          Text(
            l10n.statsCountWithPercent(count, percent),
            style: context.textStyles.xSmallSemiBold.copyWith(
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}
