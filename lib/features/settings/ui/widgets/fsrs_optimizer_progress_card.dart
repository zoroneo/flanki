import 'package:shadcn_flutter/shadcn_flutter.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/flanki_progress_bar.dart';

class FsrsOptimizerProgressCard extends StatelessWidget {
  const FsrsOptimizerProgressCard({
    super.key,
    required this.totalReviews,
    required this.minReviews,
    required this.canOptimize,
    required this.readyMessage,
    required this.notReadyMessage,
  });

  final int totalReviews;
  final int minReviews;
  final bool canOptimize;
  final String readyMessage;
  final String notReadyMessage;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.colors;
    final progress = minReviews > 0 ? (totalReviews / minReviews).clamp(0.0, 1.0) : 0.0;

    return Container(
      padding: AppEdgeInsets.all16,
      decoration: BoxDecoration(
        color: colors.surfaceSubtle,
        borderRadius: AppRadius.borderLg,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  canOptimize ? readyMessage : notReadyMessage,
                  style: TextStyle(
                    fontSize: AppTypography.small,
                    fontWeight: FontWeight.w600,
                    height: 1.4,
                    color: canOptimize
                        ? theme.colorScheme.primary
                        : theme.colorScheme.foreground,
                  ),
                ),
              ),
              AppGaps.h12,
              Text(
                '$totalReviews / $minReviews',
                style: TextStyle(
                  fontSize: AppTypography.small,
                  fontFamily: 'monospace',
                  fontWeight: FontWeight.w700,
                  color: theme.colorScheme.foreground,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
          AppGaps.v12,
          FlankiProgressBar(
            value: progress,
            trackColor: colors.borderHairline,
            fillColor: theme.colorScheme.primary,
          ),
        ],
      ),
    );
  }
}
