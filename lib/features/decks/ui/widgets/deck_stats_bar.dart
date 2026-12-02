import 'package:animated_emoji/animated_emoji.dart';
import 'package:go_router/go_router.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/flanki_animated_emoji.dart';
import '../../../../core/widgets/flanki_hairline_card.dart';
import '../../../../core/widgets/flanki_progress_bar.dart';
import '../../../../router/app_router.dart';

class DeckStatsBar extends StatelessWidget {
  final int totalDue;
  final int totalNew;
  final int streakDays;
  final double desiredRetention;
  final int reviewedToday;
  final int dailyGoal;
  final bool isDesktop;
  final VoidCallback? onTap;

  const DeckStatsBar({
    super.key,
    required this.totalDue,
    required this.totalNew,
    required this.streakDays,
    required this.desiredRetention,
    this.reviewedToday = 0,
    this.dailyGoal = 0,
    this.isDesktop = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.colors;
    final l10n = context.l10n;
    final goal = dailyGoal > 0 ? dailyGoal : (reviewedToday + totalDue);
    final ratio = goal > 0 ? (reviewedToday / goal).clamp(0.0, 1.0) : 0.0;
    final percent = (ratio * 100).round();

    if (isDesktop) {
      return _buildDesktopRow(context, theme, colors, l10n, goal, ratio, percent);
    }

    return FlankiHairlineCard(
      padding: AppEdgeInsets.zero,
      clipAntiAlias: true,
      onTap: onTap ?? () => context.go(AppRoutes.stats),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: AppEdgeInsets.h16v12,
            child: _buildStreakHeader(context, theme, l10n),
          ),
          const Divider(height: AppDimensions.hairline),
          _buildSplitMetrics(theme, colors, l10n),
          const Divider(height: AppDimensions.hairline),
          Padding(
            padding: AppEdgeInsets.h16v12,
            child: _buildDailyProgress(
              context,
              theme,
              l10n,
              reviewedToday,
              goal,
              percent,
              ratio,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStreakHeader(
    BuildContext context,
    ThemeData theme,
    dynamic l10n,
  ) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Row(
            children: [
              const FlankiAnimatedEmoji(
                emoji: AnimatedEmojis.fire,
                size: AppIconSize.md,
                interactive: true,
              ),
              AppGaps.h8,
              Flexible(
                child: Text(
                  l10n.streakDaysBadge(streakDays),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.textStyles.mediumBold,
                ),
              ),
            ],
          ),
        ),
        AppGaps.h8,
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              l10n.targetRetentionBadge('${(desiredRetention * 100).toInt()}%'),
              style: context.textStyles.xSmallMedium.copyWith(
                color: theme.colorScheme.mutedForeground,
              ),
            ),
            AppGaps.h2,
            Icon(
              LucideIcons.chevronRight,
              size: AppIconSize.sm,
              color: theme.colorScheme.mutedForeground,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSplitMetrics(
    ThemeData theme,
    AppColorsExtension colors,
    dynamic l10n,
  ) {
    final dueBg = totalDue > 0 ? colors.ratingAgainSoft : colors.surfaceSubtle;
    final dueFg = totalDue > 0
        ? colors.ratingAgainInk
        : theme.colorScheme.foreground;
    final dueLabelColor = totalDue > 0
        ? colors.ratingAgainInk
        : theme.colorScheme.mutedForeground;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: _StatWellCell(
              backgroundColor: dueBg,
              icon: LucideIcons.clock,
              iconColor: dueFg,
              value: '$totalDue',
              valueColor: dueFg,
              label: l10n.dueCards,
              labelColor: dueLabelColor,
            ),
          ),
          Container(
            width: AppDimensions.hairline,
            color: theme.colorScheme.border,
          ),
          Expanded(
            child: _StatWellCell(
              backgroundColor: colors.surfaceSubtle,
              icon: LucideIcons.sparkles,
              iconColor: theme.colorScheme.foreground,
              value: '$totalNew',
              valueColor: theme.colorScheme.foreground,
              label: l10n.newCards,
              labelColor: theme.colorScheme.mutedForeground,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDailyProgress(
    BuildContext context,
    ThemeData theme,
    dynamic l10n,
    int reviewed,
    int goal,
    int percent,
    double ratio,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                l10n.reviewedTodayProgress(reviewed, goal),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.textStyles.xSmallMedium.copyWith(
                  color: theme.colorScheme.mutedForeground,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
            AppGaps.h8,
            Text(
              '$percent%',
              style: context.textStyles.xSmallSemiBold.copyWith(
                color: theme.colorScheme.foreground,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
        AppGaps.v6,
        FlankiProgressBar(value: ratio),
      ],
    );
  }

  Widget _buildDesktopRow(
    BuildContext context,
    ThemeData theme,
    AppColorsExtension colors,
    dynamic l10n,
    int goal,
    double ratio,
    int percent,
  ) {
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
                    const Icon(
                      LucideIcons.flame,
                      size: 22,
                      color: Color(0xFFEA580C),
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

class _StatWellCell extends StatelessWidget {
  final Color backgroundColor;
  final IconData icon;
  final Color iconColor;
  final String value;
  final Color valueColor;
  final String label;
  final Color labelColor;

  const _StatWellCell({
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
