import 'package:shadcn_flutter/shadcn_flutter.dart';

import '../theme/app_tokens.dart';

/// Reusable Stitch-aligned filter pill supporting an optional leading icon and
/// tabular numeric count.
class FlankiFilterChip extends StatelessWidget {
  final String label;
  final int? count;
  final IconData? icon;
  final bool isSelected;
  final VoidCallback onTap;

  const FlankiFilterChip({
    super.key,
    required this.label,
    this.count,
    this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.colors;
    final foreground = isSelected
        ? theme.colorScheme.primaryForeground
        : theme.colorScheme.foreground;
    final countColor = isSelected
        ? theme.colorScheme.primaryForeground.withValues(alpha: 0.75)
        : theme.colorScheme.mutedForeground;

    return Semantics(
      button: true,
      selected: isSelected,
      label: count == null ? label : '$label $count',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          child: Container(
            constraints: const BoxConstraints(
              minHeight: AppDimensions.filterChipHeight,
            ),
            padding: AppEdgeInsets.h12v6,
            decoration: BoxDecoration(
              color: isSelected
                  ? theme.colorScheme.primary
                  : theme.colorScheme.card,
              borderRadius: AppRadius.borderFull,
              border: isSelected
                  ? null
                  : Border.all(
                      color: colors.borderHairline,
                      width: AppDimensions.hairline,
                    ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                if (icon != null) ...[
                  Icon(icon, size: AppIconSize.xsPlus, color: foreground),
                  AppGaps.h4,
                ],
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.textStyles.xSmall.copyWith(
                    height: AppTypography.lineHeightTight,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                    color: foreground,
                  ),
                ),
                if (count != null) ...[
                  AppGaps.h4,
                  Text(
                    '$count',
                    maxLines: 1,
                    style: context.textStyles.sub.copyWith(
                      height: AppTypography.lineHeightTight,
                      fontWeight: FontWeight.w500,
                      color: countColor,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
