import 'package:shadcn_flutter/shadcn_flutter.dart';

import '../theme/app_tokens.dart';
import 'adaptive_modal.dart';

/// Reusable sort/period selector button paired with an adaptive option sheet/dialog.
class FlankiSortButton<T> extends StatelessWidget {
  final String label;
  final String modalTitle;
  final IconData icon;
  final bool iconOnly;
  final T currentValue;
  final List<({T value, String label})> options;
  final ValueChanged<T> onSelected;

  const FlankiSortButton({
    super.key,
    required this.label,
    required this.modalTitle,
    this.icon = LucideIcons.arrowUpDown,
    this.iconOnly = false,
    required this.currentValue,
    required this.options,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (iconOnly) {
      return Semantics(
        button: true,
        label: label,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minWidth: AppDimensions.touchTargetMin,
            minHeight: AppDimensions.touchTargetMin,
          ),
          child: Center(
            child: IconButton.ghost(
              onPressed: () => _openPicker(context),
              icon: Icon(
                icon,
                size: AppIconSize.md,
                color: theme.colorScheme.foreground,
              ),
            ),
          ),
        ),
      );
    }

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _openPicker(context),
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: Container(
          constraints: const BoxConstraints(
            minHeight: AppDimensions.buttonHeightStandard,
          ),
          padding: AppEdgeInsets.h12v8,
          decoration: const BoxDecoration(borderRadius: AppRadius.borderMd),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: AppIconSize.sm,
                color: theme.colorScheme.mutedForeground,
              ),
              AppGaps.h4,
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.textStyles.nav.copyWith(
                  fontWeight: FontWeight.w500,
                  color: theme.colorScheme.mutedForeground,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _openPicker(BuildContext context) {
    AdaptiveModal.show<void>(
      context: context,
      builder: (modalContext, isDesktop) {
        final theme = Theme.of(modalContext);
        return AdaptiveModalFrame(
          isDesktop: isDesktop,
          header: Padding(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.md + AppSpacing.smPlus,
              isDesktop ? AppSpacing.md : AppSpacing.xs,
              AppSpacing.md + AppSpacing.smPlus,
              AppSpacing.smPlus,
            ),
            child: Text(
              modalTitle,
              style: theme.typography.base.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            0,
            AppSpacing.md,
            AppSpacing.md,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final option in options) ...[
                _SortOptionTile(
                  label: option.label,
                  isSelected: option.value == currentValue,
                  onTap: () {
                    Navigator.of(modalContext).pop();
                    onSelected(option.value);
                  },
                ),
                AppGaps.v4,
              ],
            ],
          ),
        );
      },
    );
  }
}

class _SortOptionTile extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _SortOptionTile({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.colors;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: Container(
          constraints: const BoxConstraints(
            minHeight: AppDimensions.touchTargetMin,
          ),
          padding: AppEdgeInsets.h12v8,
          decoration: BoxDecoration(
            color: isSelected ? colors.surfaceSubtle : AppColors.transparent,
            borderRadius: AppRadius.borderMd,
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: context.textStyles.small.copyWith(
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                    color: theme.colorScheme.foreground,
                  ),
                ),
              ),
              if (isSelected)
                Icon(
                  LucideIcons.check,
                  size: AppIconSize.sm,
                  color: theme.colorScheme.primary,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
