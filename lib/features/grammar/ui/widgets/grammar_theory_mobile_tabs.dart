import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/flanki_segmented_control.dart';
import '../../models/grammar_models.dart';
import 'grammar_contrast_matrix.dart';
import 'grammar_theory_panes.dart';

/// Interactive tab definitions for grammar theory screen on mobile.
enum GrammarTheoryTabType { lessons, compareTraps, reference }

class GrammarTheoryMobileTabs extends HookWidget {
  final GrammarUnit unit;

  const GrammarTheoryMobileTabs({super.key, required this.unit});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;

    // Dynamically assemble available tabs based on unit data
    final availableTabs = useMemoized(() {
      final hasContrast = GrammarContrastMatrix.hasContrastData(
        unit.unitId,
        unit.contrastMatrix,
      );
      final tabs = <GrammarTheoryTabType>[GrammarTheoryTabType.lessons];
      if (hasContrast || unit.commonTraps.isNotEmpty) {
        tabs.add(GrammarTheoryTabType.compareTraps);
      }
      if (unit.coreConcept.trim().isNotEmpty ||
          unit.formulas.isNotEmpty ||
          unit.extraGuides.isNotEmpty) {
        tabs.add(GrammarTheoryTabType.reference);
      }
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
              return SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                  0,
                  AppSpacing.sm,
                  0,
                  AppSpacing.lg,
                ),
                child: switch (tabType) {
                  GrammarTheoryTabType.lessons => GrammarLessonsPane(
                    unit: unit,
                    isMobile: true,
                  ),
                  GrammarTheoryTabType.compareTraps => GrammarCompareTrapsPane(
                    unit: unit,
                    isMobile: true,
                  ),
                  GrammarTheoryTabType.reference => GrammarReferencePane(
                    unit: unit,
                    isMobile: true,
                  ),
                },
              );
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
    final options = [
      for (var i = 0; i < availableTabs.length; i++)
        (
          value: i,
          label: switch (availableTabs[i]) {
            GrammarTheoryTabType.lessons => l10n.grammarTabLessons,
            GrammarTheoryTabType.compareTraps => l10n.grammarTabCompareTraps,
            GrammarTheoryTabType.reference => l10n.grammarTabReference,
          },
        ),
    ];

    return Padding(
      padding: AppEdgeInsets.h16,
      child: FlankiSegmentedControl<int>(
        currentValue: activeIndex,
        useBrandFillForSelected: false,
        options: options,
        onChanged: onSelect,
      ),
    );
  }
}
