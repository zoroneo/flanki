import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/flanki_hairline_card.dart';
import '../../../../core/widgets/flanki_status_pill.dart';
import '../../models/exam_models.dart';
import '../../models/wrong_notebook_state.dart';
import 'exam_audio_player_bar.dart';

/// Card displaying a single mistake entry with question prompt, answer contrast,
/// explanation quote, repeat count, and status transition actions.
class WrongNotebookCard extends HookWidget {
  final WrongNotebookItem item;
  final ValueChanged<WrongQuestionStatus> onMarkStatus;
  final VoidCallback? onSaveToFlashcard;
  final bool isDesktop;

  const WrongNotebookCard({
    super.key,
    required this.item,
    required this.onMarkStatus,
    this.onSaveToFlashcard,
    this.isDesktop = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.colors;
    final l10n = context.l10n;
    final wrong = item.wrong;
    final question = item.question;
    final showAudio = useState(false);
    final hasAudio =
        question?.audioUrl != null && question!.audioUrl!.trim().isNotEmpty;

    final pillTone = switch (wrong.status) {
      WrongQuestionStatus.newQuestion => FlankiPillTone.due,
      WrongQuestionStatus.reviewing => FlankiPillTone.warning,
      WrongQuestionStatus.mastered => FlankiPillTone.success,
    };

    final examDisplay = (item.examTitle != null && item.examTitle!.isNotEmpty)
        ? item.examTitle!
        : wrong.examId;
    final sourceLabel = question != null
        ? l10n.wrongQuestionNumberSuffix(examDisplay, question.questionNumber)
        : examDisplay;

    final userAnswerText = _formatOptionDisplay(
      wrong.userAnswer,
      question,
      l10n,
    );
    final correctAnswerText =
        question != null && question.correctAnswer.trim().isNotEmpty
        ? _formatOptionDisplay(question.correctAnswer, question, l10n)
        : null;

    final explanation = wrong.explanation.trim().isNotEmpty
        ? wrong.explanation.trim()
        : (question?.explanation.trim() ?? '');

    return FlankiHairlineCard(
      padding: isDesktop ? AppEdgeInsets.all20 : AppEdgeInsets.all16,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: Row(
                  children: [
                    FlankiStatusPill(
                      label: wrong.status.getLocalizedLabel(l10n),
                      tone: pillTone,
                      borderRadius: AppRadius.borderFull,
                      padding: AppEdgeInsets.h8v4,
                      fontSize: AppTypography.sub,
                    ),
                    AppGaps.h8,
                    Flexible(
                      child: Text(
                        sourceLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.textStyles.xSmallMuted.copyWith(
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              AppGaps.h8,
              if (hasAudio) ...[
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => showAudio.value = !showAudio.value,
                  child: MouseRegion(
                    cursor: SystemMouseCursors.click,
                    child: Container(
                      padding: AppEdgeInsets.h8v4,
                      decoration: BoxDecoration(
                        color: colors.surfaceSubtle,
                        borderRadius: AppRadius.borderMd,
                        border: Border.all(
                          color: colors.borderHairline,
                          width: AppDimensions.hairline,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            LucideIcons.volume2,
                            size: AppIconSize.xs,
                            color: theme.colorScheme.foreground,
                          ),
                          AppGaps.h4,
                          Text(
                            l10n.examReplayAudio,
                            style: context.textStyles.subSemiBold,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                AppGaps.h8,
              ],
              Text(
                l10n.wrongRepeatCount(item.repeatCount),
                style: context.textStyles.xSmallSemiBold.copyWith(
                  color: wrong.status == WrongQuestionStatus.newQuestion
                      ? colors.ratingAgainInk
                      : theme.colorScheme.mutedForeground,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
          if (hasAudio && showAudio.value) ...[
            AppGaps.v8,
            ExamAudioPlayerBar(
              audioUrl: question.audioUrl!,
              clipToRange: true,
            ),
          ],
          if (question != null && question.questionText.trim().isNotEmpty) ...[
            AppGaps.v12,
            Text(
              question.questionText.trim(),
              style: context.textStyles.bodySemiBold.copyWith(
                height: AppTypography.lineHeightBody,
              ),
            ),
          ],
          AppGaps.v12,
          Container(
            padding: AppEdgeInsets.v10,
            decoration: BoxDecoration(
              border: Border.symmetric(
                horizontal: BorderSide(
                  color: colors.borderHairline,
                  width: AppDimensions.hairline,
                ),
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _AnswerContrastRow(
                  label: l10n.examUserPickLabel,
                  value: userAnswerText,
                  valueColor: colors.ratingAgainInk,
                  isBold: false,
                ),
                if (correctAnswerText != null) ...[
                  AppGaps.v6,
                  _AnswerContrastRow(
                    label: l10n.examCorrectAnswerLabel,
                    value: correctAnswerText,
                    valueColor: colors.ratingEasyInk,
                    isBold: true,
                  ),
                ],
              ],
            ),
          ),
          if (explanation.isNotEmpty) ...[
            AppGaps.v12,
            Container(
              padding: const EdgeInsets.only(left: AppSpacing.smPlus),
              decoration: BoxDecoration(
                border: Border(
                  left: BorderSide(
                    color: colors.borderHairline,
                    width: AppDimensions.borderSelected,
                  ),
                ),
              ),
              child: Text(
                explanation,
                style: context.textStyles.nav.copyWith(
                  fontWeight: FontWeight.w400,
                  height: AppTypography.lineHeightBody,
                  color: theme.colorScheme.mutedForeground,
                ),
              ),
            ),
          ],
          AppGaps.v12,
          SizedBox(
            width: double.infinity,
            child: Wrap(
              alignment: WrapAlignment.end,
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.xs,
              children: _buildActions(context, wrong.status),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildActions(BuildContext context, WrongQuestionStatus status) {
    final l10n = context.l10n;
    final colors = context.colors;
    final theme = Theme.of(context);

    final saveAction = onSaveToFlashcard != null
        ? _CompactCardAction(
            label: l10n.examSaveToFlashcard,
            icon: LucideIcons.bookmarkPlus,
            foregroundColor: theme.colorScheme.mutedForeground,
            onTap: onSaveToFlashcard!,
          )
        : null;

    switch (status) {
      case WrongQuestionStatus.newQuestion:
        return [
          ?saveAction,
          _CompactCardAction(
            label: l10n.wrongMoveToReviewingAction,
            foregroundColor: theme.colorScheme.mutedForeground,
            onTap: () => onMarkStatus(WrongQuestionStatus.reviewing),
          ),
          _CompactCardAction(
            label: l10n.masteredMistakeButton,
            icon: LucideIcons.check,
            backgroundColor: colors.surfaceSubtle,
            foregroundColor: theme.colorScheme.foreground,
            onTap: () => onMarkStatus(WrongQuestionStatus.mastered),
          ),
        ];
      case WrongQuestionStatus.reviewing:
        return [
          ?saveAction,
          _CompactCardAction(
            label: l10n.masteredMistakeButton,
            icon: LucideIcons.check,
            backgroundColor: colors.surfaceSubtle,
            foregroundColor: theme.colorScheme.foreground,
            onTap: () => onMarkStatus(WrongQuestionStatus.mastered),
          ),
        ];
      case WrongQuestionStatus.mastered:
        return [
          ?saveAction,
          _CompactCardAction(
            label: l10n.reviewMistakeButton,
            foregroundColor: theme.colorScheme.mutedForeground,
            onTap: () => onMarkStatus(WrongQuestionStatus.reviewing),
          ),
        ];
    }
  }

  String _formatOptionDisplay(
    String answerCode,
    ExamQuestionModel? question,
    AppLocalizations l10n,
  ) {
    final trimmed = answerCode.trim();
    if (trimmed.isEmpty) return l10n.unansweredPlaceholder;
    if (question == null) return trimmed;
    final normalized = trimmed.toUpperCase();
    for (final opt in question.options) {
      if (opt.id.trim().toUpperCase() == normalized) {
        return opt.text.trim().isNotEmpty
            ? '${opt.id}. ${opt.text.trim()}'
            : opt.id;
      }
    }
    return trimmed;
  }
}

class _AnswerContrastRow extends StatelessWidget {
  final String label;
  final String value;
  final Color valueColor;
  final bool isBold;

  const _AnswerContrastRow({
    required this.label,
    required this.value,
    required this.valueColor,
    required this.isBold,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: context.textStyles.nav.copyWith(
            fontWeight: FontWeight.w400,
            color: Theme.of(context).colorScheme.mutedForeground,
          ),
        ),
        AppGaps.h12,
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: context.textStyles.nav.copyWith(
              fontWeight: isBold ? FontWeight.w600 : FontWeight.w500,
              color: valueColor,
            ),
          ),
        ),
      ],
    );
  }
}

class _CompactCardAction extends StatelessWidget {
  final String label;
  final IconData? icon;
  final Color? backgroundColor;
  final Color foregroundColor;
  final VoidCallback onTap;

  const _CompactCardAction({
    required this.label,
    this.icon,
    this.backgroundColor,
    required this.foregroundColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          child: Container(
            constraints: const BoxConstraints(minHeight: 36),
            padding: AppEdgeInsets.h12v6,
            decoration: BoxDecoration(
              color: backgroundColor ?? AppColors.transparent,
              borderRadius: AppRadius.borderMd,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[
                  Icon(icon, size: AppIconSize.sm, color: foregroundColor),
                  AppGaps.h4,
                ],
                Text(
                  label,
                  style: context.textStyles.xSmallSemiBold.copyWith(
                    color: foregroundColor,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
