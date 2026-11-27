import 'package:shadcn_flutter/shadcn_flutter.dart';

import '../theme/app_tokens.dart';

/// Reusable horizontal hairline divider with a centered muted text label.
class FlankiLabelDivider extends StatelessWidget {
  final String label;
  final EdgeInsetsGeometry padding;

  const FlankiLabelDivider({
    super.key,
    required this.label,
    this.padding = AppEdgeInsets.h16,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: padding,
      child: Row(
        children: [
          const Expanded(child: Divider(height: AppDimensions.hairline)),
          AppGaps.h12,
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.textStyles.xSmallMedium.copyWith(
              color: theme.colorScheme.mutedForeground,
            ),
          ),
          AppGaps.h12,
          const Expanded(child: Divider(height: AppDimensions.hairline)),
        ],
      ),
    );
  }
}
