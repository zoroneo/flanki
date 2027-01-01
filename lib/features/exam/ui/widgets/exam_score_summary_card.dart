import 'package:shadcn_flutter/shadcn_flutter.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/flanki_hairline_card.dart';
import '../../../../core/widgets/flanki_status_pill.dart';
import '../../data/toeic_score_calculator.dart';
import '../../models/exam_models.dart';

/// Unified Stitch score ledger card with pass/fail status pill, tabular
/// monospace score, 3-column KPI strip, and section breakdown.
class ExamScoreSummaryCard extends StatelessWidget {
  final ExamSubmissionModel submission;
  final ExamPaperModel paper;
  final AppLocalizations l10n;
  final List<ExamSectionModel> sections;
  final List<ExamQuestionModel> questions;
  final bool isDesktop;

  const ExamScoreSummaryCard({
    super.key,
    required this.submission,
    required this.paper,
    required this.l10n,
    this.sections = const [],
    this.questions = const [],
    this.isDesktop = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.colors;
    final isPassed = submission.isPassed;
    final mins = submission.durationSeconds ~/ ExamConstants.secondsPerMinute;
    final secs = submission.durationSeconds % ExamConstants.secondsPerMinute;
    final durationStr =
        '${mins.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
    final accuracy = submission.totalQuestions > 0
        ? ((submission.totalCorrect / submission.totalQuestions) * 100).round()
        : 0;
    final sectionStats = _computeSectionStats();
    final toeicBreakdown = paper.category == ExamCategory.toeic
        ? ToeicScoreCalculator.computeToeicBreakdown(
            questions,
            submission.answers,
          )
        : null;
    final headlineScore = toeicBreakdown != null
        ? l10n.examToeicTotalScore(toeicBreakdown.totalScaled)
        : '${submission.totalCorrect}/${submission.totalQuestions}';

    return FlankiHairlineCard(
      padding: isDesktop ? AppEdgeInsets.all20 : AppEdgeInsets.all16,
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
                  style: context.textStyles.xSmallSemiBold.copyWith(
                    color: theme.colorScheme.mutedForeground,
                  ),
                ),
              ),
              AppGaps.h8,
              FlankiStatusPill(
                label: isPassed ? l10n.examPassed : l10n.examFailed,
                tone: isPassed ? FlankiPillTone.success : FlankiPillTone.due,
                icon: isPassed ? LucideIcons.circleCheck : LucideIcons.circleX,
                borderRadius: AppRadius.borderFull,
                padding: AppEdgeInsets.h8v4,
                fontSize: AppTypography.sub,
              ),
            ],
          ),
          AppGaps.v12,
          Text(
            headlineScore,
            style: context.textStyles.display.copyWith(
              fontFamily: AppTypography.fontFamilyMono,
              fontWeight: FontWeight.w700,
              color: theme.colorScheme.foreground,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          if (toeicBreakdown != null) ...[
            AppGaps.v8,
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: [
                FlankiStatusPill(
                  label:
                      '${l10n.examListeningScoreLabel}: ${toeicBreakdown.listeningScaled}/495',
                  tone: FlankiPillTone.info,
                  borderRadius: AppRadius.borderFull,
                  padding: AppEdgeInsets.h8v4,
                  fontSize: AppTypography.sub,
                ),
                FlankiStatusPill(
                  label:
                      '${l10n.examReadingScoreLabel}: ${toeicBreakdown.readingScaled}/495',
                  tone: FlankiPillTone.brandSoft,
                  borderRadius: AppRadius.borderFull,
                  padding: AppEdgeInsets.h8v4,
                  fontSize: AppTypography.sub,
                ),
              ],
            ),
          ],
          AppGaps.v12,
          Container(
            padding: const EdgeInsets.only(top: AppSpacing.smPlus),
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(
                  color: colors.borderHairline,
                  width: AppDimensions.hairline,
                ),
              ),
            ),
            child: IntrinsicHeight(
              child: Row(
                children: [
                  Expanded(
                    child: _buildStatCell(
                      context,
                      label: l10n.correctCountStat,
                      value:
                          '${submission.totalCorrect}/${submission.totalQuestions}',
                    ),
                  ),
                  Container(
                    width: AppDimensions.hairline,
                    margin: AppEdgeInsets.h12,
                    color: colors.borderHairline,
                  ),
                  Expanded(
                    child: _buildStatCell(
                      context,
                      label: l10n.durationStat,
                      value: durationStr,
                    ),
                  ),
                  Container(
                    width: AppDimensions.hairline,
                    margin: AppEdgeInsets.h12,
                    color: colors.borderHairline,
                  ),
                  Expanded(
                    child: _buildStatCell(
                      context,
                      label: l10n.examAccuracyStat,
                      value: '$accuracy%',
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
                  top: BorderSide(
                    color: colors.borderHairline,
                    width: AppDimensions.hairline,
                  ),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    l10n.examSectionBreakdown,
                    style: context.textStyles.xSmallSemiBold.copyWith(
                      color: theme.colorScheme.mutedForeground,
                    ),
                  ),
                  AppGaps.v8,
                  for (int i = 0; i < sectionStats.length; i++) ...[
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            sectionStats[i].title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.textStyles.xSmallMuted,
                          ),
                        ),
                        AppGaps.h8,
                        Text(
                          '${sectionStats[i].correct}/${sectionStats[i].total}',
                          style: context.textStyles.monoMetric.copyWith(
                            fontWeight: FontWeight.w600,
                            color: theme.colorScheme.foreground,
                          ),
                        ),
                      ],
                    ),
                    if (i < sectionStats.length - 1) AppGaps.v6,
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildStatCell(
    BuildContext context, {
    required String label,
    required String value,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: context.textStyles.subMuted,
        ),
        AppGaps.v2,
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: context.textStyles.mediumBold.copyWith(
            fontFamily: AppTypography.fontFamilyMono,
            fontFeatures: const [FontFeature.tabularFigures()],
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
