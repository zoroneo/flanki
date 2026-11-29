import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../models/exam_models.dart';
import 'exam_audio_player_bar.dart';
import 'exam_media_widgets.dart';

class ExamQuestionResultCard extends HookWidget {
  final ExamQuestionModel question;
  final String? userAnswer;
  final AppLocalizations l10n;
  final String? sectionTitle;

  const ExamQuestionResultCard({
    super.key,
    required this.question,
    required this.userAnswer,
    required this.l10n,
    this.sectionTitle,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final showAudio = useState(false);
    final userAns = userAnswer;
    final hasAnswered = userAns != null && userAns.trim().isNotEmpty;
    final isCorrect =
        hasAnswered &&
        userAns.trim().toUpperCase() ==
            question.correctAnswer.trim().toUpperCase();

    final hasAudio =
        question.audioUrl != null && question.audioUrl!.isNotEmpty;
    final userOptionText = _findOptionText(userAns);
    final correctOptionText = _findOptionText(question.correctAnswer);

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.smPlus),
      child: Card(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    sectionTitle != null && sectionTitle!.isNotEmpty
                        ? '${l10n.questionNumberPrefix(question.questionNumber)} · $sectionTitle'
                        : l10n.questionNumberPrefix(question.questionNumber),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.typography.xSmall.copyWith(
                      fontWeight: FontWeight.w600,
                      color: theme.colorScheme.mutedForeground,
                    ),
                  ),
                ),
                AppGaps.h8,
                if (hasAudio) ...[
                  OutlineButton(
                    size: ButtonSize.xSmall,
                    density: ButtonDensity.compact,
                    onPressed: () => showAudio.value = !showAudio.value,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(LucideIcons.volume2, size: AppIconSize.xs),
                        AppGaps.h4,
                        Text(
                          l10n.examReplayAudio,
                          style: theme.typography.xSmall.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  AppGaps.h8,
                ],
                _buildStatusBadge(
                  theme: theme,
                  context: context,
                  isCorrect: isCorrect,
                  hasAnswered: hasAnswered,
                ),
              ],
            ),
            if (hasAudio && showAudio.value) ...[
              AppGaps.v8,
              ExamAudioPlayerBar(audioUrl: question.audioUrl!),
            ],
            if (question.imageUrl != null && question.imageUrl!.isNotEmpty) ...[
              AppGaps.v8,
              ExamMediaImage(imageUrl: question.imageUrl!, maxHeight: 180),
            ],
            AppGaps.v8,
            ExamRichText(
              content: question.questionText,
              style: theme.typography.small.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            AppGaps.v12,
            Container(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
              decoration: BoxDecoration(
                border: Border.symmetric(
                  horizontal: BorderSide(color: theme.colorScheme.border),
                ),
              ),
              child: Column(
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.examUserPickLabel,
                        style: theme.typography.xSmall.copyWith(
                          color: theme.colorScheme.mutedForeground,
                        ),
                      ),
                      AppGaps.h12,
                      Expanded(
                        child: Text(
                          hasAnswered
                              ? '$userAns. $userOptionText'
                              : l10n.unansweredPlaceholder,
                          textAlign: TextAlign.end,
                          style: theme.typography.xSmall.copyWith(
                            fontWeight: FontWeight.w600,
                            color: isCorrect
                                ? context.colors.success
                                : context.colors.error,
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
                          style: theme.typography.xSmall.copyWith(
                            color: theme.colorScheme.mutedForeground,
                          ),
                        ),
                        AppGaps.h12,
                        Expanded(
                          child: Text(
                            '${question.correctAnswer}. $correctOptionText',
                            textAlign: TextAlign.end,
                            style: theme.typography.xSmall.copyWith(
                              fontWeight: FontWeight.w700,
                              color: context.colors.success,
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
                  style: theme.typography.xSmall.copyWith(
                    color: theme.colorScheme.mutedForeground,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildStatusBadge({
    required ThemeData theme,
    required BuildContext context,
    required bool isCorrect,
    required bool hasAnswered,
  }) {
    final Color color;
    final IconData icon;
    final String label;
    if (isCorrect) {
      color = context.colors.success;
      icon = RadixIcons.checkCircled;
      label = l10n.correctBadge;
    } else if (!hasAnswered) {
      color = theme.colorScheme.mutedForeground;
      icon = RadixIcons.minusCircled;
      label = l10n.examFilterUnanswered;
    } else {
      color = context.colors.error;
      icon = RadixIcons.crossCircled;
      label = l10n.incorrectBadge;
    }

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xxs,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: AppRadius.borderFull,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: AppIconSize.xs, color: color),
          AppGaps.h4,
          Text(
            label,
            style: theme.typography.xSmall.copyWith(
              color: color,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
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
