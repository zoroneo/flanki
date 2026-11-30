import 'package:shadcn_flutter/shadcn_flutter.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../models/exam_models.dart';

class ExamScoreSummaryCard extends StatelessWidget {
  final ExamSubmissionModel submission;
  final ExamPaperModel paper;
  final AppLocalizations l10n;
  final List<ExamSectionModel> sections;
  final List<ExamQuestionModel> questions;

  const ExamScoreSummaryCard({
    super.key,
    required this.submission,
    required this.paper,
    required this.l10n,
    this.sections = const [],
    this.questions = const [],
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isPassed = submission.isPassed;
    final mins = submission.durationSeconds ~/ ExamConstants.secondsPerMinute;
    final secs = submission.durationSeconds % ExamConstants.secondsPerMinute;
    final durationStr =
        '${mins.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
    final accuracy = submission.totalQuestions > 0
        ? ((submission.totalCorrect / submission.totalQuestions) * 100).round()
        : 0;
    final sectionStats = _computeSectionStats();

    return Card(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  paper.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.typography.small.copyWith(
                    fontWeight: FontWeight.w600,
                    color: theme.colorScheme.mutedForeground,
                  ),
                ),
              ),
              AppGaps.h8,
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.smPlus,
                  vertical: AppSpacing.xxs,
                ),
                decoration: BoxDecoration(
                  color:
                      (isPassed ? context.colors.success : context.colors.error)
                          .withValues(alpha: 0.14),
                  borderRadius: AppRadius.borderFull,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      isPassed
                          ? RadixIcons.checkCircled
                          : RadixIcons.crossCircled,
                      size: AppIconSize.xs,
                      color: isPassed
                          ? context.colors.success
                          : context.colors.error,
                    ),
                    AppGaps.h4,
                    Text(
                      isPassed ? l10n.examPassed : l10n.examFailed,
                      style: theme.typography.xSmall.copyWith(
                        fontWeight: FontWeight.w700,
                        color: isPassed
                            ? context.colors.success
                            : context.colors.error,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          AppGaps.v12,
          Text(
            l10n.examScorePoints(submission.score),
            style: context.textStyles.display.copyWith(
              fontFamily: 'JetBrainsMono',
              color: theme.colorScheme.foreground,
            ),
          ),
          AppGaps.v12,
          Container(
            padding: const EdgeInsets.only(top: AppSpacing.smPlus),
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: theme.colorScheme.border)),
            ),
            child: IntrinsicHeight(
              child: Row(
                children: [
                  Expanded(
                    child: _buildStatCell(
                      label: l10n.correctCountStat,
                      value:
                          '${submission.totalCorrect}/${submission.totalQuestions}',
                      theme: theme,
                    ),
                  ),
                  VerticalDivider(
                    width: AppSpacing.md,
                    color: theme.colorScheme.border,
                  ),
                  Expanded(
                    child: _buildStatCell(
                      label: l10n.durationStat,
                      value: durationStr,
                      theme: theme,
                    ),
                  ),
                  VerticalDivider(
                    width: AppSpacing.md,
                    color: theme.colorScheme.border,
                  ),
                  Expanded(
                    child: _buildStatCell(
                      label: l10n.examAccuracyStat,
                      value: '$accuracy%',
                      theme: theme,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (sectionStats.isNotEmpty) ...[
            AppGaps.v12,
            Container(
              padding: const EdgeInsets.only(top: AppSpacing.smPlus),
              decoration: BoxDecoration(
                border: Border(
                  top: BorderSide(color: theme.colorScheme.border),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    l10n.examSectionBreakdown,
                    style: theme.typography.xSmall.copyWith(
                      fontWeight: FontWeight.w600,
                      color: theme.colorScheme.mutedForeground,
                    ),
                  ),
                  AppGaps.v8,
                  for (final stat in sectionStats)
                    Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              stat.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.typography.xSmall.copyWith(
                                color: theme.colorScheme.mutedForeground,
                              ),
                            ),
                          ),
                          AppGaps.h8,
                          Text(
                            '${stat.correct}/${stat.total}',
                            style: theme.typography.xSmall.copyWith(
                              fontFamily: 'JetBrainsMono',
                              fontWeight: FontWeight.w600,
                              color: theme.colorScheme.foreground,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildStatCell({
    required String label,
    required String value,
    required ThemeData theme,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.typography.xSmall.copyWith(
            color: theme.colorScheme.mutedForeground,
          ),
        ),
        AppGaps.v2,
        Text(
          value,
          style: theme.typography.base.copyWith(
            fontFamily: 'JetBrainsMono',
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  List<_SectionAccuracy> _computeSectionStats() {
    if (sections.isEmpty || questions.isEmpty) return const [];
    final stats = <_SectionAccuracy>[];
    for (final sec in sections) {
      final secQuestions = questions
          .where((q) => q.sectionId == sec.id)
          .toList();
      if (secQuestions.isEmpty) continue;
      var correct = 0;
      for (final q in secQuestions) {
        final ans = submission.answers[q.id];
        if (ans != null &&
            ans.trim().toUpperCase() == q.correctAnswer.trim().toUpperCase()) {
          correct++;
        }
      }
      stats.add(
        _SectionAccuracy(
          title: sec.title,
          correct: correct,
          total: secQuestions.length,
        ),
      );
    }
    return stats;
  }
}

class _SectionAccuracy {
  final String title;
  final int correct;
  final int total;

  const _SectionAccuracy({
    required this.title,
    required this.correct,
    required this.total,
  });
}
