import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/adaptive_modal.dart';
import '../../../../core/widgets/flanki_filter_chip.dart';
import '../../providers/stats_notifier.dart';

/// Shared period label formatting and adaptive picker helpers for stats screens.
abstract final class StatsPeriodControls {
  const StatsPeriodControls._();

  static String formatLabel(AppLocalizations l10n, StatsPeriod period) {
    return switch (period) {
      StatsPeriod.days7 => l10n.statsPeriod7Days,
      StatsPeriod.days30 => l10n.statsPeriod30Days,
      StatsPeriod.days90 => l10n.statsPeriod90Days,
      StatsPeriod.all => l10n.statsPeriodAll,
    };
  }

  static void showPicker(
    BuildContext context,
    WidgetRef ref,
    StatsPeriod current,
  ) {
    final l10n = context.l10n;
    AdaptiveModal.show<void>(
      context: context,
      builder: (modalContext, isDesktop) {
        final theme = Theme.of(modalContext);
        final colors = modalContext.colors;
        final modalL10n = modalContext.l10n;

        return AdaptiveModalFrame(
          isDesktop: isDesktop,
          header: Padding(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.md,
              isDesktop ? AppSpacing.md : AppSpacing.xs,
              AppSpacing.md,
              AppSpacing.smPlus,
            ),
            child: Text(
              modalL10n.statsPeriodModalTitle,
              style: theme.typography.large.copyWith(fontWeight: FontWeight.w700),
            ),
          ),
          child: Padding(
            padding: AppEdgeInsets.h16,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final p in StatsPeriod.values)
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () {
                      ref.read(statsNotifierProvider.notifier).setPeriod(p);
                      Navigator.of(modalContext).pop();
                    },
                    child: Container(
                      width: double.infinity,
                      padding: AppEdgeInsets.h12v8,
                      margin: const EdgeInsets.only(bottom: AppSpacing.xs),
                      decoration: BoxDecoration(
                        color: p == current
                            ? colors.surfaceSubtle
                            : AppColors.transparent,
                        borderRadius: AppRadius.borderMd,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              formatLabel(l10n, p),
                              style: modalContext.textStyles.small.copyWith(
                                fontWeight: p == current
                                    ? FontWeight.w600
                                    : FontWeight.w400,
                              ),
                            ),
                          ),
                          if (p == current)
                            Icon(
                              LucideIcons.check,
                              size: AppIconSize.sm,
                              color: theme.colorScheme.primary,
                            ),
                        ],
                      ),
                    ),
                  ),
                AppGaps.v12,
              ],
            ),
          ),
        );
      },
    );
  }
}

class StatsMobilePeriodPill extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const StatsMobilePeriodPill({
    super.key,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.colors;

    return Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 132),
            child: Container(
              padding: AppEdgeInsets.h8v4,
              decoration: BoxDecoration(
                color: colors.surfaceSubtle,
                borderRadius: AppRadius.borderFull,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.textStyles.subSemiBold.copyWith(
                        color: theme.colorScheme.mutedForeground,
                      ),
                    ),
                  ),
                  AppGaps.h2,
                  Icon(
                    LucideIcons.chevronDown,
                    size: AppIconSize.xs,
                    color: theme.colorScheme.mutedForeground,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class StatsDesktopPeriodSelector extends StatelessWidget {
  final StatsPeriod selected;
  final ValueChanged<StatsPeriod> onSelected;

  const StatsDesktopPeriodSelector({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (int i = 0; i < StatsPeriod.values.length; i++) ...[
          FlankiFilterChip(
            label: StatsPeriodControls.formatLabel(l10n, StatsPeriod.values[i]),
            isSelected: StatsPeriod.values[i] == selected,
            onTap: () => onSelected(StatsPeriod.values[i]),
          ),
          if (i < StatsPeriod.values.length - 1) AppGaps.h6,
        ],
      ],
    );
  }
}
