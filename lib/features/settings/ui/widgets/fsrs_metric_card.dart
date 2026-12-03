import 'package:shadcn_flutter/shadcn_flutter.dart';

import '../../../../core/theme/app_tokens.dart';

/// Reusable metric well displaying before/after comparison with percentage improvement.
class FsrsMetricCard extends StatelessWidget {
  final String title;
  final double baseline;
  final double optimized;
  final double gainPercent;
  final String defaultLabel;

  const FsrsMetricCard({
    super.key,
    required this.title,
    required this.baseline,
    required this.optimized,
    required this.gainPercent,
    required this.defaultLabel,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.colors;

    return Container(
      padding: AppEdgeInsets.all12,
      decoration: BoxDecoration(
        color: colors.surfaceSubtle,
        borderRadius: AppRadius.borderLg,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: AppTypography.xSmall,
              fontWeight: FontWeight.w600,
              color: theme.colorScheme.mutedForeground,
            ),
          ),
          AppGaps.v6,
          Wrap(
            spacing: AppSpacing.s6,
            runSpacing: AppSpacing.xxs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                optimized.toStringAsFixed(4),
                style: TextStyle(
                  fontSize: AppTypography.large,
                  fontFamily: 'monospace',
                  fontWeight: FontWeight.w700,
                  color: theme.colorScheme.foreground,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              Text(
                '(${gainPercent >= 0 ? '-' : '+'}${gainPercent.abs().toStringAsFixed(1)}%)',
                style: TextStyle(
                  fontSize: AppTypography.xSmall,
                  fontFamily: 'monospace',
                  fontWeight: FontWeight.w700,
                  color: gainPercent >= 0
                      ? colors.success
                      : theme.colorScheme.destructive,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
          AppGaps.v4,
          Text(
            '$defaultLabel: ${baseline.toStringAsFixed(4)}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: AppTypography.xSmall,
              fontFamily: 'monospace',
              color: theme.colorScheme.mutedForeground,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}
