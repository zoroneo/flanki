import 'dart:math' as math;

import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:responsive_builder/responsive_builder.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart';

import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/flanki_hairline_card.dart';
import '../../../core/widgets/flanki_status_pill.dart';
import '../../../router/app_router.dart';
import '../data/grammar_repository.dart';
import '../data/grammar_service.dart';
import '../models/grammar_models.dart';
import 'widgets/grammar_catalog_header.dart';
import 'widgets/grammar_catalog_stats.dart';
import 'widgets/grammar_level_filters.dart';
import 'widgets/grammar_unit_card.dart';

class GrammarCatalogScreen extends HookConsumerWidget {
  const GrammarCatalogScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final grammarAsync = ref.watch(grammarUnitsProvider);
    final repo = ref.watch(grammarRepositoryProvider);
    ref.watch(grammarProgressChangesProvider);
    final bookmarkedIds = ref.watch(grammarBookmarksProvider);

    final selectedLevel = useState<GrammarLevel?>(null);
    final searchQuery = useState<String>('');

    final allUnits = grammarAsync.value ?? const <GrammarUnit>[];
    final levelCounts = useMemoized(() {
      final counts = <GrammarLevel, int>{
        for (final level in GrammarLevel.values) level: 0,
      };
      for (final unit in allUnits) {
        counts[unit.level] = (counts[unit.level] ?? 0) + 1;
      }
      return counts;
    }, [allUnits]);

    final filteredUnits = useMemoized(() {
      if (allUnits.isEmpty) return const <GrammarUnit>[];
      return allUnits.where((u) {
        if (selectedLevel.value != null && u.level != selectedLevel.value) {
          return false;
        }
        if (searchQuery.value.isNotEmpty) {
          final query = searchQuery.value.toLowerCase();
          final matchesTitle = u.title.toLowerCase().contains(query);
          final matchesCatName = u.category.displayName.toLowerCase().contains(
            query,
          );
          final matchesLocalizedCat = u.category
              .getLocalizedName(l10n)
              .toLowerCase()
              .contains(query);
          final matchesCatCode = u.category.code.toLowerCase().contains(query);
          return matchesTitle ||
              matchesCatName ||
              matchesLocalizedCat ||
              matchesCatCode;
        }
        return true;
      }).toList();
    }, [allUnits, selectedLevel.value, searchQuery.value, l10n]);

    final validUnitIds = useMemoized(
      () => allUnits.map((u) => u.unitId).toSet(),
      [allUnits],
    );
    useEffect(() {
      Future<void>.microtask(() async {
        await repo.init();
        if (validUnitIds.isNotEmpty) {
          await repo.pruneStaleUnits(validUnitIds);
        }
      });
      return null;
    }, [validUnitIds]);
    final totalGhosts = repo.countGhosts(validUnitIds: validUnitIds);
    final totalDues = repo.countDue(validUnitIds: validUnitIds);
    final totalCompleted = repo.countCompleted(validUnitIds: validUnitIds);
    final catalogUnitCount = allUnits.isNotEmpty
        ? allUnits.length
        : GrammarConstants.defaultUnitCountFallback;
    final computedExercises = allUnits.fold<int>(
      0,
      (sum, unit) => sum + unit.totalExercises,
    );
    final totalExercises = computedExercises > 0
        ? computedExercises
        : GrammarConstants.defaultTotalExercisesFallback;
    final textScale = MediaQuery.textScalerOf(context).scale(1.0);

    return ResponsiveBuilder(
      builder: (context, sizingInfo) {
        final isMobile = sizingInfo.deviceScreenType == DeviceScreenType.mobile;
        final crossAxisCount = getValueForScreenType<int>(
          context: context,
          mobile: 1,
          tablet: 2,
          desktop: sizingInfo.screenSize.width >= 1280 ? 3 : 2,
        );
        final spacing = getValueForScreenType<double>(
          context: context,
          mobile: AppSpacing.smPlus,
          tablet: AppSpacing.md,
          desktop: AppSpacing.md,
        );
        final baseExtent = isMobile ? 216.0 : 228.0;
        final mainAxisExtent =
            baseExtent *
            math.max(1.0, textScale > 1.1 ? textScale * 0.92 : 1.0);
        final horizontalPadding = getValueForScreenType<double>(
          context: context,
          mobile: AppSpacing.pageMobile,
          tablet: AppSpacing.pageTablet,
          desktop: AppSpacing.pageDesktop,
        );
        final vSpacing = isMobile ? AppGaps.v16 : AppGaps.v20;
        final nextUnit =
            (searchQuery.value.isEmpty && selectedLevel.value == null)
            ? repo.getNextRecommendedUnit(allUnits)
            : null;

        return Scaffold(
          headers: [
            GrammarCatalogAppBar(
              allUnits: allUnits,
              unitCount: catalogUnitCount,
              questionCount: totalExercises,
              isMobile: isMobile,
              searchQuery: searchQuery,
            ),
          ],
          child: switch (grammarAsync) {
            AsyncLoading() => const Center(child: CircularProgressIndicator()),
            AsyncError(:final error) => Center(
              child: Text(l10n.grammarErrorLoadCatalog(error.toString())),
            ),
            AsyncData() => () {
              return Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: AppDimensions.wideCatalogMaxWidth,
                  ),
                  child: CustomScrollView(
                    slivers: [
                      SliverToBoxAdapter(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            vSpacing,
                            Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: horizontalPadding,
                              ),
                              child: GrammarCatalogStats(
                                isCompact: isMobile,
                                totalCompleted: totalCompleted,
                                totalExercises: totalExercises,
                                totalDues: totalDues,
                                totalGhosts: totalGhosts,
                              ),
                            ),
                            vSpacing,
                            if (isMobile) ...[
                              Padding(
                                padding: EdgeInsets.symmetric(
                                  horizontal: horizontalPadding,
                                ),
                                child: GrammarCatalogSearchField(
                                  searchQuery: searchQuery,
                                ),
                              ),
                              AppGaps.v12,
                            ],
                            if (isMobile)
                              GrammarLevelFilters(
                                selectedLevel: selectedLevel,
                                isMobile: true,
                                horizontalPadding: horizontalPadding,
                                totalCount: catalogUnitCount,
                                levelCounts: levelCounts,
                              )
                            else
                              Padding(
                                padding: EdgeInsets.symmetric(
                                  horizontal: horizontalPadding,
                                ),
                                child: GrammarLevelFilters(
                                  selectedLevel: selectedLevel,
                                  isMobile: false,
                                  horizontalPadding: horizontalPadding,
                                  totalCount: catalogUnitCount,
                                  levelCounts: levelCounts,
                                ),
                              ),
                            vSpacing,
                            if (nextUnit != null) ...[
                              Padding(
                                padding: EdgeInsets.symmetric(
                                  horizontal: horizontalPadding,
                                ),
                                child: _buildNextRecommendedBanner(
                                  context,
                                  theme,
                                  l10n,
                                  nextUnit,
                                  repo,
                                ),
                              ),
                              AppGaps.v12,
                            ],
                          ],
                        ),
                      ),
                      if (filteredUnits.isEmpty)
                        _buildEmptyState(theme, l10n)
                      else
                        _buildUnitsGrid(
                          filteredUnits: filteredUnits,
                          repo: repo,
                          bookmarkedIds: bookmarkedIds,
                          horizontalPadding: horizontalPadding,
                          crossAxisCount: crossAxisCount,
                          spacing: spacing,
                          mainAxisExtent: mainAxisExtent,
                          isMobile: isMobile,
                        ),
                    ],
                  ),
                ),
              );
            }(),
          },
        );
      },
    );
  }

  Widget _buildNextRecommendedBanner(
    BuildContext context,
    ThemeData theme,
    AppLocalizations l10n,
    GrammarUnit unit,
    GrammarRepository repo,
  ) {
    final completedSteps = repo.countCompletedMicroLessons(unit);
    final totalSteps = unit.microLessons.length;
    final cleanTitle = unit.title
        .replaceFirst(RegExp(r'^Unit\s+\d+\s*[:.-]\s*', caseSensitive: false), '')
        .trim();
    return FlankiHairlineCard(
      padding: AppEdgeInsets.all16,
      onTap: () => context.push(AppRoutes.grammarTheory(unit.unitId)),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FlankiStatusPill(
                  label: l10n.grammarNextRecommendedLabel,
                  tone: FlankiPillTone.brandSoft,
                  padding: AppEdgeInsets.h8v4,
                  fontSize: AppTypography.sub,
                ),
                AppGaps.v6,
                Text(
                  cleanTitle.isNotEmpty ? cleanTitle : unit.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.textStyles.smallSemiBold,
                ),
                if (totalSteps > 0) ...[
                  AppGaps.v2,
                  Text(
                    l10n.grammarMicroLessonStepLabel(
                      (completedSteps + 1).clamp(1, totalSteps),
                      totalSteps,
                    ),
                    style: context.textStyles.xSmallMuted,
                  ),
                ],
              ],
            ),
          ),
          AppGaps.h12,
          PrimaryButton(
            size: ButtonSize.small,
            onPressed: () => context.push(AppRoutes.grammarTheory(unit.unitId)),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(l10n.grammarContinueLearningCta),
                AppGaps.h4,
                const Icon(LucideIcons.arrowRight, size: AppIconSize.sm),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(ThemeData theme, AppLocalizations l10n) {
    return SliverFillRemaining(
      hasScrollBody: false,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              LucideIcons.searchX,
              size: 36,
              color: theme.colorScheme.mutedForeground,
            ),
            AppGaps.v12,
            Text(
              l10n.grammarUnitNotFound,
              style: TextStyle(color: theme.colorScheme.mutedForeground),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUnitsGrid({
    required List<GrammarUnit> filteredUnits,
    required GrammarRepository repo,
    required Set<String> bookmarkedIds,
    required double horizontalPadding,
    required int crossAxisCount,
    required double spacing,
    required double mainAxisExtent,
    required bool isMobile,
  }) {
    if (isMobile) {
      return SliverPadding(
        padding: EdgeInsets.fromLTRB(
          horizontalPadding,
          AppSpacing.none,
          horizontalPadding,
          AppDimensions.bottomNavClearance,
        ),
        sliver: SliverList.separated(
          itemCount: filteredUnits.length,
          separatorBuilder: (_, _) => AppGaps.v12,
          itemBuilder: (context, index) {
            final unit = filteredUnits[index];
            final summary = repo.getUnitSummary(
              unit.unitId,
              totalExercises: unit.totalExercises > 0
                  ? unit.totalExercises
                  : GrammarConstants.defaultExercisesPerUnitFallback,
            );
            return GrammarUnitCard(
              unit: unit,
              summary: summary,
              isMobile: true,
              isBookmarked: bookmarkedIds.contains(unit.unitId),
            );
          },
        ),
      );
    }

    return SliverPadding(
      padding: EdgeInsets.fromLTRB(
        horizontalPadding,
        AppSpacing.none,
        horizontalPadding,
        AppSpacing.xxl,
      ),
      sliver: SliverGrid(
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: crossAxisCount,
          mainAxisSpacing: spacing,
          crossAxisSpacing: spacing,
          mainAxisExtent: mainAxisExtent,
        ),
        delegate: SliverChildBuilderDelegate((context, index) {
          final unit = filteredUnits[index];
          final summary = repo.getUnitSummary(
            unit.unitId,
            totalExercises: unit.totalExercises > 0
                ? unit.totalExercises
                : GrammarConstants.defaultExercisesPerUnitFallback,
          );
          return GrammarUnitCard(
            unit: unit,
            summary: summary,
            isMobile: false,
            isBookmarked: bookmarkedIds.contains(unit.unitId),
          );
        }, childCount: filteredUnits.length),
      ),
    );
  }
}
