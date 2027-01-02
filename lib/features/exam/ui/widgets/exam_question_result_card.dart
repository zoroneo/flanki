import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/flanki_hairline_card.dart';
import '../../../../core/widgets/flanki_status_pill.dart';
import '../../models/exam_models.dart';
import 'exam_audio_player_bar.dart';
import 'exam_media_widgets.dart';

/// Stitch hairline result review card with answer contrast and explanation quote.
class ExamQuestionResultCard extends HookWidget {
  final ExamQuestionModel question;
  final String? userAnswer;
  final AppLocalizations l10n;
  final String? sectionTitle;
  final VoidCallback? onSaveToFlashcard;

  const ExamQuestionResultCard({
    super.key,
    required this.question,
    required this.userAnswer,
    required this.l10n,
    this.sectionTitle,
    this.onSaveToFlashcard,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.colors;
    final showAudio = useState(false);
    final userAns = userAnswer;
    final hasAnswered = userAns != null && userAns.trim().isNotEmpty;
    final isCorrect =
        hasAnswered &&
        userAns.trim().toUpperCase() ==
            question.correctAnswer.trim().toUpperCase();

    final hasAudio = question.audioUrl != null && question.audioUrl!.isNotEmpty;
    final userOptionText = _findOptionText(userAns);
    final correctOptionText = _findOptionText(question.correctAnswer);

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.smPlus),
      child: FlankiHairlineCard(
        padding: AppEdgeInsets.all16,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    sectionTitle != null && sectionTitle!.isNotEmpty
                        ? '${l10n.questionNumberPrefix(question.questionNumber)} · $sectionTitle'
                        : l10n.questionNumberPrefix(question.questionNumber),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.textStyles.xSmallSemiBold.copyWith(
                      color: theme.colorScheme.mutedForeground,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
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
                FlankiStatusPill(
                  label: isCorrect
                      ? l10n.correctBadge
                      : (!hasAnswered
                            ? l10n.examFilterUnanswered
                            : l10n.incorrectBadge),
                  tone: isCorrect
                      ? FlankiPillTone.success
                      : (!hasAnswered
                            ? FlankiPillTone.neutral
                            : FlankiPillTone.due),
                  borderRadius: AppRadius.borderFull,
                  padding: AppEdgeInsets.h8v4,
                  fontSize: AppTypography.sub,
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
            if (question.imageUrl != null && question.imageUrl!.isNotEmpty) ...[
              AppGaps.v8,
              ExamMediaImage(imageUrl: question.imageUrl!, maxHeight: 180),
            ],
            AppGaps.v10,
            ExamRichText(
              content: question.questionText,
              style: context.textStyles.mediumSemiBold.copyWith(
                height: AppTypography.lineHeightBody,
              ),
            ),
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
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.examUserPickLabel,
                        style: context.textStyles.nav.copyWith(
                          fontWeight: FontWeight.w400,
                          color: theme.colorScheme.mutedForeground,
                        ),
                      ),
                      AppGaps.h12,
                      Expanded(
                        child: Text(
                          hasAnswered
                              ? (userOptionText.isNotEmpty
                                    ? '$userAns. $userOptionText'
                                    : userAns)
                              : l10n.unansweredPlaceholder,
                          textAlign: TextAlign.end,
                          style: context.textStyles.nav.copyWith(
                            fontWeight: FontWeight.w500,
                            color: isCorrect
                                ? colors.ratingEasyInk
                                : colors.ratingAgainInk,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (!isCorrect) ...[
                    AppGaps.v6,
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.examCorrectAnswerLabel,
                          style: context.textStyles.nav.copyWith(
                            fontWeight: FontWeight.w400,
                            color: theme.colorScheme.mutedForeground,
                          ),
                        ),
                        AppGaps.h12,
                        Expanded(
                          child: Text(
                            correctOptionText.isNotEmpty
                                ? '${question.correctAnswer}. $correctOptionText'
                                : question.correctAnswer,
                            textAlign: TextAlign.end,
                            style: context.textStyles.nav.copyWith(
                              fontWeight: FontWeight.w600,
                              color: colors.ratingEasyInk,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            if (question.explanation.isNotEmpty) ...[
              AppGaps.v10,
              Container(
                width: double.infinity,
                padding: const EdgeInsets.only(left: AppSpacing.smPlus),
                decoration: BoxDecoration(
                  border: Border(
                    left: BorderSide(
                      color: theme.colorScheme.primary,
                      width: AppDimensions.borderSelected,
                    ),
                  ),
                ),
                child: ExamRichText(
                  content: l10n.explanationPrefix(question.explanation),
                  style: context.textStyles.nav.copyWith(
                    fontWeight: FontWeight.w400,
                    height: AppTypography.lineHeightBody,
                    color: theme.colorScheme.mutedForeground,
                  ),
                ),
              ),
            ],
            if (!isCorrect && onSaveToFlashcard != null) ...[
              AppGaps.v10,
              Align(
                alignment: Alignment.centerRight,
                child: OutlineButton(
                  size: ButtonSize.small,
                  onPressed: onSaveToFlashcard,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(LucideIcons.bookmarkPlus, size: AppIconSize.xs),
                      AppGaps.h6,
                      Text(l10n.examSaveToFlashcard),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _findOptionText(String? optionId) {
    if (optionId == null || optionId.trim().isEmpty) return '';
    final key = optionId.trim().toUpperCase();
    for (final opt in question.options) {
      if (opt.id.trim().toUpperCase() == key) {
        return opt.text;
      }
    }
    return '';
  }
}
