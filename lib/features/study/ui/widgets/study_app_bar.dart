import 'package:go_router/go_router.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart';

import '../../../../core/models/card.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/cards/card_action_sheet_components.dart';
import '../../../../core/widgets/flanki_status_pill.dart';

class StudyAppBar extends StatelessWidget {
  final AppLocalizations l10n;
  final CardModel? currentCard;
  final int remainingCount;
  final int currentPosition;
  final int totalCount;
  final bool canUndo;
  final bool isWhiteboardOpen;
  final VoidCallback onUndo;
  final VoidCallback onToggleWhiteboard;
  final VoidCallback onOpenActions;

  const StudyAppBar({
    super.key,
    required this.l10n,
    required this.currentCard,
    required this.remainingCount,
    this.currentPosition = 0,
    this.totalCount = 0,
    required this.canUndo,
    required this.isWhiteboardOpen,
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
        ? getAnkiFlagColor(context, currentCard!.flag)
        : null;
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
              label: getAnkiFlagLabel(l10n, currentCard!.flag),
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
}
