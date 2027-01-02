import 'package:flutter/services.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart';

import '../../../core/extensions/responsive_extensions.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/flanki_desktop_header.dart';
import '../../../core/widgets/flanki_hairline_card.dart';
import '../../../router/app_router.dart';
import '../data/exam_repository.dart';
import '../models/exam_models.dart';
import 'widgets/exam_question_result_card.dart';
import 'widgets/exam_result_filter_bar.dart';
import 'widgets/exam_result_summary_column.dart';
import 'widgets/save_wrong_to_flashcard_dialog.dart';

class ExamResultScreen extends HookConsumerWidget {
  final String examId;
  final ({ExamSubmissionModel submission, List<ExamQuestionModel> questions})?
  drillResult;

  const ExamResultScreen({super.key, required this.examId, this.drillResult});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final repository = ref.watch(examRepositoryProvider);

    final isLoading = useState(true);
    final paper = useState<ExamPaperModel?>(null);
    final submission = useState<ExamSubmissionModel?>(null);
    final sections = useState<List<ExamSectionModel>>([]);
    final questions = useState<List<ExamQuestionModel>>([]);
    final statusFilter = useState(ExamResultStatusFilter.wrong);
    final selectedSectionId = useState<String?>(null);
    final reviewScrollController = useScrollController();

    useEffect(() {
      if (reviewScrollController.hasClients) {
        reviewScrollController.jumpTo(0);
      }
      return null;
    }, [statusFilter.value, selectedSectionId.value]);

    useEffect(() {
      Future.microtask(() async {
        final drill = drillResult;
        if (drill != null) {
          submission.value = drill.submission;
          questions.value = drill.questions;
          paper.value = ExamPaperModel(
            id: examId,
            title: l10n.wrongNotebook,
            totalQuestions: drill.questions.length,
            createdAt: drill.submission.submittedAt,
            updatedAt: drill.submission.submittedAt,
          );
          if (!drill.questions.any((q) {
            final ans = drill.submission.answers[q.id];
            return ans != null &&
                ans.trim().isNotEmpty &&
                ans.trim().toUpperCase() !=
                    q.correctAnswer.trim().toUpperCase();
          })) {
            statusFilter.value = ExamResultStatusFilter.all;
          }
          isLoading.value = false;
          return;
        }

        final results = await Future.wait([
          repository.getExamPaper(examId),
          repository.getSubmissions(examId),
          repository.getExamSections(examId),
          repository.getExamQuestions(examId),
        ]);

        paper.value = results[0] as ExamPaperModel?;
        final subs = results[1] as List<ExamSubmissionModel>;
        if (subs.isNotEmpty) {
          submission.value = subs.first;
        }
        sections.value = results[2] as List<ExamSectionModel>;
        final qs = results[3] as List<ExamQuestionModel>;
        questions.value = qs;

        if (subs.isNotEmpty &&
            !qs.any((q) {
              final ans = subs.first.answers[q.id];
              return ans != null &&
                  ans.trim().isNotEmpty &&
                  ans.trim().toUpperCase() !=
                      q.correctAnswer.trim().toUpperCase();
            })) {
          statusFilter.value = ExamResultStatusFilter.all;
        }
        isLoading.value = false;
      });
      return null;
    }, [examId]);

    if (isLoading.value) {
      return const Scaffold(child: Center(child: CircularProgressIndicator()));
    }

    final sub = submission.value;
    final p = paper.value;
    if (sub == null || p == null) {
      return Scaffold(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(l10n.examResultNotFound),
              AppGaps.v16,
              PrimaryButton(
                onPressed: () => context.go(AppRoutes.exams),
                child: Text(l10n.backToCatalog),
              ),
            ],
          ),
        ),
      );
    }

    final sectionTitles = {for (final sec in sections.value) sec.id: sec.title};

    var wrongCount = 0;
    var correctCount = 0;
    var unansweredCount = 0;
    for (final q in questions.value) {
      final ans = sub.answers[q.id];
      if (ans == null || ans.trim().isEmpty) {
        unansweredCount++;
      } else if (ans.trim().toUpperCase() ==
          q.correctAnswer.trim().toUpperCase()) {
        correctCount++;
      } else {
        wrongCount++;
      }
    }

    final filteredQuestions = questions.value.where((q) {
      if (selectedSectionId.value != null &&
          q.sectionId != selectedSectionId.value) {
        return false;
      }
      final ans = sub.answers[q.id];
      final isBlank = ans == null || ans.trim().isEmpty;
      final isRight =
          !isBlank &&
          ans.trim().toUpperCase() == q.correctAnswer.trim().toUpperCase();
      return switch (statusFilter.value) {
        ExamResultStatusFilter.all => true,
        ExamResultStatusFilter.wrong => !isBlank && !isRight,
        ExamResultStatusFilter.correct => isRight,
        ExamResultStatusFilter.unanswered => isBlank,
      };
    }).toList();

    final isDesktop = context.isDesktop;

    final summaryBlock = ExamResultSummaryColumn(
      sub: sub,
      paper: p,
      sections: sections.value,
      questions: questions.value,
      examId: examId,
      l10n: l10n,
      isDesktop: isDesktop,
      wrongCount: wrongCount,
    );

    final filterBar = ExamResultFilterBar(
      totalCount: questions.value.length,
      wrongCount: wrongCount,
      correctCount: correctCount,
      unansweredCount: unansweredCount,
      filteredCount: filteredQuestions.length,
      selectedStatus: statusFilter.value,
      onStatusChanged: (f) => statusFilter.value = f,
      sections: sections.value,
      selectedSectionId: selectedSectionId.value,
      onSectionChanged: (s) => selectedSectionId.value = s,
    );

    final colors = context.colors;
    final submittedLocal = sub.submittedAt.toLocal();
    final timeStr =
        '${submittedLocal.day.toString().padLeft(2, '0')}/${submittedLocal.month.toString().padLeft(2, '0')} · ${submittedLocal.hour.toString().padLeft(2, '0')}:${submittedLocal.minute.toString().padLeft(2, '0')}';

    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.escape): () =>
            _handleBack(context),
      },
      child: Focus(
        autofocus: true,
        child: Scaffold(
          headers: [
            if (isDesktop)
              FlankiDesktopHeader(
                maxWidth: AppDimensions.wideCatalogMaxWidth,
                child: Row(
                  children: [
                    SizedBox(
                      height: AppDimensions.buttonHeightStandard,
                      child: GhostButton(
                        size: ButtonSize.small,
                        alignment: Alignment.center,
                        leading: const Icon(
                          LucideIcons.arrowLeft,
                          size: AppIconSize.md,
                        ),
                        onPressed: () => _handleBack(context),
                        child: Text(l10n.examBank),
                      ),
                    ),
                    AppGaps.h8,
                    Text('/', style: context.textStyles.smallMuted),
                    AppGaps.h8,
                    Expanded(
                      child: Text(
                        '${l10n.examResultTitle} · ${p.title}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.textStyles.bodySemiBold,
                      ),
                    ),
                    AppGaps.h16,
                    Text(
                      timeStr,
                      style: context.textStyles.xSmallMuted.copyWith(
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              )
            else
              Container(
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      color: colors.borderHairline,
                      width: AppDimensions.hairline,
                    ),
                  ),
                ),
                child: AppBar(
                  leading: [
                    ConstrainedBox(
                      constraints: const BoxConstraints(
                        minWidth: AppDimensions.touchTargetMin,
                        minHeight: AppDimensions.touchTargetMin,
                      ),
                      child: IconButton.ghost(
                        icon: const Icon(
                          LucideIcons.arrowLeft,
                          size: AppIconSize.md,
                        ),
                        onPressed: () => _handleBack(context),
                      ),
                    ),
                  ],
                  title: Text(
                    l10n.examResultTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.textStyles.largeBold,
                  ),
                  trailing: [
                    Text(
                      timeStr,
                      style: context.textStyles.xSmallMuted.copyWith(
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
          ],
          child: SafeArea(
            child: isDesktop
                ? Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        maxWidth: AppDimensions.wideCatalogMaxWidth,
                      ),
                      child: Padding(
                        padding: AppEdgeInsets.all24,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              flex: 4,
                              child: SingleChildScrollView(child: summaryBlock),
                            ),
                            AppGaps.h32,
                            Expanded(
                              flex: 8,
                              child: CustomScrollView(
                                controller: reviewScrollController,
                                slivers: [
                                  SliverToBoxAdapter(child: filterBar),
                                  const SliverToBoxAdapter(child: AppGaps.v12),
                                  _buildReviewSliver(
                                    filteredQuestions,
                                    sub,
                                    sectionTitles,
                                    l10n,
                                    theme,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  )
                : CustomScrollView(
                    slivers: [
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.md,
                          AppSpacing.md,
                          AppSpacing.md,
                          AppSpacing.none,
                        ),
                        sliver: SliverToBoxAdapter(child: summaryBlock),
                      ),
                      const SliverToBoxAdapter(child: AppGaps.v20),
                      SliverToBoxAdapter(
                        child: ExamResultFilterBar(
                          totalCount: questions.value.length,
                          wrongCount: wrongCount,
                          correctCount: correctCount,
                          unansweredCount: unansweredCount,
                          filteredCount: filteredQuestions.length,
                          selectedStatus: statusFilter.value,
                          onStatusChanged: (f) => statusFilter.value = f,
                          sections: sections.value,
                          selectedSectionId: selectedSectionId.value,
                          onSectionChanged: (s) => selectedSectionId.value = s,
                          horizontalPadding: AppSpacing.md,
                        ),
                      ),
                      const SliverToBoxAdapter(child: AppGaps.v12),
                      SliverPadding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                        ),
                        sliver: _buildReviewSliver(
                          filteredQuestions,
                          sub,
                          sectionTitles,
                          l10n,
                          theme,
                        ),
                      ),
                      const SliverPadding(
                        padding: EdgeInsets.only(bottom: AppSpacing.xl),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }

  void _handleBack(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.exams);
    }
  }

  Widget _buildReviewSliver(
    List<ExamQuestionModel> filtered,
    ExamSubmissionModel sub,
    Map<String, String> sectionTitles,
    AppLocalizations l10n,
    ThemeData theme,
  ) {
    if (filtered.isEmpty) {
      return SliverToBoxAdapter(
        child: FlankiHairlineCard(
          padding: AppEdgeInsets.all24,
          child: Center(
            child: Text(
              l10n.examFilterEmpty,
              style: theme.typography.small.copyWith(
                color: theme.colorScheme.mutedForeground,
              ),
            ),
          ),
        ),
      );
    }

    return SliverList.builder(
      itemCount: filtered.length,
      itemBuilder: (context, index) {
        final q = filtered[index];
        return ExamQuestionResultCard(
          key: ValueKey(q.id),
          question: q,
          userAnswer: sub.answers[q.id],
          l10n: l10n,
          sectionTitle: sectionTitles[q.sectionId],
          onSaveToFlashcard: () => SaveWrongToFlashcardDialog.show(
            context,
            question: q,
          ),
        );
      },
    );
  }
}
