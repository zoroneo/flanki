import 'package:shadcn_flutter/shadcn_flutter.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/flanki_desktop_header.dart';
import '../../../../core/widgets/flanki_status_pill.dart';
import '../../models/grammar_models.dart';
import 'grammar_cheatsheet_modal.dart';

/// Top bar (desktop workspace or mobile AppBar) for [GrammarCatalogScreen].
class GrammarCatalogAppBar extends StatelessWidget {
  final List<GrammarUnit> allUnits;
  final int unitCount;
  final int questionCount;
  final bool isMobile;
  final ValueNotifier<String> searchQuery;

  const GrammarCatalogAppBar({
    super.key,
    required this.allUnits,
    required this.unitCount,
    required this.questionCount,
    required this.isMobile,
    required this.searchQuery,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colors = context.colors;

    if (!isMobile) {
      return FlankiDesktopHeader(
        child: Row(
          children: [
            Expanded(
              child: Row(
                children: [
                  Flexible(
                    child: Text(
                      l10n.navGrammar,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.textStyles.h4.copyWith(
                        letterSpacing: -0.36,
                      ),
                    ),
                  ),
                  AppGaps.h8,
                  FlankiStatusPill(
                    label: l10n.grammarUnitsShortCount(unitCount),
                    tone: FlankiPillTone.neutral,
                    foregroundColor: theme.colorScheme.mutedForeground,
                    padding: AppEdgeInsets.countBadge,
                  ),
                  AppGaps.h6,
                  FlankiStatusPill(
                    label: l10n.grammarQuestionsCountPill(questionCount),
                    tone: FlankiPillTone.neutral,
                    foregroundColor: theme.colorScheme.mutedForeground,
                    padding: AppEdgeInsets.countBadge,
                  ),
                ],
              ),
            ),
            if (allUnits.isNotEmpty) ...[
              AppGaps.h12,
              SizedBox(
                height: AppDimensions.buttonHeightStandard,
                child: OutlineButton(
                  size: ButtonSize.small,
                  alignment: Alignment.center,
                  leading: const Icon(
                    LucideIcons.bookMarked,
                    size: AppIconSize.sm,
                  ),
                  onPressed: () =>
                      GrammarCheatsheetModal.show(context, units: allUnits),
                  child: Text(
                    l10n.grammarCheatsheetButton,
                    maxLines: 1,
                    softWrap: false,
                  ),
                ),
              ),
            ],
            AppGaps.h8,
            SizedBox(
              width: 260,
              height: AppDimensions.buttonHeightStandard,
              child: GrammarCatalogSearchField(searchQuery: searchQuery),
            ),
          ],
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.background,
        border: Border(
          bottom: BorderSide(
            color: colors.borderHairline,
            width: AppDimensions.hairline,
          ),
        ),
      ),
      child: AppBar(
        title: Row(
          children: [
            Icon(
              LucideIcons.bookOpen,
              size: AppIconSize.md,
              color: theme.colorScheme.foreground,
            ),
            AppGaps.h8,
            Flexible(
              child: Text(
                l10n.navGrammar,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.textStyles.largeBold.copyWith(
                  letterSpacing: -0.36,
                ),
              ),
            ),
            AppGaps.h8,
            FlankiStatusPill(
              label: l10n.grammarUnitsShortCount(unitCount),
              tone: FlankiPillTone.neutral,
              foregroundColor: theme.colorScheme.mutedForeground,
              padding: AppEdgeInsets.countBadge,
            ),
          ],
        ),
        trailing: [
          if (allUnits.isNotEmpty)
            IconButton.outline(
              icon: const Icon(LucideIcons.bookMarked, size: AppIconSize.sm),
              onPressed: () =>
                  GrammarCheatsheetModal.show(context, units: allUnits),
            ),
        ],
      ),
    );
  }
}

/// Shared search input for [GrammarCatalogScreen].
class GrammarCatalogSearchField extends StatelessWidget {
  final ValueNotifier<String> searchQuery;

  const GrammarCatalogSearchField({super.key, required this.searchQuery});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ConstrainedBox(
      constraints: const BoxConstraints(
        minHeight: AppDimensions.touchTargetMin,
      ),
      child: TextField(
        features: const [
          InputFeature.leading(Icon(LucideIcons.search, size: AppIconSize.sm)),
        ],
        placeholder: Text(l10n.grammarSearchPlaceholder),
        onChanged: (val) => searchQuery.value = val,
      ),
    );
  }
}
