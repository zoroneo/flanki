import 'dart:async';

import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:responsive_builder/responsive_builder.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart';

import '../../../core/services/exam_media_helper.dart';
import '../../../core/theme/app_tokens.dart';
import '../data/grammar_repository.dart';
import '../data/grammar_service.dart';
import '../models/grammar_models.dart';
import '../providers/grammar_session_notifier.dart';
import 'widgets/grammar_exit_dialog.dart';
import 'widgets/grammar_practice_header.dart';
import 'widgets/grammar_practice_layouts.dart';
import 'widgets/session_summary_dialog.dart';

class GrammarPracticeScreen extends ConsumerStatefulWidget {
  final String unitId;
  final GrammarPracticeMode mode;
  final String? lessonId;

  const GrammarPracticeScreen({
    super.key,
    required this.unitId,
    this.mode = GrammarPracticeMode.unit,
    this.lessonId,
  });

  @override
  ConsumerState<GrammarPracticeScreen> createState() =>
      _GrammarPracticeScreenState();
}

class _GrammarPracticeScreenState extends ConsumerState<GrammarPracticeScreen> {
  bool _initialized = false;
  bool _ready = false;
  bool _loadFailed = false;
  DraggableScrollableController _sheetController =
      DraggableScrollableController();
  String? _lastExerciseId;

  @override
  void dispose() {
    _sheetController.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _initialized = true;
      _setupSession();
    }
  }

  Future<void> _setupSession() async {
    final notifier = ref.read(grammarSessionNotifierProvider.notifier);
    final repo = ref.read(grammarRepositoryProvider);
    final grammarService = ref.read(grammarServiceProvider);

    if (widget.mode == GrammarPracticeMode.ghost ||
        widget.mode == GrammarPracticeMode.due) {
      await repo.init();
      final isGhostMode = widget.mode == GrammarPracticeMode.ghost;
      final targets = isGhostMode ? repo.getAllGhosts() : repo.getAllDue();
      final allUnits = await grammarService.loadAllUnits();
      final unitById = {for (final u in allUnits) u.unitId: u};
      final items = <({String unitId, GrammarExercise exercise})>[];
      for (final entry in targets) {
        final u = unitById[entry.unitId];
        if (u == null) continue;
        final ex = u.exercises.cast<GrammarExercise?>().firstWhere(
          (e) => e?.id == entry.exerciseId,
          orElse: () => null,
        );
        if (ex != null) {
          items.add((unitId: u.unitId, exercise: ex));
        }
      }
      if (items.isNotEmpty) {
        notifier.startCrossUnitSession(items, isGhostChallenge: isGhostMode);
        _prefetchUnitMedia(items.map((e) => e.exercise));
      } else {
        if (mounted) {
          setState(() => _loadFailed = true);
          return;
        }
      }
      if (mounted) setState(() => _ready = true);
    } else if (widget.lessonId != null && widget.lessonId!.isNotEmpty) {
      try {
        final unit = await grammarService.getUnit(widget.unitId);
        final lesson = unit?.microLessons.cast<GrammarMicroLesson?>().firstWhere(
          (ml) => ml?.id == widget.lessonId,
          orElse: () => null,
        );
        if (unit != null && lesson != null && mounted) {
          notifier.startMicroLessonSession(unit, lesson);
          _prefetchUnitMedia(unit.exercisesForLesson(lesson));
          setState(() => _ready = true);
        } else if (mounted) {
          setState(() => _loadFailed = true);
        }
      } catch (_) {
        if (mounted) setState(() => _loadFailed = true);
      }
    } else {
      final session = ref.read(grammarSessionNotifierProvider);
      if (session.unit?.unitId != widget.unitId ||
          session.activeMicroLesson != null ||
          session.isFinished) {
        try {
          final unit = await grammarService.getUnit(widget.unitId);
          if (unit != null && mounted) {
            notifier.startUnitSession(unit);
            _prefetchUnitMedia(unit.exercises);
            setState(() => _ready = true);
          } else if (mounted) {
            setState(() => _loadFailed = true);
          }
        } catch (_) {
          if (mounted) setState(() => _loadFailed = true);
        }
      } else {
        _prefetchUnitMedia(session.exercises);
        if (mounted) setState(() => _ready = true);
      }
    }
  }

  void _prefetchUnitMedia(Iterable<GrammarExercise> exercises) {
    final keys = <String>[
      for (final ex in exercises) ...[
        if (ex.audioUrl != null) ex.audioUrl!,
        if (ex.imageUrl != null) ex.imageUrl!,
      ],
    ];
    if (keys.isNotEmpty) {
      unawaited(ExamMediaHelper.cacheMediaKeys(keys));
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    if (_loadFailed) {
      return Scaffold(
        headers: [
          AppBar(
            leading: [
              IconButton.ghost(
                icon: const Icon(LucideIcons.x, size: AppIconSize.md),
                onPressed: () => context.pop(),
              ),
            ],
            title: Text(l10n.grammarPracticeScreenTitle),
          ),
        ],
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(l10n.grammarUnitNotFound),
              AppGaps.v16,
              Button.outline(
                onPressed: () => context.pop(),
                child: Text(l10n.backButton),
              ),
            ],
          ),
        ),
      );
    }

    if (!_ready) {
      return Scaffold(
        headers: [
          AppBar(
            leading: [
              IconButton.ghost(
                icon: const Icon(LucideIcons.x, size: AppIconSize.md),
                onPressed: () => context.pop(),
              ),
            ],
            title: Text(
              l10n.grammarPracticeScreenTitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.typography.base.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
        child: const Center(child: CircularProgressIndicator()),
      );
    }

    final notifier = ref.read(grammarSessionNotifierProvider.notifier);
    final isFinished = ref.watch(
      grammarSessionNotifierProvider.select((s) => s.isFinished),
    );

    if (isFinished) {
      final summary = ref.watch(
        grammarSessionNotifierProvider.select(
          (s) => (
            totalQuestions: s.totalQuestions,
            correctCount: s.correctCount,
            ghostCount: s.ghostChallengeQueue.length,
            isGhostChallenge: s.isGhostChallenge,
            unit: s.unit,
            activeMicroLesson: s.activeMicroLesson,
          ),
        ),
      );
      GrammarMicroLesson? nextLesson;
      if (summary.unit != null && summary.activeMicroLesson != null) {
        final lessons = summary.unit!.microLessons;
        final idx = lessons.indexWhere(
          (ml) => ml.id == summary.activeMicroLesson!.id,
        );
        if (idx >= 0 && idx + 1 < lessons.length) {
          nextLesson = lessons[idx + 1];
        }
      }
      return Scaffold(
        headers: [
          AppBar(
            title: Text(
              l10n.grammarPracticeSummaryTitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.typography.base.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            trailing: [
              IconButton.ghost(
                icon: const Icon(LucideIcons.x, size: AppIconSize.md),
                onPressed: () => context.pop(),
              ),
            ],
          ),
        ],
        child: SessionSummaryDialog(
          totalQuestions: summary.totalQuestions,
          correctCount: summary.correctCount,
          ghostCount: summary.ghostCount,
          isGhostChallenge: summary.isGhostChallenge,
          nextLessonTitle: nextLesson?.title,
          onNextLesson: (nextLesson != null && summary.unit != null)
              ? () => notifier.startMicroLessonSession(
                  summary.unit!,
                  nextLesson!,
                )
              : null,
          onStartGhostChallenge: () => notifier.startGhostChallenge(),
          onReturnCatalog: () => context.pop(),
          onRestart: () => notifier.restartSession(),
        ),
      );
    }

    final currentExercise = ref.watch(
      grammarSessionNotifierProvider.select((s) => s.currentExercise),
    );
    if (currentExercise?.id != _lastExerciseId) {
      _lastExerciseId = currentExercise?.id;
      _sheetController.dispose();
      _sheetController = DraggableScrollableController();
    }
    final isSubmitted = ref.watch(
      grammarSessionNotifierProvider.select((s) => s.isSubmitted),
    );
    final isCurrentCorrect = ref.watch(
      grammarSessionNotifierProvider.select((s) => s.isCurrentCorrect),
    );
    final isLastQuestion = ref.watch(
      grammarSessionNotifierProvider.select((s) => s.isLastQuestion),
    );
    final isGhostChallenge = ref.watch(
      grammarSessionNotifierProvider.select((s) => s.isGhostChallenge),
    );
    final isRetryRound = ref.watch(
      grammarSessionNotifierProvider.select((s) => s.isRetryRound),
    );
    final activeMicroLesson = ref.watch(
      grammarSessionNotifierProvider.select((s) => s.activeMicroLesson),
    );
    final unitTitle = ref.watch(
      grammarSessionNotifierProvider.select((s) => s.unit?.title),
    );
    final progressFraction = ref.watch(
      grammarSessionNotifierProvider.select((s) => s.progressFraction),
    );
    final selectedAnswer = ref.watch(
      grammarSessionNotifierProvider.select((s) => s.selectedAnswer),
    );
    final questionIndices = ref.watch(
      grammarSessionNotifierProvider.select(
        (s) => (s.currentIndex, s.totalQuestions),
      ),
    );

    final digitKeys = [
      LogicalKeyboardKey.digit1,
      LogicalKeyboardKey.digit2,
      LogicalKeyboardKey.digit3,
      LogicalKeyboardKey.digit4,
    ];
    final shortcuts = <ShortcutActivator, VoidCallback>{
      const SingleActivator(LogicalKeyboardKey.escape): () =>
          GrammarExitDialog.show(context),
      if (isSubmitted) ...{
        const SingleActivator(LogicalKeyboardKey.enter): () =>
            notifier.nextQuestion(),
        const SingleActivator(LogicalKeyboardKey.space): () =>
            notifier.nextQuestion(),
      } else if (currentExercise != null &&
          currentExercise.type != GrammarExerciseType.cloze) ...{
        for (
          int i = 0;
          i < currentExercise.options.length && i < digitKeys.length;
          i++
        )
          SingleActivator(digitKeys[i]): () {
            notifier.selectAnswer(currentExercise.options[i]);
            notifier.submitAnswer();
          },
      },
    };

    final headerTitle = isGhostChallenge
        ? l10n.grammarGhostReviewScreenTitle
        : (unitTitle != null
              ? unitTitle.replaceFirst(
                  RegExp(r'^Unit\s+(\d+)\s*:\s*'),
                  r'Unit $1 · ',
                )
              : l10n.grammarPracticeScreenTitle);

    return CallbackShortcuts(
      bindings: shortcuts,
      child: Focus(
        autofocus: true,
        child: ResponsiveBuilder(
          builder: (context, sizingInfo) {
            final isMobile =
                sizingInfo.deviceScreenType == DeviceScreenType.mobile;

            return Scaffold(
              headers: [
                GrammarPracticeHeader(
                  isMobile: isMobile,
                  headerTitle: headerTitle,
                  isGhostChallenge: isGhostChallenge,
                  currentIndex: questionIndices.$1,
                  totalQuestions: questionIndices.$2,
                ),
              ],
              child: Column(
                children: [
                  if (activeMicroLesson != null)
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: isMobile ? AppSpacing.md : AppSpacing.xl,
                        vertical: AppSpacing.xs,
                      ),
                      decoration: BoxDecoration(
                        color: context.colors.surfaceSubtle,
                        border: Border(
                          bottom: BorderSide(
                            color: context.colors.borderHairline,
                            width: AppDimensions.hairline,
                          ),
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              isRetryRound
                                  ? l10n.grammarMicroLessonRetryBanner
                                  : activeMicroLesson.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: context.textStyles.xSmallSemiBold.copyWith(
                                color: isRetryRound
                                    ? context.colors.ratingAgainInk
                                    : theme.colorScheme.mutedForeground,
                              ),
                            ),
                          ),
                          AppGaps.h8,
                          GhostButton(
                            size: ButtonSize.xSmall,
                            onPressed: () => notifier.skipMicroLesson(),
                            child: Text(l10n.grammarMicroLessonSkipCta),
                          ),
                        ],
                      ),
                    ),
                  Expanded(
                    child: isMobile
                        ? GrammarPracticeMobileLayout(
                            progressFraction: progressFraction,
                            currentExercise: currentExercise,
                            isSubmitted: isSubmitted,
                            isCurrentCorrect: isCurrentCorrect,
                            isLastQuestion: isLastQuestion,
                            currentIndex: questionIndices.$1,
                            totalQuestions: questionIndices.$2,
                            selectedAnswer: selectedAnswer,
                            notifier: notifier,
                            sheetController: _sheetController,
                          )
                        : GrammarPracticeDesktopLayout(
                            progressFraction: progressFraction,
                            currentExercise: currentExercise,
                            isSubmitted: isSubmitted,
                            isCurrentCorrect: isCurrentCorrect,
                            isLastQuestion: isLastQuestion,
                            currentIndex: questionIndices.$1,
                            totalQuestions: questionIndices.$2,
                            selectedAnswer: selectedAnswer,
                            notifier: notifier,
                          ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
