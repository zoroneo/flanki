import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart';

import '../../../core/extensions/responsive_extensions.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/flanki_status_pill.dart';
import '../models/exam_models.dart';
import '../providers/exam_session_notifier.dart';
import 'widgets/exam_audio_player_bar.dart';
import 'widgets/exam_question_cards.dart';
import 'widgets/exam_question_palette.dart';
import 'widgets/exam_questions_sheet.dart';
import 'widgets/exam_section_header.dart';
import 'widgets/exam_taking_dialogs.dart';
import 'widgets/exam_taking_toolbar.dart';
import 'widgets/exam_time_progress_bar.dart';
import 'widgets/exam_timer_badge.dart';

class ExamTakingScreen extends HookConsumerWidget {
  final String examId;
  final List<ExamQuestionModel>? drillQuestions;

  const ExamTakingScreen({
    super.key,
    required this.examId,
    this.drillQuestions,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final notifier = ref.read(examSessionProvider.notifier);

    useEffect(() {
      Future.microtask(() {
        if (drillQuestions != null) {
          notifier.initWrongNotebookDrill(drillQuestions!);
        } else {
          notifier.initSession(examId);
        }
      });
      return null;
    }, [examId, drillQuestions]);

    final question = ref.watch(
      examSessionProvider.select((s) => s.currentQuestion),
    );

    // When exam finishes, navigate to result screen
    ref.listen<ExamSessionState>(examSessionProvider, (prev, next) {
      if (next.isFinished && next.submission != null) {
        context.pushReplacement(
          '/exams/$examId/result',
          extra: next.isDrillMode
              ? (submission: next.submission!, questions: next.questions)
              : null,
        );
      }
    });

    final isLoading = ref.watch(examSessionProvider.select((s) => s.isLoading));
    final error = ref.watch(examSessionProvider.select((s) => s.error));

    if (isLoading) {
      return const Scaffold(child: Center(child: CircularProgressIndicator()));
    }

    if (error != null) {
      final localizedErr = ref.watch(
        examSessionProvider.select((s) => s.getLocalizedError(l10n)),
      );
      return Scaffold(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                RadixIcons.exclamationTriangle,
                size: AppIconSize.hero,
              ),
              AppGaps.v12,
              Text(localizedErr ?? error),
              AppGaps.v16,
              PrimaryButton(
                onPressed: () => context.pop(),
                child: Text(l10n.backButton),
              ),
            ],
          ),
        ),
      );
    }

    if (question == null) {
      return Scaffold(child: Center(child: Text(l10n.examNoQuestions)));
    }

    final paperTitle = ref.watch(
      examSessionProvider.select((s) => s.paper?.title),
    );
    final selectedAnswer = ref.watch(
      examSessionProvider.select((s) => s.selectedAnswers[question.id]),
    );
    final currentIndex = ref.watch(
      examSessionProvider.select((s) => s.currentIndex),
    );
    final questionsLength = ref.watch(
      examSessionProvider.select((s) => s.questions.length),
    );
    final answeredCount = ref.watch(
      examSessionProvider.select((s) => s.answeredCount),
    );
    final isFlagged = ref.watch(
      examSessionProvider.select(
        (s) => s.flaggedQuestionIds.contains(question.id),
      ),
    );
    final sectionTitle = ref.watch(
      examSessionProvider.select((s) {
        final sec = s.sections.firstWhere(
          (sec) => sec.id == question.sectionId,
          orElse: () => const ExamSectionModel(id: '', examId: '', title: ''),
        );
        return sec.title;
      }),
    );

    void triggerConfirmSubmit() => ExamTakingDialogs.showConfirmSubmit(
      context: context,
      state: ref.read(examSessionProvider),
      notifier: notifier,
    );

    final isDesktop = context.isDesktop;

    final questionStage = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (question.audioUrl != null && question.audioUrl!.isNotEmpty)
          Padding(
            padding: EdgeInsets.fromLTRB(
              isDesktop ? AppSpacing.none : AppSpacing.pageMobile,
              AppSpacing.smPlus,
              isDesktop ? AppSpacing.none : AppSpacing.pageMobile,
              AppSpacing.xs,
            ),
            child: ExamAudioPlayerBar(audioUrl: question.audioUrl!),
          ),
        Expanded(
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(
              horizontal: isDesktop ? AppSpacing.none : AppSpacing.pageMobile,
              vertical: AppSpacing.smPlus,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ExamSectionHeader(
                  paperTitle: paperTitle,
                  sectionTitle: sectionTitle,
                  currentIndex: currentIndex,
                  totalQuestions: questionsLength,
                ),
                AppGaps.v12,
                if (question.contextPassage != null &&
                    question.contextPassage!.isNotEmpty) ...[
                  ExamPassageCard(passage: question.contextPassage!),
                  AppGaps.v12,
                ],
                ExamQuestionPromptCard(
                  question: question,
                  isFlagged: isFlagged,
                  onToggleBookmark: () => notifier.toggleFlag(question.id),
                ),
                AppGaps.v16,
                if (question.options.isEmpty)
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.xl),
                      child: Text(
                        l10n.examNoQuestions,
                        style: theme.typography.small.copyWith(
                          color: theme.colorScheme.mutedForeground,
                        ),
                      ),
                    ),
                  )
                else
                  ...question.options.map((opt) {
                    final isSelected = selectedAnswer == opt.id;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.smPlus),
                      child: ExamOptionCard(
                        opt: opt,
                        isSelected: isSelected,
                        onTap: () => notifier.selectAnswer(question.id, opt.id),
                      ),
                    );
                  }),
              ],
            ),
          ),
        ),
        ExamTakingToolbar(
          isFirst: currentIndex == 0,
          isLast: currentIndex == questionsLength - 1,
          answeredCount: answeredCount,
          totalQuestions: questionsLength,
          onPrev: () => notifier.prevQuestion(),
          onNext: () => notifier.nextQuestion(),
          onSubmit: triggerConfirmSubmit,
          onOpenSheet: () => ExamQuestionsSheet.show(
            context: context,
            state: ref.read(examSessionProvider),
            notifier: notifier,
            theme: theme,
          ),
        ),
      ],
    );

    return Scaffold(
      headers: [
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppBar(
              child: SizedBox(
                height: AppDimensions.touchTargetMin,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          minWidth: AppDimensions.touchTargetMin,
                          minHeight: AppDimensions.touchTargetMin,
                        ),
                        child: IconButton.ghost(
                          icon: const Icon(
                            LucideIcons.x,
                            size: AppIconSize.md,
                          ),
                          onPressed: () =>
                              ExamTakingDialogs.showConfirmExit(context),
                        ),
                      ),
                    ),
                    Align(
                      alignment: Alignment.center,
                      child: drillQuestions != null
                          ? FlankiStatusPill(label: l10n.wrongNotebook)
                          : const ExamTimerBadge(),
                    ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: OutlineButton(
                        size: ButtonSize.small,
                        onPressed: triggerConfirmSubmit,
                        child: Text(
                          l10n.submitExam,
                          style: context.textStyles.nav,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const ExamTimeProgressBar(),
          ],
        ),
      ],
      child: SafeArea(
        top: false,
        child: isDesktop
            ? Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: AppDimensions.wideContentMaxWidth,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.pageDesktop,
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(child: questionStage),
                        AppGaps.h24,
                        SizedBox(
                          width: AppDimensions.grammarTocSidebarWidth,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              vertical: AppSpacing.md,
                            ),
                            child: ExamDesktopPaletteSidebar(
                              notifier: notifier,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              )
            : questionStage,
      ),
    );
  }
}
