import 'package:animated_emoji/animated_emoji.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/flanki_animated_emoji.dart';
import '../../../../core/widgets/flanki_hairline_card.dart';

/// Activity heatmap card displaying daily review intensity across weeks.
class StatsHeatmapGrid extends StatelessWidget {
  final List<List<int>> heatmapLevels;
  final int streakDays;
  final int? totalReviews;
  final bool showTotalReviews;
  final bool isDesktop;

  const StatsHeatmapGrid({
    super.key,
    required this.heatmapLevels,
    required this.streakDays,
    this.totalReviews,
    this.showTotalReviews = false,
    this.isDesktop = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.colors;
    final l10n = context.l10n;

    final rawLevels = heatmapLevels.isEmpty
        ? List.generate(AppConfig.heatmapTotalWeeks, (_) => List.filled(7, 0))
        : heatmapLevels;
    final levels = !isDesktop && rawLevels.length > AppConfig.heatmapMobileWeeks
        ? rawLevels.sublist(rawLevels.length - AppConfig.heatmapMobileWeeks)
        : rawLevels;

    return FlankiHairlineCard(
      padding: isDesktop ? AppEdgeInsets.all20 : AppEdgeInsets.all16,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.studyHistory,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.textStyles.smallSemiBold,
                ),
              ),
              AppGaps.h8,
              if (isDesktop) ...[
                if (showTotalReviews && totalReviews != null)
                  Text(
                    l10n.statsTotalReviewsInPeriod(totalReviews!),
                    style: context.textStyles.xSmallMuted.copyWith(
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
              ] else
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const FlankiAnimatedEmoji(
                      emoji: AnimatedEmojis.fire,
                      size: AppIconSize.smPlus,
                      interactive: true,
                    ),
                    AppGaps.h4,
                    Text(
                      l10n.streakDays(streakDays),
                      style: context.textStyles.xSmallSemiBold.copyWith(
                        color: streakDays > 0
                            ? colors.streakFlame
                            : theme.colorScheme.mutedForeground,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
            ],
          ),
          AppGaps.v12,
          LayoutBuilder(
            builder: (context, constraints) {
              final cols = levels.length;
              if (isDesktop) {
                return Row(
                  children: [
                    for (int w = 0; w < cols; w++) ...[
                      Expanded(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            for (int d = 0; d < 7; d++) ...[
                              AspectRatio(
                                aspectRatio: 1.0,
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    color: _levelColor(
                                      context,
                                      d < levels[w].length ? levels[w][d] : 0,
                                    ),
                                    borderRadius: AppRadius.borderSm,
                                  ),
                                ),
                              ),
                              if (d < 6) AppGaps.v4,
                            ],
                          ],
                        ),
                      ),
                      if (w < cols - 1) AppGaps.h4,
                    ],
                  ],
                );
              }

              final gap = constraints.maxWidth >= 560
                  ? AppSpacing.xs
                  : AppSpacing.s3;
              final rawCellSize =
                  (constraints.maxWidth - gap * (cols - 1)) / cols;
              final cellSize = rawCellSize.clamp(6.0, 20.0);
              final cellRadius = cellSize >= 14
                  ? AppRadius.borderSm
                  : AppRadius.borderXs;

              return Center(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (int w = 0; w < cols; w++) ...[
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          for (int d = 0; d < 7; d++) ...[
                            Container(
                              width: cellSize,
                              height: cellSize,
                              decoration: BoxDecoration(
                                color: _levelColor(
                                  context,
                                  d < levels[w].length ? levels[w][d] : 0,
                                ),
                                borderRadius: cellRadius,
                              ),
                            ),
                            if (d < 6)
                              SizedBox(height: gap), // allow-magic-dimension
                          ],
                        ],
                      ),
                      if (w < cols - 1)
                        SizedBox(width: gap), // allow-magic-dimension
                    ],
                  ],
                ),
              );
            },
          ),
          AppGaps.v12,
          Row(
            children: [
              if (!isDesktop && showTotalReviews && totalReviews != null)
                Expanded(
                  child: Text(
                    l10n.statsTotalReviewsInPeriod(totalReviews!),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.textStyles.caption,
                  ),
                )
              else
                const Spacer(),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(l10n.less, style: context.textStyles.caption),
                  AppGaps.h6,
                  for (int level = 0; level <= 3; level++) ...[
                    Container(
                      width: AppDimensions.legendColorDotSize,
                      height: AppDimensions.legendColorDotSize,
                      decoration: BoxDecoration(
                        color: _levelColor(context, level),
                        borderRadius: AppRadius.borderXs,
                      ),
                    ),
                    if (level < 3) AppGaps.h4,
                  ],
                  AppGaps.h6,
                  Text(l10n.more, style: context.textStyles.caption),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Color _levelColor(BuildContext context, int level) {
    final colors = context.colors;
    return switch (level) {
      0 => colors.surfaceSubtle,
      1 => colors.heatmapL1,
      2 => colors.heatmapL2,
      _ => colors.heatmapL3,
    };
  }
}
