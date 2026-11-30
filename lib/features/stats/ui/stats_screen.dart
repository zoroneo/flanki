import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart';

import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/adaptive_modal.dart';
import '../../../core/widgets/flanki_filter_chip.dart';
import '../../../router/app_router.dart';
import '../../settings/providers/settings_notifier.dart';
import '../providers/stats_notifier.dart';
import 'widgets/stats_heatmap_grid.dart';
import 'widgets/stats_maturity_card.dart';
import 'widgets/stats_retention_card.dart';

/// Displays FSRS retention metrics, activity heatmap, and card maturity status.
class StatsScreen extends HookConsumerWidget {
  const StatsScreen({super.key});

  static String _periodLabel(AppLocalizations l10n, StatsPeriod period) {
    return switch (period) {
      StatsPeriod.days7 => l10n.statsPeriod7Days,
      StatsPeriod.days30 => l10n.statsPeriod30Days,
      StatsPeriod.days90 => l10n.statsPeriod90Days,
      StatsPeriod.all => l10n.statsPeriodAll,
    };
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final l10n = context.l10n;

    final desiredRetention = ref.watch(
      studySettingsProvider.select((s) => s.desiredRetention),
    );
    final period = ref.watch(statsNotifierProvider.select((s) => s.period));

    useEffect(() {
      Future.microtask(() {
        ref.read(statsNotifierProvider.notifier).refresh();
      });
      return null;
    }, const []);

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final isMobile = width < 600;
        final isDesktop = width >= 950;
        final hPadding = isMobile
            ? AppSpacing.pageMobile
            : (isDesktop ? AppSpacing.pageDesktop : AppSpacing.pageTablet);

        return Scaffold(
          headers: [
            Container(
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(
                    color: colors.borderHairline,
                    width: AppDimensions.hairline,
                  ),
                ),
              ),
              child: AppBar(
                leading: isMobile
                    ? [
                        ConstrainedBox(
                          constraints: const BoxConstraints(
                            minWidth: AppDimensions.touchTargetMin,
                            minHeight: AppDimensions.touchTargetMin,
                          ),
                          child: IconButton.ghost(
                            icon: const Icon(
                              LucideIcons.chevronLeft,
                              size: AppIconSize.md,
                            ),
                            onPressed: () {
                              if (context.canPop()) {
                                context.pop();
                              } else {
                                context.go(AppRoutes.decks);
                              }
                            },
                          ),
                        ),
                      ]
                    : const [],
                title: Text(
                  l10n.statsTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style:
                      (isMobile
                              ? context.textStyles.largeBold
                              : context.textStyles.h4)
                          .copyWith(fontWeight: FontWeight.w700),
                ),
                trailing: [
                  if (!isDesktop)
                    _MobilePeriodPill(
                      label: _periodLabel(l10n, period),
                      onTap: () => _showPeriodPicker(context, ref, period),
                    )
                  else
                    _DesktopPeriodSelector(
                      selected: period,
                      onSelected: (p) =>
                          ref.read(statsNotifierProvider.notifier).setPeriod(p),
                    ),
                ],
              ),
            ),
          ],
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
              hPadding,
              AppSpacing.md,
              hPadding,
              AppDimensions.bottomNavClearance,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: isDesktop
                      ? AppDimensions.wideContentMaxWidth
                      : AppDimensions.statsMaxWidth,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Consumer(
                      builder: (context, ref, _) {
                        final stats = ref.watch(statsNotifierProvider);
                        return StatsRetentionCard(
                          stats: stats,
                          desiredRetention: desiredRetention,
                          isDesktop: isDesktop,
                        );
                      },
                    ),
                    AppGaps.v16,
                    Consumer(
                      builder: (context, ref, _) {
                        final heatmap = ref.watch(
                          statsNotifierProvider.select((s) => s.heatmapLevels),
                        );
                        final streak = ref.watch(
                          statsNotifierProvider.select((s) => s.streakDays),
                        );
                        final totalReviews = ref.watch(
                          statsNotifierProvider.select((s) => s.totalReviews),
                        );
                        return StatsHeatmapGrid(
                          heatmapLevels: heatmap,
                          streakDays: streak,
                          totalReviews: totalReviews,
                          showTotalReviews: !isMobile,
                        );
                      },
                    ),
                    AppGaps.v16,
                    Consumer(
                      builder: (context, ref, _) {
                        final stats = ref.watch(statsNotifierProvider);
                        return StatsMaturityCard(stats: stats);
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  void _showPeriodPicker(
    BuildContext context,
    WidgetRef ref,
    StatsPeriod current,
  ) {
    final l10n = context.l10n;
    showAdaptiveModal<void>(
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
              style: theme.typography.large.copyWith(
                fontWeight: FontWeight.w700,
              ),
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
                              _periodLabel(l10n, p),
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

class _MobilePeriodPill extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _MobilePeriodPill({required this.label, required this.onTap});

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

class _DesktopPeriodSelector extends StatelessWidget {
  final StatsPeriod selected;
  final ValueChanged<StatsPeriod> onSelected;

  const _DesktopPeriodSelector({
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
            label: StatsScreen._periodLabel(l10n, StatsPeriod.values[i]),
            isSelected: StatsPeriod.values[i] == selected,
            onTap: () => onSelected(StatsPeriod.values[i]),
          ),
          if (i < StatsPeriod.values.length - 1) AppGaps.h6,
        ],
      ],
    );
  }
}
