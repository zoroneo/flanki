import 'package:go_router/go_router.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../router/app_router.dart';
import '../../models/exam_models.dart';
import 'exam_score_summary_card.dart';

/// Score summary card paired with Wrong Notebook and Retake action buttons.
class ExamResultSummaryColumn extends StatelessWidget {
  final ExamSubmissionModel sub;
  final ExamPaperModel paper;
  final List<ExamSectionModel> sections;
  final List<ExamQuestionModel> questions;
  final String examId;
  final AppLocalizations l10n;
  final bool isDesktop;
  final int wrongCount;

  const ExamResultSummaryColumn({
    super.key,
    required this.sub,
    required this.paper,
    required this.sections,
    required this.questions,
    required this.examId,
    required this.l10n,
    this.isDesktop = false,
    this.wrongCount = 0,
  });

  @override
  Widget build(BuildContext context) {
    final wrongNotebookLabel = isDesktop && wrongCount > 0
        ? '${l10n.wrongNotebook} ($wrongCount)'
        : l10n.wrongNotebook;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ExamScoreSummaryCard(
          submission: sub,
          paper: paper,
          l10n: l10n,
          sections: sections,
          questions: questions,
          isDesktop: isDesktop,
        ),
        AppGaps.v12,
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: OutlineButton(
                  alignment: Alignment.center,
                  onPressed: () => context.push(AppRoutes.wrongNotebook),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        isDesktop
                            ? LucideIcons.filePenLine
                            : RadixIcons.bookmark,
                        size: AppIconSize.xsPlus,
                      ),
                      AppGaps.h8,
                      Flexible(
                        child: Text(
                          wrongNotebookLabel,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              AppGaps.h12,
              Expanded(
                child: PrimaryButton(
                  alignment: Alignment.center,
                  onPressed: () {
                    if (paper.id == 'wrong_notebook_drill') {
                      context.pop();
                    } else {
                      context.pushReplacement('/exams/$examId/taking');
                    }
                  },
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        isDesktop ? LucideIcons.rotateCw : RadixIcons.reload,
                        size: AppIconSize.xsPlus,
                      ),
                      AppGaps.h8,
                      Flexible(
                        child: Text(
                          paper.id == 'wrong_notebook_drill'
                              ? l10n.backButton
                              : l10n.retakeExam,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
