import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:responsive_builder/responsive_builder.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart';

import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/flanki_progress_bar.dart';
import '../../../router/app_router.dart';
import '../data/grammar_repository.dart';
import '../data/grammar_service.dart';
import '../models/grammar_models.dart';
import 'widgets/grammar_cheatsheet_modal.dart';
import 'widgets/grammar_concept_card_view.dart';
import 'widgets/grammar_theory_mobile_tabs.dart';
import 'widgets/grammar_theory_sections.dart';
import 'widgets/grammar_theory_toc.dart';

class GrammarTheoryScreen extends HookConsumerWidget {
  final String unitId;

  const GrammarTheoryScreen({super.key, required this.unitId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final unitAsync = ref.watch(grammarUnitProvider(unitId));
    final allUnits = ref.watch(grammarUnitsProvider).value;
    final repo = ref.watch(grammarRepositoryProvider);
    ref.watch(grammarProgressChangesProvider);
    final bookmarkedIds = ref.watch(grammarBookmarksProvider);
    final isBookmarked = bookmarkedIds.contains(unitId);

    final conceptKey = useMemoized(() => GlobalKey());
    final formulasKey = useMemoized(() => GlobalKey());
    final trapsKey = useMemoized(() => GlobalKey());
    final guidesKey = useMemoized(() => GlobalKey());

    void scrollTo(GlobalKey key) {
      if (key.currentContext != null) {
        Scrollable.ensureVisible(
          key.currentContext!,
          duration: AppDurations.medium,
          curve: Curves.easeInOut,
        );
      }
    }

    return ResponsiveBuilder(
      builder: (context, sizingInfo) {
        final isMobile = sizingInfo.deviceScreenType == DeviceScreenType.mobile;
        final loadedUnit = unitAsync.value;
        final cheatsheetUnits = (allUnits != null && allUnits.isNotEmpty)
            ? allUnits
            : (loadedUnit != null ? [loadedUnit] : const <GrammarUnit>[]);

        return Scaffold(
          headers: [
            _buildAppBar(
              context,
              ref,
              l10n,
              isMobile,
              loadedUnit,
              cheatsheetUnits: cheatsheetUnits,
              isBookmarked: isBookmarked,
            ),
          ],
          child: switch (unitAsync) {
            AsyncLoading() => const Center(child: CircularProgressIndicator()),
            AsyncError(:final error) => Center(
              child: Text(l10n.grammarErrorLoadUnit(error.toString())),
            ),
            AsyncData(:final value) => () {
              final unit = value;

              if (unit == null) {
                return Center(child: Text(l10n.grammarUnitNotFound));
              }

              if (isMobile) {
                return Column(
                  children: [
                    Expanded(child: GrammarTheoryMobileTabs(unit: unit)),
                    if (!unit.isReferenceOnly)
                      _buildMobileStickyFooter(context, l10n, repo, unit),
                  ],
                );
              }
              return _buildDesktopTheoryLayout(
                context,
                l10n,
                unit,
                conceptKey: conceptKey,
                formulasKey: formulasKey,
                trapsKey: trapsKey,
                guidesKey: guidesKey,
                onScrollTo: scrollTo,
              );
            }(),
          },
        );
      },
    );
  }

  String _compactAppBarTitle(String? rawTitle, AppLocalizations l10n) {
    if (rawTitle == null || rawTitle.trim().isEmpty) {
      return l10n.grammarTheoryScreenTitle;
    }
    var compact = rawTitle
        .replaceFirst(RegExp(r'\s*\([^()]+\)\s*$'), '')
        .trim();
    compact = compact.replaceFirst(RegExp(r'\s*:\s*'), ' · ');
    return compact.isNotEmpty ? compact : rawTitle;
  }

  AppBar _buildAppBar(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n,
    bool isMobile,
    GrammarUnit? unit, {
    required List<GrammarUnit> cheatsheetUnits,
    required bool isBookmarked,
  }) {
    final theme = Theme.of(context);
    final exerciseCount = unit?.totalExercises ?? 0;
    final showDesktopPractice =
        !isMobile && (unit == null || !unit.isReferenceOnly);
    return AppBar(
      leading: [
        IconButton.ghost(
          icon: const Icon(LucideIcons.arrowLeft, size: AppIconSize.md),
          onPressed: () => context.pop(),
        ),
      ],
      title: Text(
        isMobile
            ? _compactAppBarTitle(unit?.title, l10n)
            : (unit?.title ?? l10n.grammarTheoryScreenTitle),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: isMobile ? 15 : 17,
          fontWeight: FontWeight.w600,
          color: theme.colorScheme.foreground,
        ),
      ),
      trailing: [
        if (cheatsheetUnits.isNotEmpty)
          IconButton.ghost(
            density: ButtonDensity.icon,
            icon: const Icon(LucideIcons.bookMarked, size: AppIconSize.md),
            onPressed: () => GrammarCheatsheetModal.show(
              context,
              units: cheatsheetUnits,
              initialUnitId: unit?.unitId,
            ),
          ),
        IconButton.ghost(
          density: ButtonDensity.icon,
          icon: Icon(
            isBookmarked ? LucideIcons.bookmarkCheck : LucideIcons.bookmark,
            size: AppIconSize.md,
            color: isBookmarked
                ? theme.colorScheme.primary
                : theme.colorScheme.mutedForeground,
          ),
          onPressed: () =>
              ref.read(grammarBookmarksProvider.notifier).toggle(unitId),
        ),
        if (showDesktopPractice)
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.none),
            child: PrimaryButton(
              size: ButtonSize.small,
              onPressed: () => context.push(AppRoutes.grammarPractice(unitId)),
              leading: Icon(
                LucideIcons.play,
                size: AppIconSize.xs,
                color: theme.colorScheme.primaryForeground,
              ),
              child: Text(
                exerciseCount <= 0
                    ? l10n.grammarPracticeButton
                    : l10n.grammarPracticeCountButton(exerciseCount),
                maxLines: 1,
                softWrap: false,
                style: context.textStyles.nav.copyWith(
                  color: theme.colorScheme.primaryForeground,
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildMobileStickyFooter(
    BuildContext context,
    AppLocalizations l10n,
    GrammarRepository repo,
    GrammarUnit unit,
  ) {
    final theme = Theme.of(context);
    final colors = context.colors;
    final total = unit.totalExercises;
    final summary = repo.getUnitSummary(unit.unitId, totalExercises: total);
    final ratio = total > 0
        ? (summary.completedCount / total).clamp(0.0, 1.0)
        : 0.0;

    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.background,
        border: Border(
          top: BorderSide(
            color: colors.borderHairline,
            width: AppDimensions.hairline,
          ),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.smPlus,
            AppSpacing.md,
            AppSpacing.smPlus,
          ),
          child: Row(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${summary.completedCount}/$total',
                    style: context.textStyles.xSmall.copyWith(
                      fontWeight: FontWeight.w600,
                      color: theme.colorScheme.mutedForeground,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  AppGaps.v4,
                  SizedBox(
                    width: 72,
                    child: FlankiProgressBar(
                      value: ratio,
                      trackColor: theme.colorScheme.border,
                    ),
                  ),
                ],
              ),
              AppGaps.h12,
              Expanded(
                child: PrimaryButton(
                  alignment: Alignment.center,
                  onPressed: () =>
                      context.push(AppRoutes.grammarPractice(unitId)),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Flexible(
                        child: Text(
                          total <= 0
                              ? l10n.grammarPracticeButton
                              : l10n.grammarPracticeCountButton(total),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.textStyles.nav.copyWith(
                            color: theme.colorScheme.primaryForeground,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      AppGaps.h6,
                      Icon(
                        LucideIcons.arrowRight,
                        size: AppIconSize.sm,
                        color: theme.colorScheme.primaryForeground,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDesktopTheoryLayout(
    BuildContext context,
    AppLocalizations l10n,
    GrammarUnit unit, {
    required GlobalKey conceptKey,
    required GlobalKey formulasKey,
    required GlobalKey trapsKey,
    required GlobalKey guidesKey,
    required ValueChanged<GlobalKey> onScrollTo,
  }) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: AppDimensions.wideContentMaxWidth,
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.pageDesktop,
            AppSpacing.pageDesktop,
            AppSpacing.pageDesktop,
            AppSpacing.xxl,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: AppDimensions.grammarTocSidebarWidth,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    GrammarTheoryHeaderBanner(unit: unit),
                    AppGaps.v16,
                    GrammarTheoryTocCard(
                      unit: unit,
                      onScrollToConcept: () => onScrollTo(conceptKey),
                      onScrollToFormulas: () => onScrollTo(formulasKey),
                      onScrollToTraps: () => onScrollTo(trapsKey),
                      onScrollToGuides: () => onScrollTo(guidesKey),
                    ),
                  ],
                ),
              ),
              AppGaps.h24,
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      KeyedSubtree(
                        key: conceptKey,
                        child: GrammarConceptCardView(
                          unit: unit,
                          isMobile: false,
                        ),
                      ),
                      AppGaps.v20,
                      if (unit.formulas.isNotEmpty) ...[
                        KeyedSubtree(
                          key: formulasKey,
                          child: GrammarTheoryFormulasCard(
                            formulas: unit.formulas,
                          ),
                        ),
                        AppGaps.v20,
                      ],
                      if (unit.commonTraps.isNotEmpty) ...[
                        KeyedSubtree(
                          key: trapsKey,
                          child: GrammarTheoryTrapsCard(
                            commonTraps: unit.commonTraps,
                          ),
                        ),
                        AppGaps.v20,
                      ],
                      if (unit.extraGuides.isNotEmpty) ...[
                        KeyedSubtree(
                          key: guidesKey,
                          child: GrammarTheoryGuidesCard(
                            extraGuides: unit.extraGuides,
                          ),
                        ),
                        AppGaps.v20,
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
