import 'package:go_router/go_router.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/flanki_hairline_card.dart';
import '../../../../core/widgets/flanki_progress_bar.dart';
import '../../../../router/app_router.dart';

/// Desktop 4-cell KPI strip displayed above the Decks grid.
class DeckDesktopStatsBanner extends StatelessWidget {
  final int totalDue;
  final int totalNew;
  final int streakDays;
  final double desiredRetention;
  final int reviewedToday;
  final int goal;
  final double ratio;
  final int percent;
  final VoidCallback? onTap;

  const DeckDesktopStatsBanner({
    super.key,
    required this.totalDue,
    required this.totalNew,
    required this.streakDays,
    required this.desiredRetention,
    required this.reviewedToday,
    required this.goal,
    required this.ratio,
    required this.percent,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.colors;
    final l10n = context.l10n;

    final divider = Container(
      width: AppDimensions.hairline,
      color: theme.colorScheme.border,
    );

    return FlankiHairlineCard(
      padding: AppEdgeInsets.zero,
      clipAntiAlias: true,
      onTap: onTap ?? () => context.go(AppRoutes.stats),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Padding(
                padding: AppEdgeInsets.all16,
                child: Row(
                  children: [
                    Icon(
                      LucideIcons.flame,
                      size: AppIconSize.lg,
                      color: colors.streakFlame,
                    ),
                    AppGaps.h12,
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            l10n.targetRetentionBadge(
                              '${(desiredRetention * 100).toInt()}%',
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.textStyles.xSmallMedium.copyWith(
                              color: theme.colorScheme.mutedForeground,
                            ),
                          ),
                          AppGaps.v2,
                          Text(
                            l10n.streakDaysBadge(streakDays),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.textStyles.bodySemiBold.copyWith(
                              fontWeight: FontWeight.w700,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            divider,
            Expanded(
              child: Padding(
                padding: AppEdgeInsets.all16,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      l10n.dueCards,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.textStyles.xSmallMedium.copyWith(
                        color: theme.colorScheme.mutedForeground,
                      ),
                    ),
                    AppGaps.v2,
                    Text(
                      '$totalDue',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.textStyles.h3.copyWith(
                        fontFamily: AppTypography.fontFamilyMono,
                        fontWeight: FontWeight.w700,
                        height: AppTypography.lineHeightTight,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            divider,
            Expanded(
              child: Padding(
                padding: AppEdgeInsets.all16,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      l10n.newCards,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.textStyles.xSmallMedium.copyWith(
                        color: theme.colorScheme.mutedForeground,
                      ),
                    ),
                    AppGaps.v2,
                    Text(
                      '$totalNew',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.textStyles.h3.copyWith(
                        fontFamily: AppTypography.fontFamilyMono,
                        fontWeight: FontWeight.w700,
                        color: colors.ratingGoodInk,
                        height: AppTypography.lineHeightTight,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            divider,
            Expanded(
              child: Padding(
                padding: AppEdgeInsets.all16,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '$percent%',
                          style: context.textStyles.xSmallMedium.copyWith(
                            color: theme.colorScheme.mutedForeground,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                        Text(
                          '$reviewedToday/$goal',
                          style: context.textStyles.xSmallSemiBold.copyWith(
                            fontFamily: AppTypography.fontFamilyMono,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                    ),
                    AppGaps.v6,
                    FlankiProgressBar(value: ratio),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Mobile split metric cell inside [DeckStatsBar].
class DeckStatWellCell extends StatelessWidget {
  final Color backgroundColor;
  final IconData icon;
  final Color iconColor;
  final String value;
  final Color valueColor;
  final String label;
  final Color labelColor;

  const DeckStatWellCell({
    super.key,
    required this.backgroundColor,
    required this.icon,
    required this.iconColor,
    required this.value,
    required this.valueColor,
    required this.label,
    required this.labelColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: backgroundColor,
      padding: AppEdgeInsets.h16v12,
      child: Row(
        children: [
          Icon(icon, size: AppIconSize.md, color: iconColor),
          AppGaps.h12,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.textStyles.h3.copyWith(
                    fontWeight: FontWeight.w700,
                    color: valueColor,
                    height: AppTypography.lineHeightTight,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                AppGaps.v2,
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.textStyles.xSmallMedium.copyWith(
                    color: labelColor,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
