import 'package:shadcn_flutter/shadcn_flutter.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/flanki_status_pill.dart';

class DeckDesktopHeader extends StatelessWidget {
  final int deckCount;
  final ValueNotifier<String> searchQuery;
  final VoidCallback onAddDeck;
  final VoidCallback onImportApkg;
  final VoidCallback onOpenVocabLibrary;
  final VoidCallback onCustomStudy;
  final dynamic l10n;

  const DeckDesktopHeader({
    super.key,
    required this.deckCount,
    required this.searchQuery,
    required this.onAddDeck,
    required this.onImportApkg,
    required this.onOpenVocabLibrary,
    required this.onCustomStudy,
    required this.l10n,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          height: AppDimensions.desktopHeaderHeight,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
          color: theme.colorScheme.background,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final isNarrow = constraints.maxWidth < 780;
              final searchWidth = constraints.maxWidth < 860 ? 180.0 : 240.0;

              return Row(
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        Flexible(
                          child: Text(
                            l10n.navDecks,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.typography.large.copyWith(
                              fontWeight: FontWeight.w700,
                              letterSpacing: -0.35,
                            ),
                          ),
                        ),
                        AppGaps.h12,
                        FlankiStatusPill(
                          label: '$deckCount',
                          tone: FlankiPillTone.neutral,
                          padding: AppEdgeInsets.h8v2,
                          fontSize: AppTypography.xSmall,
                        ),
                      ],
                    ),
                  ),
                  AppGaps.h12,
                  SizedBox(
                    width: searchWidth,
                    height: AppDimensions.buttonHeightStandard,
                    child: TextField(
                      features: [
                        InputFeature.leading(
                          Icon(
                            LucideIcons.search,
                            size: AppIconSize.md,
                            color: theme.colorScheme.mutedForeground,
                          ),
                        ),
                      ],
                      placeholder: Text(l10n.searchDecks),
                      onChanged: (val) => searchQuery.value = val,
                    ),
                  ),
                  AppGaps.h8,
                  if (isNarrow)
                    Tooltip(
                      tooltip: (context) =>
                          TooltipContainer(child: Text(l10n.importApkg)),
                      child: SizedBox(
                        width: AppDimensions.buttonHeightStandard,
                        height: AppDimensions.buttonHeightStandard,
                        child: IconButton.ghost(
                          size: ButtonSize.small,
                          icon: const Icon(
                            LucideIcons.fileUp,
                            size: AppIconSize.sm,
                          ),
                          onPressed: onImportApkg,
                        ),
                      ),
                    )
                  else
                    SizedBox(
                      height: AppDimensions.buttonHeightStandard,
                      child: GhostButton(
                        alignment: Alignment.center,
                        leading: const Icon(
                          LucideIcons.fileUp,
                          size: AppIconSize.sm,
                        ),
                        onPressed: onImportApkg,
                        child: Text(
                          l10n.importApkg,
                          maxLines: 1,
                          softWrap: false,
                        ),
                      ),
                    ),
                  AppGaps.h4,
                  if (isNarrow)
                    Tooltip(
                      tooltip: (context) =>
                          TooltipContainer(child: Text(l10n.vocabLibrary)),
                      child: SizedBox(
                        width: AppDimensions.buttonHeightStandard,
                        height: AppDimensions.buttonHeightStandard,
                        child: IconButton.ghost(
                          size: ButtonSize.small,
                          icon: const Icon(
                            LucideIcons.bookOpen,
                            size: AppIconSize.sm,
                          ),
                          onPressed: onOpenVocabLibrary,
                        ),
                      ),
                    )
                  else
                    SizedBox(
                      height: AppDimensions.buttonHeightStandard,
                      child: GhostButton(
                        alignment: Alignment.center,
                        leading: const Icon(
                          LucideIcons.bookOpen,
                          size: AppIconSize.sm,
                        ),
                        onPressed: onOpenVocabLibrary,
                        child: Text(
                          l10n.vocabLibrary,
                          maxLines: 1,
                          softWrap: false,
                        ),
                      ),
                    ),
                  AppGaps.h4,
                  Tooltip(
                    tooltip: (context) =>
                        TooltipContainer(child: Text(l10n.customStudy)),
                    child: SizedBox(
                      width: AppDimensions.buttonHeightStandard,
                      height: AppDimensions.buttonHeightStandard,
                      child: IconButton.ghost(
                        size: ButtonSize.small,
                        icon: const Icon(LucideIcons.zap, size: AppIconSize.sm),
                        onPressed: onCustomStudy,
                      ),
                    ),
                  ),
                  AppGaps.h8,
                  SizedBox(
                    height: AppDimensions.buttonHeightStandard,
                    child: PrimaryButton(
                      alignment: Alignment.center,
                      leading: const Icon(
                        LucideIcons.plus,
                        size: AppIconSize.sm,
                      ),
                      onPressed: onAddDeck,
                      child: Text(
                        l10n.addNewDeck,
                        maxLines: 1,
                        softWrap: false,
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
        const Divider(height: AppDimensions.hairline),
      ],
    );
  }
}
