import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/flanki_hairline_card.dart';
import '../../../../core/widgets/rich_card_content.dart';
import '../../models/grammar_models.dart';
import 'grammar_cheatsheet_modal.dart';
import 'grammar_key_beautifier.dart';
import 'grammar_micro_lesson_list.dart';
import 'grammar_theory_tab_views.dart';

/// Tab 1 (default): Step-by-step micro-lessons only (no contrast matrix or prose dump).
class GrammarLessonsPane extends StatelessWidget {
  final GrammarUnit unit;
  final bool isMobile;

  const GrammarLessonsPane({
    super.key,
    required this.unit,
    this.isMobile = false,
  });

  @override
  Widget build(BuildContext context) {
    if (unit.microLessons.isNotEmpty) {
      return GrammarMicroLessonList(unit: unit, isMobile: isMobile);
    }

    final theme = Theme.of(context);
    final pad = isMobile ? AppEdgeInsets.h16 : AppEdgeInsets.zero;
    return Padding(
      padding: pad,
      child: RichCardContent(
        content: unit.coreConcept,
        crossAxisAlignment: CrossAxisAlignment.start,
        textAlign: TextAlign.start,
        textStyle: TextStyle(
          fontSize: isMobile ? AppTypography.small : AppTypography.base,
          height: AppTypography.lineHeightBody,
          color: theme.colorScheme.foreground,
        ),
      ),
    );
  }
}

/// Tab 2: Flat hairline-divided Common Traps (no contrast matrix, no nested boxes).
class GrammarCompareTrapsPane extends StatelessWidget {
  final GrammarUnit unit;
  final bool isMobile;

  const GrammarCompareTrapsPane({
    super.key,
    required this.unit,
    this.isMobile = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.colors;
    final l10n = context.l10n;
    final hPad = isMobile ? AppEdgeInsets.h16 : AppEdgeInsets.zero;

    if (unit.commonTraps.isEmpty) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: hPad,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GrammarTabSectionHeader(
            icon: LucideIcons.triangleAlert,
            title: l10n.grammarCommonTrapsTitle,
          ),
          AppGaps.v10,
          FlankiHairlineCard(
            padding: AppEdgeInsets.zero,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < unit.commonTraps.length; i++) ...[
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
                        RichCardContent(
                          content: unit.commonTraps[i].trap,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          textAlign: TextAlign.start,
                          textStyle: TextStyle(
                            fontSize: isMobile
                                ? AppTypography.small
                                : AppTypography.medium,
                            fontWeight: FontWeight.w600,
                            height: 1.4,
                            color: theme.colorScheme.foreground,
                          ),
                        ),
                        AppGaps.v8,
                        _FlatTrapLine(
                          icon: LucideIcons.x,
                          content: unit.commonTraps[i].exampleWrong,
                          color: colors.error,
                        ),
                        AppGaps.v4,
                        _FlatTrapLine(
                          icon: LucideIcons.check,
                          content: unit.commonTraps[i].exampleRight,
                          color: colors.success,
                          isBold: true,
                        ),
                        if (unit.commonTraps[i].note.isNotEmpty) ...[
                          AppGaps.v8,
                          RichCardContent(
                            content: unit.commonTraps[i].note,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            textAlign: TextAlign.start,
                            textStyle: TextStyle(
                              fontSize: AppTypography.small,
                              color: theme.colorScheme.mutedForeground,
                              height: AppTypography.lineHeightBody,
                            ),
                          ),
                        ],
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

class _FlatTrapLine extends StatelessWidget {
  final IconData icon;
  final String content;
  final Color color;
  final bool isBold;

  const _FlatTrapLine({
    required this.icon,
    required this.content,
    required this.color,
    this.isBold = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: AppSpacing.xxs),
          child: Icon(icon, size: AppIconSize.sm, color: color),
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
    );
  }
}

/// Tab 3: Core concept map + flat hairline-divided Formulas + Extra Guides.
class GrammarReferencePane extends HookWidget {
  final GrammarUnit unit;
  final bool isMobile;

  const GrammarReferencePane({
    super.key,
    required this.unit,
    this.isMobile = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.colors;
    final l10n = context.l10n;
    final query = useState<String>('');
    final hPad = isMobile ? AppEdgeInsets.h16 : AppEdgeInsets.zero;

    return Padding(
      padding: hPad,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (unit.coreConcept.trim().isNotEmpty) ...[
            Container(
              padding: AppEdgeInsets.all16,
              decoration: BoxDecoration(
                color: colors.surfaceSubtle,
                borderRadius: AppRadius.borderLg,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.grammarCoreConceptTitle,
                    style: context.textStyles.xSmallSemiBold.copyWith(
                      color: theme.colorScheme.mutedForeground,
                    ),
                  ),
                  AppGaps.v6,
                  RichCardContent(
                    content: unit.coreConcept,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    textAlign: TextAlign.start,
                    textStyle: TextStyle(
                      fontSize: isMobile
                          ? AppTypography.small
                          : AppTypography.base,
                      height: AppTypography.lineHeightBody,
                      color: theme.colorScheme.foreground,
                    ),
                  ),
                ],
              ),
            ),
            if (unit.formulas.isNotEmpty || unit.extraGuides.isNotEmpty)
              AppGaps.v20,
          ],
          if (unit.formulas.isNotEmpty) ...[
            GrammarTabSectionHeader(
              icon: LucideIcons.sigma,
              title: l10n.grammarFormulasTitle,
            ),
            AppGaps.v10,
            FlankiHairlineCard(
              padding: AppEdgeInsets.zero,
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
            if (unit.extraGuides.isNotEmpty) AppGaps.v20,
          ],
          if (unit.extraGuides.isNotEmpty) ...[
            GrammarTabSectionHeader(
              icon: LucideIcons.bookOpen,
              title: l10n.grammarExtraGuidesTitle,
            ),
            AppGaps.v10,
            TextField(
              features: const [
                InputFeature.leading(
                  Icon(LucideIcons.search, size: AppIconSize.sm),
                ),
              ],
              placeholder: Text(l10n.grammarCheatsheetSearchHint),
              onChanged: (v) => query.value = v,
            ),
            AppGaps.v10,
            FlankiHairlineCard(
              padding: AppEdgeInsets.zero,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var i = 0; i < unit.extraGuides.length; i++) ...[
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
                              unit.extraGuides.keys.elementAt(i),
                            ),
                            style: TextStyle(
                              fontSize: AppTypography.small,
                              fontWeight: FontWeight.w600,
                              color: theme.colorScheme.mutedForeground,
                            ),
                          ),
                          AppGaps.v6,
                          RichCardContent(
                            content:
                                GrammarCheatsheetModal.filterHtmlTablesByQuery(
                                  unit.extraGuides.values.elementAt(i),
                                  query.value,
                                ),
                            crossAxisAlignment: CrossAxisAlignment.start,
                            textAlign: TextAlign.start,
                            textStyle: TextStyle(
                              fontSize: AppTypography.small,
                              height: AppTypography.lineHeightBody,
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
        ],
      ),
    );
  }
}
