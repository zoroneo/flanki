import 'package:shadcn_flutter/shadcn_flutter.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../exam/ui/widgets/exam_audio_player_bar.dart';
import '../../models/grammar_models.dart';
import '../../providers/grammar_session_notifier.dart';
import 'choice_question_widget.dart';
import 'cloze_question_widget.dart';
import 'error_id_question_widget.dart';

class GrammarPracticeQuestionContent extends StatelessWidget {
  final ThemeData theme;
  final AppLocalizations l10n;
  final int currentIndex;
  final int totalQuestions;
  final String? selectedAnswer;
  final bool isSubmitted;
  final bool? isCurrentCorrect;
  final GrammarSessionNotifier notifier;
  final GrammarExercise currentExercise;

  const GrammarPracticeQuestionContent({
    super.key,
    required this.theme,
    required this.l10n,
    required this.currentIndex,
    required this.totalQuestions,
    required this.selectedAnswer,
    required this.isSubmitted,
    required this.isCurrentCorrect,
    required this.notifier,
    required this.currentExercise,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Question counter & type badge
        Row(
          children: [
            Expanded(
              child: Text(
                l10n.grammarQuestionCounter(currentIndex + 1, totalQuestions),
                style: TextStyle(
                  fontSize: AppTypography.nav,
                  fontWeight: FontWeight.w600,
                  color: theme.colorScheme.mutedForeground,
                ),
              ),
            ),
            Container(
              padding: AppEdgeInsets.countBadge,
              decoration: BoxDecoration(
                color: colors.surfaceSubtle,
                borderRadius: AppRadius.borderSm,
              ),
              child: Text(
                currentExercise.type.getLocalizedLabel(l10n),
                style: context.textStyles.subBold,
              ),
            ),
          ],
        ),
        AppGaps.v10,

        if (currentExercise.audioUrl != null &&
            currentExercise.audioUrl!.trim().isNotEmpty) ...[
          ExamAudioPlayerBar(audioUrl: currentExercise.audioUrl!),
          AppGaps.v12,
        ],

        // Dynamic Question Formats
        if (currentExercise.type == GrammarExerciseType.choice ||
            currentExercise.type == GrammarExerciseType.listening)
          ChoiceQuestionWidget(
            exercise: currentExercise,
            selectedAnswer: selectedAnswer,
            isSubmitted: isSubmitted,
            onSelectAnswer: (ans) {
              notifier.selectAnswer(ans);
              notifier.submitAnswer();
            },
          )
        else if (currentExercise.type == GrammarExerciseType.errorId)
          ErrorIdQuestionWidget(
            exercise: currentExercise,
            selectedAnswer: selectedAnswer,
            isSubmitted: isSubmitted,
            onSelectAnswer: (ans) {
              notifier.selectAnswer(ans);
              notifier.submitAnswer();
            },
          )
        else if (currentExercise.type == GrammarExerciseType.cloze)
          ClozeQuestionWidget(
            exercise: currentExercise,
            selectedAnswer: selectedAnswer,
            isSubmitted: isSubmitted,
            isCorrect: isCurrentCorrect,
            onAnswerChanged: (ans) => notifier.selectAnswer(ans),
            onSubmit: () => notifier.submitAnswer(),
          ),
        AppGaps.v8,
      ],
    );
  }
}
