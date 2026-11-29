import 'package:shadcn_flutter/shadcn_flutter.dart';

import '../../../../core/theme/app_tokens.dart';

/// Compact KPI cell/row used inside the unified Stats hero card.
class StatsMetricCard extends StatelessWidget {
  final String label;
  final String value;
  final String subtext;
  final Color? subtextColor;
  final Widget? valueLeading;
  final bool horizontal;
  final EdgeInsetsGeometry padding;

  const StatsMetricCard({
    super.key,
    required this.label,
    required this.value,
    required this.subtext,
    this.subtextColor,
    this.valueLeading,
    this.horizontal = false,
    this.padding = AppEdgeInsets.all16,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final valueStyle = context.textStyles.h3.copyWith(
      fontWeight: FontWeight.w700,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    final subStyle = context.textStyles.caption.copyWith(
      fontSize: AppTypography.sub,
      color: subtextColor ?? theme.colorScheme.mutedForeground,
    );

    if (horizontal) {
      return Padding(
        padding: padding,
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.textStyles.xSmallMuted,
                  ),
                  if (subtext.isNotEmpty) ...[
                    AppGaps.v2,
                    Text(
                      subtext,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: subStyle,
                    ),
                  ],
                ],
              ),
            ),
            AppGaps.h12,
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (valueLeading != null) ...[valueLeading!, AppGaps.h4],
                Text(value, style: valueStyle),
              ],
            ),
          ],
        ),
      );
    }

    return Padding(
      padding: padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.textStyles.xSmallMuted,
          ),
          AppGaps.v4,
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (valueLeading != null) ...[
                valueLeading!,
                AppGaps.h4,
              ],
              Flexible(
                child: Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: valueStyle,
                ),
              ),
            ],
          ),
          if (subtext.isNotEmpty) ...[
            AppGaps.v4,
            Text(
              subtext,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: subStyle,
            ),
          ],
        ],
      ),
    );
  }
}
