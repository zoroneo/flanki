import 'package:shadcn_flutter/shadcn_flutter.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../models/grammar_models.dart';

class ContrastAspect {
  final String title;
  final String subtitle;
  final String nature;
  final String example;
  final String meaning;
  final Color color;
  final IconData icon;

  const ContrastAspect({
    required this.title,
    required this.subtitle,
    required this.nature,
    required this.example,
    required this.meaning,
    required this.color,
    required this.icon,
  });
}

/// Adaptive side-by-side comparison matrix contrasting two grammatical concepts.
class GrammarContrastMatrix extends StatelessWidget {
  final String unitId;
  final GrammarContrastData? contrastData;
  final bool isMobile;

  const GrammarContrastMatrix({
    super.key,
    this.unitId = 'unit-01-present-simple-vs-continuous',
    this.contrastData,
    this.isMobile = true,
  });

  static bool hasContrastData(String unitId, [GrammarContrastData? data]) {
    return data != null || unitId == 'test_structured_concept';
  }

  (ContrastAspect, ContrastAspect)? _resolveAspects(
    AppColorsExtension colors,
    AppLocalizations l10n,
  ) {
    if (contrastData != null) {
      return (
        ContrastAspect(
          title: contrastData!.left.title,
          subtitle: contrastData!.left.subtitle,
          nature: contrastData!.left.nature,
          example: contrastData!.left.example,
          meaning: contrastData!.left.meaning,
          color: colors.success,
          icon: LucideIcons.circleCheck,
        ),
        ContrastAspect(
          title: contrastData!.right.title,
          subtitle: contrastData!.right.subtitle,
          nature: contrastData!.right.nature,
          example: contrastData!.right.example,
          meaning: contrastData!.right.meaning,
          color: colors.info,
          icon: LucideIcons.arrowLeftRight,
        ),
      );
    }

    if (unitId == 'test_structured_concept') {
      return (
        ContrastAspect(
          title: l10n.grammarPresentSimple,
          subtitle: 'Fact / Permanent',
          nature: l10n.grammarPresentSimpleNature,
          example: "'I live in Hanoi'",
          meaning: l10n.grammarPresentSimpleMeaning,
          color: colors.success,
          icon: LucideIcons.shieldCheck,
        ),
        ContrastAspect(
          title: l10n.grammarPresentContinuous,
          subtitle: 'Temporary / Trend',
          nature: l10n.grammarPresentContinuousNature,
          example: "'I am living in Hanoi'",
          meaning: l10n.grammarPresentContinuousMeaning,
          color: colors.info,
          icon: LucideIcons.activity,
        ),
      );
    }

    return null;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.colors;
    final l10n = context.l10n;
    final isDark = theme.brightness == Brightness.dark;

    final aspects = _resolveAspects(colors, l10n);
    if (aspects == null) {
      return const SizedBox.shrink();
    }

    final (aspect1, aspect2) = aspects;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.grammarQuickContrastTitle,
          style: TextStyle(
            fontSize: isMobile ? AppTypography.base : AppTypography.large,
            fontWeight: FontWeight.w700,
            color: theme.colorScheme.foreground,
          ),
        ),
        AppGaps.v12,
        if (isMobile) ...[
          _buildWell(aspect: aspect1, theme: theme, colors: colors),
          AppGaps.v10,
          _buildWell(aspect: aspect2, theme: theme, colors: colors),
        ] else
          Container(
            decoration: BoxDecoration(
              color: theme.colorScheme.card,
              borderRadius: AppRadius.borderLg,
              border: Border.all(
                color: isDark
                    ? theme.colorScheme.border
                    : colors.borderHairline,
                width: AppDimensions.hairline,
              ),
            ),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: _buildDesktopCell(
                      aspect: aspect1,
                      theme: theme,
                      colors: colors,
                    ),
                  ),
                  Container(
                    width: AppDimensions.hairline,
                    color: colors.borderHairline,
                  ),
                  Expanded(
                    child: _buildDesktopCell(
                      aspect: aspect2,
                      theme: theme,
                      colors: colors,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildWell({
    required ContrastAspect aspect,
    required ThemeData theme,
    required AppColorsExtension colors,
  }) {
    return Container(
      padding: AppEdgeInsets.all16,
      decoration: BoxDecoration(
        color: colors.surfaceSubtle,
        borderRadius: AppRadius.borderLg,
      ),
      child: _buildAspectContent(aspect: aspect, theme: theme, colors: colors),
    );
  }

  Widget _buildDesktopCell({
    required ContrastAspect aspect,
    required ThemeData theme,
    required AppColorsExtension colors,
  }) {
    return Padding(
      padding: AppEdgeInsets.all20,
      child: _buildAspectContent(aspect: aspect, theme: theme, colors: colors),
    );
  }

  Widget _buildAspectContent({
    required ContrastAspect aspect,
    required ThemeData theme,
    required AppColorsExtension colors,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Expanded(
              child: Text(
                aspect.title,
                style: TextStyle(
                  fontSize: AppTypography.medium,
                  fontWeight: FontWeight.w600,
                  color: theme.colorScheme.foreground,
                ),
              ),
            ),
            if (aspect.subtitle.isNotEmpty) ...[
              AppGaps.h8,
              Text(
                aspect.subtitle,
                style: TextStyle(
                  fontSize: AppTypography.xSmall,
                  fontWeight: FontWeight.w500,
                  color: theme.colorScheme.mutedForeground,
                ),
              ),
            ],
          ],
        ),
        AppGaps.v8,
        Text(
          aspect.nature,
          style: TextStyle(
            fontSize: AppTypography.small,
            height: AppTypography.lineHeightBody,
            color: theme.colorScheme.foreground,
          ),
        ),
        AppGaps.v10,
        Container(
          padding: const EdgeInsets.only(left: AppSpacing.smPlus),
          decoration: BoxDecoration(
            border: Border(
              left: BorderSide(color: colors.borderHairline, width: 2.0),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                aspect.example,
                style: TextStyle(
                  fontSize: AppTypography.navPlus,
                  fontWeight: FontWeight.w600,
                  color: theme.colorScheme.foreground,
                ),
              ),
              if (aspect.meaning.isNotEmpty) ...[
                AppGaps.v2,
                Text(
                  aspect.meaning,
                  style: TextStyle(
                    fontSize: AppTypography.nav,
                    height: AppTypography.lineHeightNormal,
                    color: theme.colorScheme.mutedForeground,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
