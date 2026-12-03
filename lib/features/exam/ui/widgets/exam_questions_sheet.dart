import 'package:material_ui/material_ui.dart' as m;
import 'package:shadcn_flutter/shadcn_flutter.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/adaptive_modal.dart';
import '../../providers/exam_session_notifier.dart';
import 'exam_question_palette.dart';

class ExamQuestionsSheet {
  const ExamQuestionsSheet._();

  static void show({
    required BuildContext context,
    required ExamSessionState state,
    required ExamSessionNotifier notifier,
    required ThemeData theme,
  }) {
    final l10n = context.l10n;
    final maxModalHeight = m.MediaQuery.sizeOf(context).height * 0.72;

    AdaptiveModal.show(
      context: context,
      useRootNavigator: true,
      builder: (ctx, isDesktop) {
        return AdaptiveModalFrame(
          isDesktop: isDesktop,
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.sm,
            AppSpacing.lg,
            AppSpacing.xl,
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(maxHeight: maxModalHeight),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.questionListTitle,
                            style: theme.typography.base.copyWith(
                              color: theme.colorScheme.foreground,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            l10n.examAnsweredProgress(
                              state.answeredCount,
                              state.questions.length,
                            ),
                            style: theme.typography.xSmall.copyWith(
                              color: theme.colorScheme.mutedForeground,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton.ghost(
                      size: ButtonSize.small,
                      density: ButtonDensity.compact,
                      icon: const Icon(RadixIcons.cross1, size: AppIconSize.sm),
                      onPressed: () => Navigator.pop(ctx),
                    ),
                  ],
                ),
                AppGaps.v12,
                Flexible(
                  child: ExamQuestionPalette(
                    state: state,
                    onSelectQuestion: (idx) {
                      notifier.jumpTo(idx);
                      Navigator.pop(ctx);
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
