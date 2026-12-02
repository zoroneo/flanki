import 'package:material_ui/material_ui.dart' as m;
import 'package:shadcn_flutter/shadcn_flutter.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/flanki_progress_bar.dart';
import '../../models/grammar_models.dart';

class GrammarTheoryHeaderBanner extends StatelessWidget {
  final GrammarUnit unit;
  final bool isMobile;

  const GrammarTheoryHeaderBanner({
    super.key,
    required this.unit,
    this.isMobile = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final levelLabel = unit.level.getLocalizedName(l10n);
    final levelColor = unit.level.color;

    return Card(
      padding: isMobile ? AppEdgeInsets.h12v8 : AppEdgeInsets.all20,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: AppEdgeInsets.h8v4,
                decoration: BoxDecoration(
                  color: levelColor.withValues(alpha: 0.12),
                  borderRadius: AppRadius.borderSm,
                  border: Border.all(color: levelColor.withValues(alpha: 0.3)),
                ),
                child: Text(
                  levelLabel,
                  style: TextStyle(
                    fontSize: isMobile ? 10 : 11,
                    fontWeight: FontWeight.bold,
                    color: levelColor,
                  ),
                ),
              ),
              AppGaps.h8,
              Container(
                padding: AppEdgeInsets.h8v4,
                decoration: BoxDecoration(
                  color: theme.colorScheme.muted,
                  borderRadius: AppRadius.borderSm,
                ),
                child: Text(
                  unit.category.code.toUpperCase(),
                  style: TextStyle(
                    fontSize: isMobile ? 10 : 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          isMobile ? AppGaps.v6 : AppGaps.v12,
          Text(
            unit.title,
            style: isMobile
                ? TextStyle(
                    fontSize: AppTypography.small,
                    fontWeight: FontWeight.w600,
                    height: 1.3,
                    color: theme.colorScheme.foreground,
                  )
                : theme.typography.h4.copyWith(
                    fontWeight: FontWeight.bold,
                    height: 1.3,
                  ),
          ),
        ],
      ),
    );
  }
}

class GrammarTheoryTocCard extends StatelessWidget {
  final GrammarUnit unit;
  final int activeSectionIndex;
  final UnitProgressSummary? progressSummary;
  final VoidCallback onScrollToConcept;
  final VoidCallback? onScrollToFormulas;
  final VoidCallback? onScrollToTraps;
  final VoidCallback? onScrollToGuides;

  const GrammarTheoryTocCard({
    super.key,
    required this.unit,
    this.activeSectionIndex = 0,
    this.progressSummary,
    required this.onScrollToConcept,
    this.onScrollToFormulas,
    this.onScrollToTraps,
    this.onScrollToGuides,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.colors;
    final l10n = context.l10n;
    final summary = progressSummary;
    final total = unit.totalExercises;
    final ratio = (summary != null && total > 0)
        ? (summary.completedCount / total).clamp(0.0, 1.0)
        : 0.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.smPlus),
          child: Text(
            l10n.grammarTableOfContents,
            style: context.textStyles.xSmallSemiBold.copyWith(
              color: theme.colorScheme.mutedForeground,
            ),
          ),
        ),
        AppGaps.v8,
        GrammarTocItem(
          icon: LucideIcons.lightbulb,
          iconColor: theme.colorScheme.foreground,
          title: l10n.grammarCoreConceptTitle,
          isActive: activeSectionIndex == 0,
          onTap: onScrollToConcept,
        ),
        if (unit.formulas.isNotEmpty && onScrollToFormulas != null) ...[
          AppGaps.v4,
          GrammarTocItem(
            icon: LucideIcons.sigma,
            iconColor: theme.colorScheme.foreground,
            title: l10n.grammarFormulasTitle,
            isActive: activeSectionIndex == 1,
            onTap: onScrollToFormulas!,
          ),
        ],
        if (unit.commonTraps.isNotEmpty && onScrollToTraps != null) ...[
          AppGaps.v4,
          GrammarTocItem(
            icon: LucideIcons.triangleAlert,
            iconColor: theme.colorScheme.foreground,
            title: l10n.grammarCommonTrapsTitle,
            isActive: activeSectionIndex == 2,
            onTap: onScrollToTraps!,
          ),
        ],
        if (unit.extraGuides.isNotEmpty && onScrollToGuides != null) ...[
          AppGaps.v4,
          GrammarTocItem(
            icon: LucideIcons.bookOpen,
            iconColor: theme.colorScheme.foreground,
            title: l10n.grammarExtraGuidesTitle,
            isActive: activeSectionIndex == 3,
            onTap: onScrollToGuides!,
          ),
        ],
        if (!unit.isReferenceOnly && summary != null) ...[
          AppGaps.v16,
          Container(
            padding: AppEdgeInsets.all16,
            decoration: BoxDecoration(
              color: colors.surfaceSubtle,
              borderRadius: AppRadius.borderLg,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${summary.masteryPercentage.round()}%',
                      style: context.textStyles.xSmallSemiBold.copyWith(
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                    Text(
                      '${summary.completedCount}/$total',
                      style: context.textStyles.xSmallSemiBold.copyWith(
                        fontFamily: AppTypography.fontFamilyMono,
                        color: summary.completedCount > 0
                            ? colors.ratingEasyInk
                            : theme.colorScheme.mutedForeground,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
                AppGaps.v8,
                FlankiProgressBar(value: ratio, trackColor: colors.brandSoft),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class GrammarTocItem extends StatelessWidget {
  final IconData icon;
  final m.Color iconColor;
  final String title;
  final bool isActive;
  final VoidCallback onTap;

  const GrammarTocItem({
    super.key,
    required this.icon,
    required this.iconColor,
    required this.title,
    this.isActive = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.colors;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(
            minHeight: AppDimensions.buttonHeightStandard,
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.smPlus,
            vertical: AppSpacing.sm,
          ),
          decoration: BoxDecoration(
            color: isActive ? colors.brandSoft : null,
            borderRadius: AppRadius.borderMd,
          ),
          child: Row(
            children: [
              Icon(
                icon,
                size: AppIconSize.sm,
                color: isActive
                    ? theme.colorScheme.foreground
                    : theme.colorScheme.mutedForeground,
              ),
              AppGaps.h8,
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.textStyles.nav.copyWith(
                    fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
                    color: isActive
                        ? theme.colorScheme.foreground
                        : theme.colorScheme.mutedForeground,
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
