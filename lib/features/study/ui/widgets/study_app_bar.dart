import 'package:go_router/go_router.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart';

import '../../../../core/models/card.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/cards/card_action_sheet_components.dart';
import '../../../../core/widgets/flanki_status_pill.dart';

class StudyAppBar extends StatelessWidget {
  final AppLocalizations l10n;
  final CardModel? currentCard;
  final String? deckTitle;
  final int remainingCount;
  final int currentPosition;
  final int totalCount;
  final bool canUndo;
  final bool isWhiteboardOpen;
  final bool isDesktop;
  final VoidCallback onUndo;
  final VoidCallback onToggleWhiteboard;
  final VoidCallback onOpenActions;

  const StudyAppBar({
    super.key,
    required this.l10n,
    required this.currentCard,
    this.deckTitle,
    required this.remainingCount,
    this.currentPosition = 0,
    this.totalCount = 0,
    required this.canUndo,
    required this.isWhiteboardOpen,
    this.isDesktop = false,
    required this.onUndo,
    required this.onToggleWhiteboard,
    required this.onOpenActions,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.colors;
    final hasFlag = currentCard != null && currentCard!.hasFlag;
    final flagColor = hasFlag
        ? CardFlagHelper.getColor(context, currentCard!.flag)
        : null;

    if (isDesktop) {
      return _buildDesktopHeader(
        context: context,
        theme: theme,
        colors: colors,
        hasFlag: hasFlag,
        flagColor: flagColor,
      );
    }

    final progressText = totalCount > 0
        ? l10n.studyProgressCounter(currentPosition, totalCount)
        : l10n.cardsRemaining(remainingCount);

    return AppBar(
      leading: [
        IconButton.ghost(
          icon: const Icon(LucideIcons.chevronLeft, size: AppIconSize.md),
          onPressed: () => context.pop(),
        ),
      ],
      title: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: Text(
              progressText,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.textStyles.smallSemiBold.copyWith(
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
          if (hasFlag && flagColor != null) ...[
            AppGaps.h8,
            FlankiStatusPill(
              icon: LucideIcons.flag,
              label: CardFlagHelper.getLabel(l10n, currentCard!.flag),
              padding: AppEdgeInsets.h8v2,
              fontSize: AppTypography.xSmall,
              fontWeight: FontWeight.w500,
              backgroundColor: flagColor.withValues(alpha: 0.14),
              foregroundColor: flagColor,
            ),
          ],
        ],
      ),
      trailing: [
        IconButton.ghost(
          enabled: canUndo,
          icon: Icon(
            LucideIcons.undo2,
            size: AppIconSize.md,
            color: canUndo
                ? theme.colorScheme.mutedForeground
                : theme.colorScheme.mutedForeground.withValues(alpha: 0.4),
          ),
          onPressed: canUndo ? onUndo : null,
        ),
        IconButton.ghost(
          icon: Icon(
            LucideIcons.pencil,
            size: AppIconSize.md,
            color: isWhiteboardOpen
                ? theme.colorScheme.foreground
                : theme.colorScheme.mutedForeground,
          ),
          onPressed: onToggleWhiteboard,
        ),
        IconButton.ghost(
          icon: Icon(
            LucideIcons.ellipsisVertical,
            size: AppIconSize.md,
            color: colors.surfaceSubtle == theme.colorScheme.muted
                ? theme.colorScheme.mutedForeground
                : theme.colorScheme.mutedForeground,
          ),
          onPressed: onOpenActions,
        ),
      ],
    );
  }

  Widget _buildDesktopHeader({
    required BuildContext context,
    required ThemeData theme,
    required AppColorsExtension colors,
    required bool hasFlag,
    required Color? flagColor,
  }) {
    final countLabel = totalCount > 0
        ? '$currentPosition / $totalCount'
        : '$remainingCount';

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          height: AppDimensions.desktopHeaderHeight,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
          color: theme.colorScheme.background,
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
                  onPressed: () => context.pop(),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        l10n.grammarExitConfirm,
                        maxLines: 1,
                        softWrap: false,
                      ),
                      AppGaps.h6,
                      const _KbdCap(label: 'Esc'),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: Center(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (deckTitle != null && deckTitle!.isNotEmpty) ...[
                        Flexible(
                          child: Text(
                            deckTitle!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.textStyles.smallSemiBold,
                          ),
                        ),
                        AppGaps.h12,
                      ],
                      FlankiStatusPill(
                        label: countLabel,
                        tone: FlankiPillTone.neutral,
                        foregroundColor: theme.colorScheme.mutedForeground,
                        padding: AppEdgeInsets.h8v2,
                        fontSize: AppTypography.xSmall,
                      ),
                      if (hasFlag && flagColor != null) ...[
                        AppGaps.h8,
                        FlankiStatusPill(
                          icon: LucideIcons.flag,
                          label: CardFlagHelper.getLabel(l10n, currentCard!.flag),
                          padding: AppEdgeInsets.h8v2,
                          fontSize: AppTypography.xSmall,
                          fontWeight: FontWeight.w500,
                          backgroundColor: flagColor.withValues(alpha: 0.14),
                          foregroundColor: flagColor,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    height: AppDimensions.buttonHeightStandard,
                    child: GhostButton(
                      size: ButtonSize.small,
                      alignment: Alignment.center,
                      enabled: canUndo,
                      onPressed: canUndo ? onUndo : null,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            LucideIcons.undo2,
                            size: AppIconSize.md,
                            color: canUndo
                                ? theme.colorScheme.mutedForeground
                                : theme.colorScheme.mutedForeground.withValues(
                                    alpha: 0.4,
                                  ),
                          ),
                          AppGaps.h6,
                          const _KbdCap(label: 'Z'),
                        ],
                      ),
                    ),
                  ),
                  AppGaps.h4,
                  SizedBox(
                    width: AppDimensions.buttonHeightStandard,
                    height: AppDimensions.buttonHeightStandard,
                    child: IconButton.ghost(
                      size: ButtonSize.small,
                      icon: Icon(
                        LucideIcons.pencil,
                        size: AppIconSize.md,
                        color: isWhiteboardOpen
                            ? theme.colorScheme.foreground
                            : theme.colorScheme.mutedForeground,
                      ),
                      onPressed: onToggleWhiteboard,
                    ),
                  ),
                  AppGaps.h4,
                  SizedBox(
                    width: AppDimensions.buttonHeightStandard,
                    height: AppDimensions.buttonHeightStandard,
                    child: IconButton.ghost(
                      size: ButtonSize.small,
                      icon: Icon(
                        LucideIcons.flag,
                        size: AppIconSize.md,
                        color: flagColor ?? theme.colorScheme.mutedForeground,
                      ),
                      onPressed: onOpenActions,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const Divider(height: AppDimensions.hairline),
      ],
    );
  }
}

class _KbdCap extends StatelessWidget {
  final String label;

  const _KbdCap({required this.label});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.colors;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: colors.surfaceSubtle,
        borderRadius: AppRadius.borderSm,
      ),
      child: Text(
        label,
        style: theme.typography.xSmall.copyWith(
          fontFamily: AppTypography.fontFamilyMono,
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: theme.colorScheme.foreground,
        ),
      ),
    );
  }
}
