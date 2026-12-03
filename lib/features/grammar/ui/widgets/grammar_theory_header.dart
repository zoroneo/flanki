import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/flanki_desktop_header.dart';
import '../../../../core/widgets/flanki_progress_bar.dart';
import '../../../../router/app_router.dart';
import '../../data/grammar_repository.dart';
import '../../models/grammar_models.dart';
import 'grammar_cheatsheet_modal.dart';
import 'grammar_concept_card_view.dart';
import 'grammar_theory_sections.dart';
import 'grammar_theory_toc.dart';

/// Top bar (desktop workspace or mobile AppBar) for [GrammarTheoryScreen].
class GrammarTheoryAppBar extends StatelessWidget {
  final WidgetRef ref;
  final String unitId;
  final bool isMobile;
  final GrammarUnit? unit;
  final List<GrammarUnit> cheatsheetUnits;
  final bool isBookmarked;

  const GrammarTheoryAppBar({
    super.key,
    required this.ref,
    required this.unitId,
    required this.isMobile,
    required this.unit,
    required this.cheatsheetUnits,
    required this.isBookmarked,
  });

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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.colors;
    final l10n = context.l10n;
    final exerciseCount = unit?.totalExercises ?? 0;
    final showDesktopPractice =
        !isMobile && (unit == null || !unit!.isReferenceOnly);

    if (!isMobile) {
      return FlankiDesktopHeader(
        maxWidth: 1120.0,
        child: Row(
          children: [
            SizedBox(
              height: AppDimensions.buttonHeightStandard,
              child: GhostButton(
                size: ButtonSize.small,
                alignment: Alignment.center,
                leading: const Icon(
                  LucideIcons.arrowLeft,
                  size: AppIconSize.md,
                ),
                onPressed: () {
                  if (context.canPop()) context.pop();
                },
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(l10n.backToCatalog, maxLines: 1, softWrap: false),
                    AppGaps.h6,
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: colors.surfaceSubtle,
                        borderRadius: AppRadius.borderSm,
                      ),
                      child: Text(
                        'Esc',
                        style: theme.typography.xSmall.copyWith(
                          fontFamily: AppTypography.fontFamilyMono,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: theme.colorScheme.foreground,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            AppGaps.h12,
            Expanded(
              child: Text(
                unit?.title ?? l10n.grammarTheoryScreenTitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.textStyles.smallSemiBold,
              ),
            ),
            AppGaps.h12,
            if (cheatsheetUnits.isNotEmpty) ...[
              SizedBox(
                height: AppDimensions.buttonHeightStandard,
                child: OutlineButton(
                  size: ButtonSize.small,
                  alignment: Alignment.center,
                  leading: const Icon(
                    LucideIcons.bookMarked,
                    size: AppIconSize.sm,
                  ),
                  onPressed: () => GrammarCheatsheetModal.show(
                    context,
                    units: cheatsheetUnits,
                    initialUnitId: unit?.unitId,
                  ),
                  child: Text(
                    l10n.grammarCheatsheetButton,
                    maxLines: 1,
                    softWrap: false,
                  ),
                ),
              ),
              AppGaps.h8,
            ],
            SizedBox(
              width: AppDimensions.buttonHeightStandard,
              height: AppDimensions.buttonHeightStandard,
              child: IconButton.outline(
                size: ButtonSize.small,
                icon: Icon(
                  isBookmarked
                      ? LucideIcons.bookmarkCheck
                      : LucideIcons.bookmark,
                  size: AppIconSize.md,
                  color: isBookmarked
                      ? theme.colorScheme.primary
                      : theme.colorScheme.mutedForeground,
                ),
                onPressed: () =>
                    ref.read(grammarBookmarksProvider.notifier).toggle(unitId),
              ),
            ),
            if (showDesktopPractice) ...[
              AppGaps.h8,
              SizedBox(
                height: AppDimensions.buttonHeightStandard,
                child: PrimaryButton(
                  size: ButtonSize.small,
                  alignment: Alignment.center,
                  onPressed: () =>
                      context.push(AppRoutes.grammarPractice(unitId)),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        exerciseCount <= 0
                            ? l10n.grammarPracticeButton
                            : l10n.grammarPracticeCountButton(exerciseCount),
                        maxLines: 1,
                        softWrap: false,
                        style: context.textStyles.nav.copyWith(
                          color: theme.colorScheme.primaryForeground,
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
          ],
        ),
      );
    }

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
          PrimaryButton(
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
      ],
    );
  }
}

/// Mobile sticky bottom CTA bar for [GrammarTheoryScreen].
class GrammarTheoryMobileFooter extends StatelessWidget {
  final String unitId;
  final GrammarRepository repo;
  final GrammarUnit unit;

  const GrammarTheoryMobileFooter({
    super.key,
    required this.unitId,
    required this.repo,
    required this.unit,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.colors;
    final l10n = context.l10n;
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
}

/// Desktop sticky-TOC + theory reader layout for [GrammarTheoryScreen].
class GrammarTheoryDesktopLayout extends StatelessWidget {
  final GrammarRepository repo;
  final GrammarUnit unit;
  final int activeSection;
  final ScrollController scrollController;
  final GlobalKey conceptKey;
  final GlobalKey formulasKey;
  final GlobalKey trapsKey;
  final GlobalKey guidesKey;
  final void Function(GlobalKey, int) onScrollTo;

  const GrammarTheoryDesktopLayout({
    super.key,
    required this.repo,
    required this.unit,
    required this.activeSection,
    required this.scrollController,
    required this.conceptKey,
    required this.formulasKey,
    required this.trapsKey,
    required this.guidesKey,
    required this.onScrollTo,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final progressSummary = repo.getUnitSummary(
      unit.unitId,
      totalExercises: unit.totalExercises,
    );

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1120.0),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.xl,
            AppSpacing.xl,
            AppSpacing.xl,
            AppSpacing.xxl,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 264,
                child: GrammarTheoryTocCard(
                  unit: unit,
                  activeSectionIndex: activeSection,
                  progressSummary: progressSummary,
                  onScrollToConcept: () => onScrollTo(conceptKey, 0),
                  onScrollToFormulas: () => onScrollTo(formulasKey, 1),
                  onScrollToTraps: () => onScrollTo(trapsKey, 2),
                  onScrollToGuides: () => onScrollTo(guidesKey, 3),
                ),
              ),
              AppGaps.h32,
              Expanded(
                child: SingleChildScrollView(
                  controller: scrollController,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        '${unit.level.getLocalizedName(l10n)} · ${unit.category.getLocalizedName(l10n)}',
                        style: context.textStyles.xSmallMedium.copyWith(
                          color: theme.colorScheme.mutedForeground,
                        ),
                      ),
                      AppGaps.v6,
                      Text(
                        unit.title,
                        style: theme.typography.h2.copyWith(
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.5,
                          height: 1.2,
                        ),
                      ),
                      AppGaps.v24,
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
