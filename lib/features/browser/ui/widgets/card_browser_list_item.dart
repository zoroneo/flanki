import 'dart:math' as math;

import 'package:shadcn_flutter/shadcn_flutter.dart';

import '../../../../core/models/card.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/card_content_parser.dart';
import '../../../../core/widgets/cards/card_action_sheet.dart';
import '../../../../core/widgets/flanki_hairline_card.dart';
import '../../../../core/widgets/flanki_status_pill.dart';

class DesktopCardRowItem extends StatelessWidget {
  final CardModel card;
  final String? deckTitle;
  final bool isSelected;
  final VoidCallback onTap;

  const DesktopCardRowItem({
    super.key,
    required this.card,
    this.deckTitle,
    required this.isSelected,
    required this.onTap,
  });

  static const int _matureThresholdDays = 21;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.colors;
    final l10n = context.l10n;
    final now = DateTime.now();

    final rawDeck = (deckTitle ?? card.deckId).trim();
    final deckLabel = rawDeck.contains('::')
        ? rawDeck.split('::').last.trim()
        : rawDeck;
    final noteTypeLabel = card.noteType == NoteType.cloze
        ? l10n.clozeNoteType
        : l10n.basicNoteType;

    return Container(
      decoration: BoxDecoration(
        color: isSelected ? colors.brandSoft : theme.colorScheme.background,
        border: Border(
          left: isSelected
              ? BorderSide(color: theme.colorScheme.primary, width: 3)
              : BorderSide.none,
          bottom: BorderSide(
            color: colors.borderHairline,
            width: AppDimensions.hairline,
          ),
        ),
      ),
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.smPlus,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    if (card.hasFlag)
                      Container(
                        width: AppSpacing.sm,
                        height: AppSpacing.sm,
                        margin: const EdgeInsets.only(right: AppSpacing.sm),
                        decoration: BoxDecoration(
                          color: CardActionSheet.getFlagColor(
                            context,
                            card.flag,
                          ),
                          shape: BoxShape.circle,
                        ),
                      ),
                    Expanded(
                      child: Text(
                        CardContentParser.stripHtml(card.front),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.textStyles.smallSemiBold.copyWith(
                          color: theme.colorScheme.foreground,
                          decoration: card.isSuspended
                              ? TextDecoration.lineThrough
                              : null,
                        ),
                      ),
                    ),
                    AppGaps.h8,
                    _buildRowPill(l10n, now),
                  ],
                ),
                AppGaps.v4,
                Text(
                  CardContentParser.stripHtml(card.back),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.textStyles.xSmallMuted,
                ),
                AppGaps.v4,
                Text(
                  deckLabel.isNotEmpty
                      ? '$deckLabel · $noteTypeLabel'
                      : noteTypeLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.textStyles.captionMuted,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  FlankiStatusPill _buildRowPill(AppLocalizations l10n, DateTime now) {
    if (card.isSuspended) {
      return FlankiStatusPill(
        label: l10n.filterSuspended,
        tone: FlankiPillTone.warning,
        padding: AppEdgeInsets.h8v2,
        borderRadius: AppRadius.borderSm,
        fontSize: AppTypography.caption,
      );
    }
    if (card.due != null && !card.due!.isAfter(now)) {
      return FlankiStatusPill(
        label: l10n.dueTodayLabel,
        tone: FlankiPillTone.info,
        padding: AppEdgeInsets.h8v2,
        borderRadius: AppRadius.borderSm,
        fontSize: AppTypography.caption,
      );
    }
    if (card.difficulty >= 7.0 && card.reps > 0) {
      return FlankiStatusPill(
        label: l10n.cardStateLearning,
        tone: FlankiPillTone.due,
        padding: AppEdgeInsets.h8v2,
        borderRadius: AppRadius.borderSm,
        fontSize: AppTypography.caption,
      );
    }
    if (card.intervalDays >= _matureThresholdDays) {
      return FlankiStatusPill(
        label: l10n.dueInDaysLabel(card.intervalDays),
        tone: FlankiPillTone.success,
        padding: AppEdgeInsets.h8v2,
        borderRadius: AppRadius.borderSm,
        fontSize: AppTypography.caption,
      );
    }
    if (card.due != null) {
      final daysLeft = math.max(1, card.due!.difference(now).inDays);
      return FlankiStatusPill(
        label: l10n.dueInDaysLabel(daysLeft),
        tone: FlankiPillTone.neutral,
        padding: AppEdgeInsets.h8v2,
        borderRadius: AppRadius.borderSm,
        fontSize: AppTypography.caption,
      );
    }
    return FlankiStatusPill(
      label: l10n.cardStateNew,
      tone: FlankiPillTone.neutral,
      padding: AppEdgeInsets.h8v2,
      borderRadius: AppRadius.borderSm,
      fontSize: AppTypography.caption,
    );
  }
}

class MobileCardRowItem extends StatelessWidget {
  final CardModel card;
  final String? deckTitle;
  final VoidCallback onTap;

  const MobileCardRowItem({
    super.key,
    required this.card,
    this.deckTitle,
    required this.onTap,
  });

  static const int _matureThresholdDays = 21;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.colors;
    final l10n = context.l10n;
    final now = DateTime.now();

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.s10),
      child: FlankiHairlineCard(
        key: AppWidgetKeys.card(card.id),
        backgroundColor: card.isSuspended ? colors.surfaceSubtle : null,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.smPlus + 2,
          vertical: AppSpacing.smPlus + 2,
        ),
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: _buildFrontText(context, theme)),
                AppGaps.h8,
                _buildTrailingIcon(context, theme, colors),
              ],
            ),
            AppGaps.v4,
            _buildBackText(context, theme),
            AppGaps.v10,
            _buildMetaRow(context, theme, colors, l10n, now),
          ],
        ),
      ),
    );
  }

  Widget _buildFrontText(BuildContext context, ThemeData theme) {
    return Text(
      CardContentParser.stripHtml(card.front),
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: context.textStyles.smallSemiBold.copyWith(
        fontSize: AppTypography.small + 1,
        fontWeight: card.isSuspended ? FontWeight.w500 : FontWeight.w600,
        color: card.isSuspended
            ? theme.colorScheme.mutedForeground
            : theme.colorScheme.foreground,
      ),
    );
  }

  Widget _buildBackText(BuildContext context, ThemeData theme) {
    return Text(
      CardContentParser.stripHtml(card.back),
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: context.textStyles.xSmallMuted.copyWith(
        fontSize: AppTypography.small - 1,
        color: card.isSuspended
            ? theme.colorScheme.mutedForeground.withValues(alpha: 0.75)
            : theme.colorScheme.mutedForeground,
      ),
    );
  }

  Widget _buildTrailingIcon(
    BuildContext context,
    ThemeData theme,
    AppColorsExtension colors,
  ) {
    if (card.isSuspended) {
      return Icon(
        LucideIcons.circlePause,
        size: AppIconSize.md,
        color: theme.colorScheme.mutedForeground,
      );
    }
    if (card.hasFlag) {
      return Icon(
        LucideIcons.flag,
        size: AppIconSize.md,
        color: CardActionSheet.getFlagColor(context, card.flag),
      );
    }
    if (card.intervalDays >= _matureThresholdDays) {
      return Icon(
        LucideIcons.badgeCheck,
        size: AppIconSize.md,
        color: colors.ratingEasyInk,
      );
    }
    return Icon(
      LucideIcons.chevronRight,
      size: AppIconSize.md,
      color: theme.colorScheme.mutedForeground,
    );
  }

  Widget _buildMetaRow(
    BuildContext context,
    ThemeData theme,
    AppColorsExtension colors,
    AppLocalizations l10n,
    DateTime now,
  ) {
    const pillPadding = EdgeInsets.symmetric(
      horizontal: AppSpacing.sm,
      vertical: AppSpacing.xxs + 1,
    );
    final rawDeckLabel = deckTitle ?? card.deckId;
    final compactDeckLabel = _formatCompactDeckLabel(rawDeckLabel);
    final fsrsMetric = _buildFsrsMetric();
    final dueWidget = _buildDueText(context, theme, colors, l10n, now);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Row(
            children: [
              if (compactDeckLabel.isNotEmpty) ...[
                Flexible(
                  child: FlankiStatusPill(
                    label: compactDeckLabel,
                    backgroundColor: card.isSuspended
                        ? theme.colorScheme.card
                        : colors.surfaceSubtle,
                    foregroundColor: theme.colorScheme.mutedForeground,
                    padding: pillPadding,
                    borderRadius: AppRadius.borderFull,
                    fontWeight: FontWeight.w500,
                    fontSize: AppTypography.sub,
                  ),
                ),
                AppGaps.h8,
              ],
              _buildStatePill(theme, l10n, now, pillPadding),
            ],
          ),
        ),
        if (dueWidget != null || fsrsMetric != null) ...[
          AppGaps.h8,
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              ?dueWidget,
              if (dueWidget != null && fsrsMetric != null) AppGaps.h8,
              if (fsrsMetric != null)
                Text(
                  fsrsMetric,
                  style: context.textStyles.codeSmall.copyWith(
                    color: theme.colorScheme.mutedForeground,
                  ),
                ),
            ],
          ),
        ],
      ],
    );
  }

  String _formatCompactDeckLabel(String raw) {
    final trimmed = raw.trim();
    if (!trimmed.contains('::') || trimmed.length <= 22) return trimmed;
    final parts = trimmed
        .split('::')
        .map((p) => p.trim())
        .where((p) => p.isNotEmpty)
        .toList();
    return parts.isNotEmpty ? parts.last : trimmed;
  }

  FlankiStatusPill _buildStatePill(
    ThemeData theme,
    AppLocalizations l10n,
    DateTime now,
    EdgeInsetsGeometry pillPadding,
  ) {
    if (card.isSuspended) {
      return FlankiStatusPill(
        label: l10n.cardStateSuspended,
        backgroundColor: theme.colorScheme.card,
        foregroundColor: theme.colorScheme.mutedForeground,
        padding: pillPadding,
        borderRadius: AppRadius.borderFull,
        fontWeight: FontWeight.w500,
        fontSize: AppTypography.sub,
      );
    }
    if (card.reps == 0) {
      return FlankiStatusPill(
        label: l10n.cardStateNew,
        tone: FlankiPillTone.neutral,
        padding: pillPadding,
        borderRadius: AppRadius.borderFull,
        fontWeight: FontWeight.w500,
        fontSize: AppTypography.sub,
      );
    }
    if (card.intervalDays >= _matureThresholdDays) {
      return FlankiStatusPill(
        label: l10n.cardStateMature,
        tone: FlankiPillTone.success,
        padding: pillPadding,
        borderRadius: AppRadius.borderFull,
        fontWeight: FontWeight.w500,
        fontSize: AppTypography.sub,
      );
    }
    if (card.due != null && !card.due!.isAfter(now)) {
      return FlankiStatusPill(
        label: l10n.cardStateDue,
        tone: FlankiPillTone.due,
        padding: pillPadding,
        borderRadius: AppRadius.borderFull,
        fontWeight: FontWeight.w500,
        fontSize: AppTypography.sub,
      );
    }
    return FlankiStatusPill(
      label: l10n.cardStateLearning,
      tone: FlankiPillTone.info,
      padding: pillPadding,
      borderRadius: AppRadius.borderFull,
      fontWeight: FontWeight.w500,
      fontSize: AppTypography.sub,
    );
  }

  Widget? _buildDueText(
    BuildContext context,
    ThemeData theme,
    AppColorsExtension colors,
    AppLocalizations l10n,
    DateTime now,
  ) {
    if (card.isSuspended) return null;

    if (card.reps == 0 && card.due == null) {
      return Text(
        l10n.notStudiedYetLabel,
        style: context.textStyles.subMuted.copyWith(
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      );
    }
    if (card.due != null && !card.due!.isAfter(now)) {
      return Text(
        l10n.dueTodayLabel,
        style: context.textStyles.subSemiBold.copyWith(
          fontWeight: FontWeight.w500,
          color: colors.ratingAgainInk,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      );
    }
    if (card.due != null) {
      final daysLeft = math.max(1, card.due!.difference(now).inDays);
      return Text(
        l10n.dueInDaysLabel(daysLeft),
        style: context.textStyles.subMuted.copyWith(
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      );
    }
    if (card.intervalDays > 0) {
      return Text(
        l10n.dueInDaysLabel(card.intervalDays),
        style: context.textStyles.subMuted.copyWith(
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      );
    }
    return null;
  }

  String? _buildFsrsMetric() {
    if (card.stability > 0) {
      return 'S: ${card.stability.toStringAsFixed(1)}d';
    }
    if (card.difficulty > 0) {
      return 'D: ${card.difficulty.toStringAsFixed(1)}/10';
    }
    return null;
  }
}
