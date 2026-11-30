import 'package:shadcn_flutter/shadcn_flutter.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/rich_card_content.dart';
import '../../models/grammar_models.dart';
import 'grammar_concept_card_view.dart';
import 'grammar_key_beautifier.dart';
export 'grammar_concept_card_view.dart';
export 'grammar_theory_extra_tab_views.dart';

class GrammarConceptTabView extends StatelessWidget {
  final GrammarUnit unit;

  const GrammarConceptTabView({super.key, required this.unit});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.sm,
        AppSpacing.md,
        AppSpacing.lg,
      ),
      child: GrammarConceptCardView(unit: unit, isMobile: true),
    );
  }
}

class GrammarFormulasTabView extends StatelessWidget {
  final GrammarUnit unit;

  const GrammarFormulasTabView({super.key, required this.unit});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final colors = context.colors;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.sm,
        AppSpacing.md,
        AppSpacing.lg,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GrammarTabSectionHeader(title: l10n.grammarFormulasTitle),
          AppGaps.v10,
          Container(
            decoration: BoxDecoration(
              color: theme.colorScheme.card,
              borderRadius: AppRadius.borderLg,
              border: Border.all(
                color: colors.borderHairline,
                width: AppDimensions.hairline,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < unit.formulas.length; i++) ...[
                  if (i > 0)
                    Divider(
                      height: 1,
                      thickness: 1,
                      color: colors.borderHairline,
                    ),
                  Padding(
                    padding: AppEdgeInsets.all16,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          GrammarKeyBeautifier.format(
                            unit.formulas.keys.elementAt(i),
                          ),
                          style: TextStyle(
                            fontSize: AppTypography.small,
                            fontWeight: FontWeight.w600,
                            height: 1.35,
                            color: theme.colorScheme.mutedForeground,
                          ),
                        ),
                        AppGaps.v6,
                        RichCardContent(
                          content: unit.formulas.values.elementAt(i),
                          crossAxisAlignment: CrossAxisAlignment.start,
                          textAlign: TextAlign.start,
                          textStyle: TextStyle(
                            fontSize: AppTypography.small,
                            height: 1.55,
                            color: theme.colorScheme.foreground,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class GrammarTabSectionHeader extends StatelessWidget {
  final IconData? icon;
  final Color? iconColor;
  final String title;

  const GrammarTabSectionHeader({
    super.key,
    this.icon,
    this.iconColor,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final headingStyle = TextStyle(
      fontSize: AppTypography.base,
      fontWeight: FontWeight.w700,
      color: theme.colorScheme.foreground,
    );
    if (icon == null) {
      return Text(title, style: headingStyle);
    }
    return Row(
      children: [
        Icon(
          icon,
          size: AppIconSize.sm,
          color: iconColor ?? theme.colorScheme.mutedForeground,
        ),
        AppGaps.h8,
        Expanded(child: Text(title, style: headingStyle)),
      ],
    );
  }
}

class GrammarExampleBox extends StatelessWidget {
  final IconData? iconData;
  final String content;
  final Color color;
  final bool isBold;

  const GrammarExampleBox({
    super.key,
    this.iconData,
    required this.content,
    required this.color,
    this.isBold = false,
  });

  @override
  Widget build(BuildContext context) {
    final resolvedIcon =
        iconData ?? (isBold ? LucideIcons.check : LucideIcons.x);
    return Container(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.smPlus,
        AppSpacing.s6,
        AppSpacing.sm,
        AppSpacing.s6,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.05),
        border: Border(left: BorderSide(color: color, width: 2.5)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.xxs),
            child: Icon(resolvedIcon, size: AppIconSize.sm, color: color),
          ),
          AppGaps.h8,
          Expanded(
            child: RichCardContent(
              content: content,
              crossAxisAlignment: CrossAxisAlignment.start,
              textAlign: TextAlign.start,
              textStyle: TextStyle(
                fontSize: AppTypography.small,
                color: color,
                fontWeight: isBold ? FontWeight.w600 : FontWeight.normal,
                height: 1.45,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
