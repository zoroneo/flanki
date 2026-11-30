import 'package:shadcn_flutter/shadcn_flutter.dart';

import '../theme/app_tokens.dart';

/// Reusable equal-width segmented tab control matching Stitch `DESIGN.md`.
class FlankiSegmentedControl<T> extends StatelessWidget {
  final T currentValue;
  final List<({T value, String label})> options;
  final ValueChanged<T> onChanged;
  final bool useBrandFillForSelected;

  const FlankiSegmentedControl({
    super.key,
    required this.currentValue,
    required this.options,
    required this.onChanged,
    this.useBrandFillForSelected = true,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.colors;
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      padding: AppEdgeInsets.all4,
      decoration: BoxDecoration(
        color: colors.surfaceSubtle,
        borderRadius: AppRadius.borderLg,
      ),
      child: Row(
        children: [
          for (var i = 0; i < options.length; i++) ...[
            if (i > 0) AppGaps.h4,
            Expanded(
              child: _SegmentOptionTile(
                label: options[i].label,
                isSelected: options[i].value == currentValue,
                useBrandFill: useBrandFillForSelected,
                isDark: isDark,
                onTap: () => onChanged(options[i].value),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _SegmentOptionTile extends StatelessWidget {
  final String label;
  final bool isSelected;
  final bool useBrandFill;
  final bool isDark;
  final VoidCallback onTap;

  const _SegmentOptionTile({
    required this.label,
    required this.isSelected,
    required this.useBrandFill,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final activeBg = useBrandFill
        ? theme.colorScheme.primary
        : theme.colorScheme.card;
    final activeFg = useBrandFill
        ? theme.colorScheme.primaryForeground
        : theme.colorScheme.foreground;

    return Semantics(
      button: true,
      selected: isSelected,
      label: label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          child: AnimatedContainer(
            duration: AppDurations.short,
            constraints: const BoxConstraints(
              minHeight: AppDimensions.searchToolbarHeight,
            ),
            padding: AppEdgeInsets.h8,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: isSelected ? activeBg : AppColors.transparent,
              borderRadius: AppRadius.borderMd,
              boxShadow: isSelected && !isDark
                  ? [
                      BoxShadow(
                        color: AppColors.lightInkPrimary.withValues(
                          alpha: 0.06,
                        ),
                        blurRadius: 2,
                        offset: const Offset(0, 1),
                      ),
                    ]
                  : null,
            ),
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.textStyles.nav.copyWith(
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                color: isSelected
                    ? activeFg
                    : theme.colorScheme.mutedForeground,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
