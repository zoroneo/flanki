import 'package:flutter/services.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart';

import '../../../core/extensions/responsive_extensions.dart';
import '../../../core/theme/app_tokens.dart';
import '../models/exam_models.dart';
import '../providers/exam_session_notifier.dart';
import '../providers/wrong_notebook_notifier.dart';
import 'widgets/exam_audio_player_bar.dart';
import 'widgets/exam_passage_split_view.dart';
import 'widgets/exam_question_cards.dart';
import 'widgets/exam_question_palette.dart';
import 'widgets/exam_questions_sheet.dart';
import 'widgets/exam_section_header.dart';
import 'widgets/exam_taking_dialogs.dart';
import 'widgets/exam_taking_header.dart';
import 'widgets/exam_taking_toolbar.dart';

class ExamTakingScreen extends HookConsumerWidget {
  final String examId;
  final List<ExamQuestionModel>? drillQuestions;
  final ExamLaunchConfig? launchConfig;

  const ExamTakingScreen({
    super.key,
    required this.examId,
    this.drillQuestions,
    this.launchConfig,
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
          notifier.initSession(examId, config: launchConfig);
        }
      });
      return null;
    }, [examId, drillQuestions, launchConfig]);

    final question = ref.watch(
      examSessionProvider.select((s) => s.currentQuestion),
    );

    // When exam finishes, navigate to result screen
    ref.listen<ExamSessionState>(examSessionProvider, (prev, next) {
      if (next.isFinished && next.submission != null) {
        if (next.isDrillMode) {
          ref.read(wrongNotebookProvider.notifier).loadNotebook();
        }
        final isPartial = next.selectedParts.isNotEmpty;
        context.pushReplacement(
          '/exams/$examId/result',
          extra: (next.isDrillMode || isPartial)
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
    final isPaused = ref.watch(examSessionProvider.select((s) => s.isPaused));
    final isPartPractice = ref.watch(
      examSessionProvider.select((s) => s.selectedParts.isNotEmpty),
    );
    final isDrillMode = drillQuestions != null;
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
    final stageScrollController = useScrollController();

    useEffect(() {
      if (stageScrollController.hasClients) {
        stageScrollController.jumpTo(0);
      }
      return null;
    }, [currentIndex]);

    final hasPassage =
        question.contextPassage != null &&
        question.contextPassage!.trim().isNotEmpty;
    final hPad = isDesktop ? AppSpacing.none : AppSpacing.pageMobile;
    final questionItems = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ExamSectionHeader(
          paperTitle: paperTitle,
          sectionTitle: sectionTitle,
          currentIndex: currentIndex,
          totalQuestions: questionsLength,
        ),
        AppGaps.v12,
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
    );

    final questionStage = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (question.audioUrl != null && question.audioUrl!.isNotEmpty)
          Padding(
            padding: EdgeInsets.fromLTRB(
              hPad,
              AppSpacing.smPlus,
              hPad,
              AppSpacing.xs,
            ),
            child: ExamAudioPlayerBar(
              audioUrl: question.audioUrl!,
              clipToRange: isDrillMode || isPartPractice,
              isRealExamMode: !isDrillMode && !isPartPractice,
              isExamPaused: isPaused,
            ),
          ),
        Expanded(
          child: hasPassage
              ? ExamPassageSplitView(
                  passage: question.contextPassage!,
                  questionBody: questionItems,
                  isDesktop: isDesktop,
                  questionKey: currentIndex,
                  passagePadding: EdgeInsets.symmetric(
                    horizontal: hPad,
                    vertical: AppSpacing.smPlus,
                  ),
                  questionPadding: EdgeInsets.symmetric(
                    horizontal: hPad,
                    vertical: AppSpacing.smPlus,
                  ),
                )
              : SingleChildScrollView(
                  controller: stageScrollController,
                  padding: EdgeInsets.symmetric(
                    horizontal: hPad,
                    vertical: AppSpacing.smPlus,
                  ),
                  child: questionItems,
                ),
        ),
        ExamTakingToolbar(
          isFirst: currentIndex == 0,
          isLast: currentIndex == questionsLength - 1,
          answeredCount: answeredCount,
          totalQuestions: questionsLength,
          isDesktop: isDesktop,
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

    final digitKeys = [
      LogicalKeyboardKey.digit1,
      LogicalKeyboardKey.digit2,
      LogicalKeyboardKey.digit3,
      LogicalKeyboardKey.digit4,
    ];
    final shortcuts = <ShortcutActivator, VoidCallback>{
      const SingleActivator(LogicalKeyboardKey.escape): () =>
          ExamTakingDialogs.showConfirmExit(context),
      const SingleActivator(LogicalKeyboardKey.keyF): () =>
          notifier.toggleFlag(question.id),
      const SingleActivator(LogicalKeyboardKey.arrowLeft): () {
        if (currentIndex > 0) notifier.prevQuestion();
      },
      const SingleActivator(LogicalKeyboardKey.arrowRight): () {
        if (currentIndex < questionsLength - 1) notifier.nextQuestion();
      },
      for (int i = 0; i < question.options.length && i < digitKeys.length; i++)
        SingleActivator(digitKeys[i]): () =>
            notifier.selectAnswer(question.id, question.options[i].id),
    };

    final headerSubtitle = [
      if (paperTitle != null && paperTitle.trim().isNotEmpty) paperTitle.trim(),
      if (sectionTitle.trim().isNotEmpty) sectionTitle.trim(),
    ].join(' · ');

    final isUntimed = ref.watch(examSessionProvider.select((s) => s.isUntimed));

    return CallbackShortcuts(
      bindings: shortcuts,
      child: Focus(
        autofocus: true,
        child: Scaffold(
          headers: [
            ExamTakingHeader(
              isDesktop: isDesktop,
              isDrill: drillQuestions != null,
              isPaused: isPaused,
              isUntimed: isUntimed,
              onTogglePause: () => notifier.togglePause(),
              headerSubtitle: headerSubtitle,
              isFlagged: isFlagged,
              onToggleFlag: () => notifier.toggleFlag(question.id),
              onSubmit: triggerConfirmSubmit,
            ),
          ],
          child: SafeArea(
            top: false,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (isPaused)
                  Container(
                    padding: AppEdgeInsets.h16v8,
                    color: context.colors.ratingHardSoft,
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            l10n.examPausedBanner,
                            style: context.textStyles.xSmallSemiBold.copyWith(
                              color: context.colors.ratingHardInk,
                            ),
                          ),
                        ),
                        AppGaps.h8,
                        PrimaryButton(
                          size: ButtonSize.xSmall,
                          onPressed: () => notifier.togglePause(),
                          child: Text(l10n.examResumeTooltip),
                        ),
                      ],
                    ),
                  ),
                Expanded(
                  child: isDesktop
                      ? Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(
                              maxWidth: AppDimensions.wideCatalogMaxWidth,
                            ),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.xl,
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Expanded(flex: 8, child: questionStage),
                                  AppGaps.h32,
                                  Expanded(
                                    flex: 4,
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
              ],
            ),
          ),
        ),
      ),
    );
  }
}
