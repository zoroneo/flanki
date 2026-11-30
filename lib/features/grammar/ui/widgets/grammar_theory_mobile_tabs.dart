import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../models/grammar_models.dart';
import 'grammar_theory_tab_views.dart';

/// Interactive tab definitions for grammar theory screen on mobile.
enum GrammarTheoryTabType { concept, formulas, traps, guides }

class GrammarTheoryMobileTabs extends HookWidget {
  final GrammarUnit unit;

  const GrammarTheoryMobileTabs({super.key, required this.unit});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;

    // Dynamically assemble available tabs based on unit data
    final availableTabs = useMemoized(() {
      final tabs = <GrammarTheoryTabType>[GrammarTheoryTabType.concept];
      if (unit.formulas.isNotEmpty) tabs.add(GrammarTheoryTabType.formulas);
      if (unit.commonTraps.isNotEmpty) tabs.add(GrammarTheoryTabType.traps);
      if (unit.extraGuides.isNotEmpty) tabs.add(GrammarTheoryTabType.guides);
      return tabs;
    }, [unit]);

    final activeIndex = useState<int>(0);
    final pageController = usePageController(initialPage: 0);

    void onTabSelected(int index) {
      activeIndex.value = index;
      pageController.animateToPage(
        index,
        duration: AppDurations.modal,
        curve: Curves.easeInOut,
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildHeaderBanner(theme, l10n),
        AppGaps.v10,
        _buildTabBar(
          context,
          theme,
          l10n,
          availableTabs,
          activeIndex.value,
          onTabSelected,
        ),
        AppGaps.v8,
        Expanded(
          child: PageView.builder(
            controller: pageController,
            itemCount: availableTabs.length,
            onPageChanged: (index) => activeIndex.value = index,
            itemBuilder: (context, index) {
              final tabType = availableTabs[index];
              return switch (tabType) {
                GrammarTheoryTabType.concept => GrammarConceptTabView(
                  unit: unit,
                ),
                GrammarTheoryTabType.formulas => GrammarFormulasTabView(
                  unit: unit,
                ),
                GrammarTheoryTabType.traps => GrammarTrapsTabView(unit: unit),
                GrammarTheoryTabType.guides => GrammarGuidesTabView(unit: unit),
              };
            },
          ),
        ),
      ],
    );
  }

  Widget _buildHeaderBanner(ThemeData theme, AppLocalizations l10n) {
    final levelLabel = unit.level.getLocalizedName(l10n);
    final countLabel = l10n.grammarQuestionsCountPill(unit.totalExercises);
    final strippedTitle = unit.title
        .replaceFirst(
          RegExp(r'^Unit\s+\d+\s*[:.-]\s*', caseSensitive: false),
          '',
        )
        .trim();
    final displayTitle = strippedTitle.isNotEmpty ? strippedTitle : unit.title;

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.sm,
        AppSpacing.md,
        AppSpacing.xxs,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            unit.totalExercises > 0 ? '$levelLabel · $countLabel' : levelLabel,
            style: TextStyle(
              fontSize: AppTypography.nav,
              fontWeight: FontWeight.w500,
              color: theme.colorScheme.mutedForeground,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          AppGaps.v4,
          Text(
            displayTitle,
            style: TextStyle(
              fontSize: AppTypography.xLarge,
              fontWeight: FontWeight.w700,
              height: 1.25,
              letterSpacing: -0.4,
              color: theme.colorScheme.foreground,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabBar(
    BuildContext context,
    ThemeData theme,
    AppLocalizations l10n,
    List<GrammarTheoryTabType> availableTabs,
    int activeIndex,
    ValueChanged<int> onSelect,
  ) {
    final colors = context.colors;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      padding: AppEdgeInsets.all4,
      decoration: BoxDecoration(
        color: colors.surfaceSubtle,
        borderRadius: AppRadius.borderLg,
      ),
      child: Row(
        children: availableTabs.asMap().entries.map((entry) {
          final index = entry.key;
          final tabType = entry.value;
          final isSelected = activeIndex == index;
          final label = switch (tabType) {
            GrammarTheoryTabType.concept => l10n.grammarTabConcept,
            GrammarTheoryTabType.formulas => l10n.grammarTabFormulas,
            GrammarTheoryTabType.traps => l10n.grammarTabTraps,
            GrammarTheoryTabType.guides => l10n.grammarTabGuides,
          };

          return Expanded(
            child: GestureDetector(
              onTap: () => onSelect(index),
              behavior: HitTestBehavior.opaque,
              child: AnimatedContainer(
                duration: AppDurations.short,
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.s10),
                decoration: BoxDecoration(
                  color: isSelected
                      ? theme.colorScheme.card
                      : AppColors.transparent,
                  borderRadius: AppRadius.borderMd,
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: theme.colorScheme.foreground.withValues(
                              alpha: 0.05,
                            ),
                            blurRadius: 2,
                            offset: const Offset(0, 1),
                          ),
                        ]
                      : null,
                ),
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: AppTypography.navPlus,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                    color: isSelected
                        ? theme.colorScheme.foreground
                        : theme.colorScheme.mutedForeground,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
