import 'dart:math' as math;

import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart';

import '../../../../core/models/card.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/flanki_hairline_card.dart';
import '../../../../core/widgets/flanki_status_pill.dart';
import '../../../../core/widgets/rich_card_content.dart';
import '../../providers/card_browser_notifier.dart';

class DesktopCardDetailPane extends HookWidget {
  final CardModel card;
  final String? deckTitle;
  final CardBrowserNotifier browserNotifier;
  final VoidCallback? onEdit;

  const DesktopCardDetailPane({
    super.key,
    required this.card,
    this.deckTitle,
    required this.browserNotifier,
    this.onEdit,
  });

  static const int _matureThresholdDays = 21;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.colors;
    final l10n = context.l10n;
    final userTypedAnswer = useState('');

    useEffect(() {
      userTypedAnswer.value = '';
      return null;
    }, [card.id]);

    return Column(
      children: [
        _buildTopActionBar(context, theme, colors, l10n),
        const Divider(height: AppDimensions.hairline),
        Expanded(
          child: SingleChildScrollView(
            padding: AppEdgeInsets.all24,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 760),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildUnifiedContentCard(
                      context,
                      theme,
                      l10n,
                      userTypedAnswer,
                    ),
                    AppGaps.v20,
                    _buildFsrsInspectorCard(context, theme, colors, l10n),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTopActionBar(
    BuildContext context,
    ThemeData theme,
    AppColorsExtension colors,
    AppLocalizations l10n,
  ) {
    final noteTypeLabel = card.noteType == NoteType.cloze
        ? l10n.clozeNoteType
        : l10n.basicNoteType;

    return Container(
      height: 56,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
      color: theme.colorScheme.background,
      child: Row(
        children: [
          Flexible(
            child: FlankiStatusPill(
              label: deckTitle ?? card.deckId,
              tone: FlankiPillTone.brandSoft,
              foregroundColor: theme.colorScheme.foreground,
              padding: AppEdgeInsets.h8v4,
              fontSize: AppTypography.xSmall,
            ),
          ),
          AppGaps.h8,
          FlankiStatusPill(
            label: noteTypeLabel,
            tone: FlankiPillTone.neutral,
            foregroundColor: theme.colorScheme.mutedForeground,
            padding: AppEdgeInsets.h8v4,
            fontSize: AppTypography.xSmall,
          ),
          const Spacer(),
          if (onEdit != null) ...[
            SizedBox(
              height: AppDimensions.buttonHeightStandard,
              child: GhostButton(
                size: ButtonSize.small,
                alignment: Alignment.center,
                leading: const Icon(LucideIcons.pencil, size: AppIconSize.sm),
                onPressed: onEdit,
                child: Text(l10n.editCardContent, maxLines: 1, softWrap: false),
              ),
            ),
            AppGaps.h4,
          ],
          SizedBox(
            height: AppDimensions.buttonHeightStandard,
            child: GhostButton(
              size: ButtonSize.small,
              alignment: Alignment.center,
              leading: Icon(
                card.isSuspended ? LucideIcons.play : LucideIcons.circlePause,
                size: AppIconSize.sm,
              ),
              onPressed: () => browserNotifier.toggleCardSuspend(card.id),
              child: Text(
                card.isSuspended ? l10n.unsuspendCard : l10n.suspendCard,
                maxLines: 1,
                softWrap: false,
              ),
            ),
          ),
          AppGaps.h4,
          Tooltip(
            tooltip: (context) => TooltipContainer(child: Text(l10n.delete)),
            child: SizedBox(
              width: AppDimensions.buttonHeightStandard,
              height: AppDimensions.buttonHeightStandard,
              child: IconButton.ghost(
                size: ButtonSize.small,
                icon: Icon(
                  LucideIcons.trash2,
                  size: AppIconSize.md,
                  color: colors.ratingAgainInk,
                ),
                onPressed: () => browserNotifier.deleteCard(card.id),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUnifiedContentCard(
    BuildContext context,
    ThemeData theme,
    AppLocalizations l10n,
    ValueNotifier<String> userTypedAnswer,
  ) {
    return FlankiHairlineCard(
      padding: AppEdgeInsets.zero,
      clipAntiAlias: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: AppEdgeInsets.all24,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.frontSide,
                  style: context.textStyles.xSmallSemiBold.copyWith(
                    color: theme.colorScheme.mutedForeground,
                  ),
                ),
                AppGaps.v12,
                RichCardContent(
                  content: card.front,
                  textAlign: TextAlign.left,
                  typedAnswer: userTypedAnswer.value,
                  onAnswerChanged: (v) => userTypedAnswer.value = v,
                ),
              ],
            ),
          ),
          const Divider(height: AppDimensions.hairline),
          Padding(
            padding: AppEdgeInsets.all24,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.backSide,
                  style: context.textStyles.xSmallSemiBold.copyWith(
                    color: theme.colorScheme.mutedForeground,
                  ),
                ),
                AppGaps.v12,
                RichCardContent(
                  content: card.back,
                  textAlign: TextAlign.left,
                  typedAnswer: userTypedAnswer.value,
                ),
                if (card.tags.isNotEmpty) ...[
                  AppGaps.v12,
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.s6,
                    children: card.tags
                        .map(
                          (tag) => FlankiStatusPill(
                            label: tag,
                            tone: FlankiPillTone.neutral,
                            foregroundColor: theme.colorScheme.mutedForeground,
                            padding: AppEdgeInsets.h8v2,
                            fontSize: AppTypography.xSmall,
                          ),
                        )
                        .toList(growable: false),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFsrsInspectorCard(
    BuildContext context,
    ThemeData theme,
    AppColorsExtension colors,
    AppLocalizations l10n,
  ) {
    final now = DateTime.now();
    final (String stateLabel, Color stateColor) = _resolveState(
      theme,
      colors,
      l10n,
    );
    final nextReviewLabel = _resolveNextReview(l10n, now);
    final divider = Container(
      width: AppDimensions.hairline,
      color: theme.colorScheme.border,
    );

    return FlankiHairlineCard(
      padding: AppEdgeInsets.zero,
      clipAntiAlias: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.smPlus,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(l10n.fsrsScheduleTitle, style: context.textStyles.navBold),
                Text(
                  nextReviewLabel,
                  style: context.textStyles.xSmallMedium.copyWith(
                    color: theme.colorScheme.mutedForeground,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: AppDimensions.hairline),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: _InspectorCell(
                    label: l10n.filterAll,
                    value: stateLabel,
                    valueColor: stateColor,
                    isMono: false,
                  ),
                ),
                divider,
                Expanded(
                  child: _InspectorCell(
                    label: l10n.stabilityLabel,
                    value: '${card.stability.toStringAsFixed(1)}d',
                    valueColor: theme.colorScheme.foreground,
                    isMono: true,
                  ),
                ),
                divider,
                Expanded(
                  child: _InspectorCell(
                    label: l10n.difficultyLabel,
                    value: '${card.difficulty.toStringAsFixed(1)} / 10',
                    valueColor: theme.colorScheme.foreground,
                    isMono: true,
                  ),
                ),
                divider,
                Expanded(
                  child: _InspectorCell(
                    label: l10n.repsAndLapsesLabel,
                    value: '${card.reps} / ${card.lapses}',
                    valueColor: theme.colorScheme.foreground,
                    isMono: true,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  (String, Color) _resolveState(
    ThemeData theme,
    AppColorsExtension colors,
    AppLocalizations l10n,
  ) {
    if (card.isSuspended) {
      return (l10n.cardStateSuspended, theme.colorScheme.mutedForeground);
    }
    if (card.reps == 0) {
      return (l10n.cardStateNew, theme.colorScheme.foreground);
    }
    if (card.intervalDays >= _matureThresholdDays) {
      return (l10n.cardStateMature, colors.ratingEasyInk);
    }
    if (card.due != null && !card.due!.isAfter(DateTime.now())) {
      return (l10n.cardStateDue, colors.ratingGoodInk);
    }
    return (l10n.cardStateLearning, colors.ratingGoodInk);
  }

  String _resolveNextReview(AppLocalizations l10n, DateTime now) {
    if (card.isSuspended) return l10n.cardStateSuspended;
    if (card.reps == 0 && card.due == null) return l10n.notStudiedYetLabel;
    if (card.due != null && !card.due!.isAfter(now)) return l10n.dueTodayLabel;
    if (card.due != null) {
      final daysLeft = math.max(1, card.due!.difference(now).inDays);
      return l10n.dueInDaysLabel(daysLeft);
    }
    return l10n.dueInDaysLabel(math.max(1, card.intervalDays));
  }
}

class _InspectorCell extends StatelessWidget {
  final String label;
  final String value;
  final Color valueColor;
  final bool isMono;

  const _InspectorCell({
    required this.label,
    required this.value,
    required this.valueColor,
    required this.isMono,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppEdgeInsets.all16,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.textStyles.captionMuted,
          ),
          AppGaps.v4,
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.textStyles.smallSemiBold.copyWith(
              fontFamily: isMono
                  ? AppTypography.fontFamilyMono
                  : AppTypography.fontFamilySans,
              color: valueColor,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}
