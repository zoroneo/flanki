import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart';

import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/flanki_desktop_header.dart';
import '../../../core/widgets/flanki_status_pill.dart';
import '../../../router/app_router.dart';
import '../../settings/providers/settings_notifier.dart';
import '../providers/stats_notifier.dart';
import 'widgets/exam_analytics_card.dart';
import 'widgets/stats_forecast_card.dart';
import 'widgets/stats_heatmap_grid.dart';
import 'widgets/stats_maturity_card.dart';
import 'widgets/stats_period_controls.dart';
import 'widgets/stats_retention_card.dart';
import 'widgets/toeic_study_hub_card.dart';

/// Displays FSRS retention metrics, activity heatmap, and card maturity status.
class StatsScreen extends HookConsumerWidget {
  const StatsScreen({super.key});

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
            : AppSpacing.pageTablet;
        final sectionGap = isDesktop ? AppGaps.v20 : AppGaps.v16;

        return Scaffold(
          headers: [
            if (isDesktop)
              FlankiDesktopHeader(
                child: Row(
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          Flexible(
                            child: Text(
                              l10n.statsTitle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: context.textStyles.h4.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          AppGaps.h8,
                          const FlankiStatusPill(
                            label: 'FSRS v5',
                            tone: FlankiPillTone.neutral,
                            borderRadius: AppRadius.borderMd,
                            padding: AppEdgeInsets.h8v4,
                            fontSize: AppTypography.xSmall,
                          ),
                        ],
                      ),
                    ),
                    AppGaps.h16,
                    StatsDesktopPeriodSelector(
                      selected: period,
                      onSelected: (p) =>
                          ref.read(statsNotifierProvider.notifier).setPeriod(p),
                    ),
                  ],
                ),
              )
            else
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
                    StatsMobilePeriodPill(
                      label: StatsPeriodControls.formatLabel(l10n, period),
                      onTap: () =>
                          StatsPeriodControls.showPicker(context, ref, period),
                    ),
                  ],
                ),
              ),
          ],
          child: SingleChildScrollView(
            padding: isDesktop
                ? const EdgeInsets.fromLTRB(
                    AppSpacing.xl,
                    AppSpacing.xl,
                    AppSpacing.xl,
                    AppSpacing.xxl,
                  )
                : EdgeInsets.fromLTRB(
                    hPadding,
                    AppSpacing.md,
                    hPadding,
                    AppDimensions.bottomNavClearance,
                  ),
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: isDesktop
                      ? AppDimensions.wideContentMaxWidth - 160
                      : AppDimensions.statsMaxWidth,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ToeicStudyHubCard(isDesktop: isDesktop),
                    sectionGap,
                    ExamAnalyticsCard(isDesktop: isDesktop),
                    sectionGap,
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
                    sectionGap,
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
                          isDesktop: isDesktop,
                        );
                      },
                    ),
                    sectionGap,
                    Consumer(
                      builder: (context, ref, _) {
                        final stats = ref.watch(statsNotifierProvider);
                        if (!isDesktop) {
                          return StatsMaturityCard(
                            stats: stats,
                            isDesktop: false,
                          );
                        }
                        return IntrinsicHeight(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Expanded(
                                flex: 7,
                                child: StatsMaturityCard(
                                  stats: stats,
                                  isDesktop: true,
                                ),
                              ),
                              AppGaps.h20,
                              Expanded(
                                flex: 5,
                                child: StatsForecastCard(
                                  forecastNext7Days: stats.forecastNext7Days,
                                ),
                              ),
                            ],
                          ),
                        );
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
}
