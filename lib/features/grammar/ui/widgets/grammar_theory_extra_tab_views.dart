import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/rich_card_content.dart';
import '../../models/grammar_models.dart';
import 'grammar_cheatsheet_modal.dart';
import 'grammar_key_beautifier.dart';
import 'grammar_theory_tab_views.dart';

class GrammarTrapsTabView extends StatelessWidget {
  final GrammarUnit unit;

  const GrammarTrapsTabView({super.key, required this.unit});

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
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GrammarTabSectionHeader(title: l10n.grammarCommonTrapsTitle),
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
                            fontSize: AppTypography.medium,
                            fontWeight: FontWeight.w600,
                            height: 1.4,
                            color: theme.colorScheme.foreground,
                          ),
                        ),
                        AppGaps.v10,
                        GrammarExampleBox(
                          iconData: LucideIcons.x,
                          content: unit.commonTraps[i].exampleWrong,
                          color: colors.error,
                        ),
                        AppGaps.v6,
                        GrammarExampleBox(
                          iconData: LucideIcons.check,
                          content: unit.commonTraps[i].exampleRight,
                          color: colors.success,
                          isBold: true,
                        ),
                        if (unit.commonTraps[i].note.isNotEmpty) ...[
                          AppGaps.v10,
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

class GrammarGuidesTabView extends HookWidget {
  final GrammarUnit unit;

  const GrammarGuidesTabView({super.key, required this.unit});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final colors = context.colors;
    final query = useState<String>('');

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.sm,
        AppSpacing.md,
        AppSpacing.lg,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GrammarTabSectionHeader(title: l10n.grammarExtraGuidesTitle),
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
          AppGaps.v12,
          ...unit.extraGuides.entries.map((entry) {
            final filtered = GrammarCheatsheetModal.filterHtmlTablesByQuery(
              entry.value,
              query.value,
            );
            return Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    GrammarKeyBeautifier.format(entry.key),
                    style: TextStyle(
                      fontSize: AppTypography.small,
                      fontWeight: FontWeight.w600,
                      color: theme.colorScheme.mutedForeground,
                    ),
                  ),
                  AppGaps.v8,
                  Container(
                    width: double.infinity,
                    clipBehavior: Clip.antiAlias,
                    padding: AppEdgeInsets.all12,
                    decoration: BoxDecoration(
                      color: theme.colorScheme.card,
                      borderRadius: AppRadius.borderLg,
                      border: Border.all(
                        color: colors.borderHairline,
                        width: AppDimensions.hairline,
                      ),
                    ),
                    child: filtered.isEmpty
                        ? Text(
                            l10n.grammarCheatsheetNoMatches,
                            style: TextStyle(
                              fontSize: AppTypography.small,
                              color: theme.colorScheme.mutedForeground,
                            ),
                          )
                        : RichCardContent(
                            content: filtered,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            textAlign: TextAlign.start,
                            textStyle: TextStyle(
                              fontSize: AppTypography.small,
                              height: AppTypography.lineHeightBody,
                              color: theme.colorScheme.foreground,
                            ),
                          ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}
