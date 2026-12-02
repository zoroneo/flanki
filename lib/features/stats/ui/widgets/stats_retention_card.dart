import 'package:animated_emoji/animated_emoji.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/flanki_animated_emoji.dart';
import '../../../../core/widgets/flanki_hairline_card.dart';
import '../../../../core/widgets/flanki_progress_bar.dart';
import '../../../../core/widgets/flanki_status_pill.dart';
import '../../models/stats_state.dart';
import 'stats_metric_card.dart';

/// Unified FSRS retention & daily KPI hero card matching Stitch `mobile-stats`
/// and `desktop-stats` layouts.
class StatsRetentionCard extends StatelessWidget {
  final StatsData stats;
  final double desiredRetention;
  final bool isDesktop;

  const StatsRetentionCard({
    super.key,
    required this.stats,
    required this.desiredRetention,
    this.isDesktop = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.colors;
    final l10n = context.l10n;

    final hairline = Divider(
      height: AppDimensions.hairline,
      thickness: AppDimensions.hairline,
      color: colors.borderHairline,
    );

    final delta = stats.reviewedTodayDelta;
    final hasReviewBaseline =
        stats.reviewedToday > 0 || stats.reviewedYesterday > 0;
    final deltaText = delta >= 0
        ? l10n.statsDeltaPositive(delta)
        : l10n.statsDeltaNegative(delta);
    final deltaColor = !hasReviewBaseline
        ? theme.colorScheme.mutedForeground
        : (delta >= 0 ? colors.ratingEasyInk : colors.ratingHardInk);

    final kpiPadding = isDesktop
        ? const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.smPlus,
          )
        : AppEdgeInsets.all16;

    final reviewedTile = StatsMetricCard(
      label: l10n.reviewedToday,
      value: l10n.cardsCount(stats.reviewedToday),
      subtext: deltaText,
      subtextColor: deltaColor,
      horizontal: isDesktop,
      padding: kpiPadding,
    );

    final studyTimeTile = StatsMetricCard(
      label: l10n.studyTime,
      value: l10n.statsStudyMinutes(stats.studyTimeMinutes),
      subtext: l10n.statsAvgSecondsPerCard(stats.avgSecondsPerCard),
      horizontal: isDesktop,
      padding: kpiPadding,
    );

    if (isDesktop) {
      return FlankiHairlineCard(
        padding: AppEdgeInsets.zero,
        clipAntiAlias: true,
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: Padding(
                  padding: AppEdgeInsets.all20,
                  child: _RetentionProgressSection(
                    retentionRate: stats.retentionRate,
                    desiredRetention: desiredRetention,
                    isDesktop: true,
                  ),
                ),
              ),
              Container(
                width: AppDimensions.hairline,
                color: colors.borderHairline,
              ),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    Expanded(child: Center(child: reviewedTile)),
                    hairline,
                    Expanded(child: Center(child: studyTimeTile)),
                    hairline,
                    Expanded(
                      child: Center(
                        child: StatsMetricCard(
                          label: l10n.statsStreakTitle,
                          value: l10n.streakDays(stats.streakDays),
                          subtext: '',
                          horizontal: true,
                          padding: kpiPadding,
                          valueLeading: const FlankiAnimatedEmoji(
                            emoji: AnimatedEmojis.fire,
                            size: AppIconSize.smPlus,
                            interactive: true,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }

    return FlankiHairlineCard(
      padding: AppEdgeInsets.zero,
      clipAntiAlias: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: AppEdgeInsets.all16,
            child: _RetentionProgressSection(
              retentionRate: stats.retentionRate,
              desiredRetention: desiredRetention,
              isDesktop: false,
            ),
          ),
          hairline,
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: reviewedTile),
                Container(
                  width: AppDimensions.hairline,
                  color: colors.borderHairline,
                ),
                Expanded(child: studyTimeTile),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RetentionProgressSection extends StatelessWidget {
  final double retentionRate;
  final double desiredRetention;
  final bool isDesktop;

  const _RetentionProgressSection({
    required this.retentionRate,
    required this.desiredRetention,
    required this.isDesktop,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.colors;
    final l10n = context.l10n;

    final pct = (retentionRate * 100).clamp(0.0, 100.0);
    final targetPct = (desiredRetention * 100).round();
    final isReached = retentionRate > 0 && retentionRate >= desiredRetention;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: double.infinity,
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            children: [
              Text(
                l10n.statsRetentionFsrsLabel,
                style: context.textStyles.xSmallSemiBold.copyWith(
                  color: theme.colorScheme.mutedForeground,
                ),
              ),
              if (isReached)
                Container(
                  padding: AppEdgeInsets.h8v4,
                  decoration: BoxDecoration(
                    color: colors.ratingEasySoft,
                    borderRadius: AppRadius.borderFull,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const FlankiAnimatedEmoji(
                        emoji: AnimatedEmojis.sparkles,
                        size: AppIconSize.xsPlus,
                      ),
                      AppGaps.h4,
                      Text(
                        l10n.targetReached,
                        style: context.textStyles.subSemiBold.copyWith(
                          color: colors.ratingEasyInk,
                        ),
                      ),
                    ],
                  ),
                )
              else
                FlankiStatusPill(
                  label: l10n.targetNotReached,
                  tone: FlankiPillTone.brandSoft,
                  borderRadius: AppRadius.borderFull,
                  padding: AppEdgeInsets.h8v4,
                  fontSize: AppTypography.sub,
                ),
            ],
          ),
        ),
        AppGaps.v8,
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.end,
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.xxs,
          children: [
            Text(
              '${pct.toStringAsFixed(1)}%',
              style: context.textStyles.display.copyWith(
                fontFamily: isDesktop
                    ? AppTypography.fontFamilyMono
                    : AppTypography.fontFamilySans,
                fontSize: isDesktop
                    ? AppTypography.displayLarge
                    : AppSpacing.xxl,
                fontWeight: FontWeight.w700,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.xs),
              child: Text(
                l10n.targetSuffix('$targetPct%'),
                style: context.textStyles.smallMuted,
              ),
            ),
          ],
        ),
        AppGaps.v12,
        FlankiProgressBar(
          value: retentionRate,
          height: AppSpacing.sm,
          fillColor: isReached ? colors.ratingEasy : theme.colorScheme.primary,
          semanticLabel: l10n.statsRetentionFsrsLabel,
        ),
      ],
    );
  }
}
