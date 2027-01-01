import 'dart:async';

import '../../../core/logging/error_severity.dart';
import '../../../core/logging/error_logger.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/app_config.dart';
import '../data/exam_draft_service.dart';
import '../data/exam_repository.dart';
import '../data/toeic_score_calculator.dart';
import '../models/exam_launch_config.dart';
import '../models/exam_models.dart';
import '../models/exam_session_state.dart';

export '../models/exam_launch_config.dart';
export '../models/exam_session_state.dart';

final examDraftServiceProvider = Provider<ExamDraftService>(
  (ref) => ExamDraftService.instance,
);

final examSessionProvider =
    NotifierProvider.autoDispose<ExamSessionNotifier, ExamSessionState>(
      ExamSessionNotifier.new,
    );

class ExamSessionNotifier extends Notifier<ExamSessionState> {
  static const String errExamNotFound = 'ERR_EXAM_NOT_FOUND';
  static const String errExamLoadPrefix = 'ERR_EXAM_LOAD:';
  static const String errExamSubmitPrefix = 'ERR_EXAM_SUBMIT:';

  late final ExamRepository _repository;
  late final ExamDraftService _draftService;
  Timer? _timer;

  @override
  ExamSessionState build() {
    _repository = ref.watch(examRepositoryProvider);
    _draftService = ref.watch(examDraftServiceProvider);
    ref.onDispose(() {
      _timer?.cancel();
    });
    return const ExamSessionState();
  }

  Future<void> initSession(String examId, {ExamLaunchConfig? config}) async {
    _timer?.cancel();
    state = state.copyWith(isLoading: true, error: null, isPaused: false);

    try {
      final paper = await _repository.getExamPaper(examId);
      if (!ref.mounted) return;
      if (paper == null) {
        state = state.copyWith(isLoading: false, error: errExamNotFound);
        return;
      }

      var sections = await _repository.getExamSections(examId);
      var allQuestions = await _repository.getExamQuestions(examId);
      if (!ref.mounted) return;

      // If paper is not downloaded locally yet, perform sparse download
      if (allQuestions.isEmpty) {
        await _repository.downloadExamOffline(examId);
        sections = await _repository.getExamSections(examId);
        allQuestions = await _repository.getExamQuestions(examId);
        if (!ref.mounted) return;
      }

      if (config?.resumeDraft == true) {
        final draft = await _draftService.loadDraft(examId);
        if (!ref.mounted) return;
        if (draft != null) {
          final filtered = ToeicScoreCalculator.filterQuestionsByParts(
            allQuestions,
            draft.selectedParts,
          );
          final safeQuestions = filtered.isNotEmpty ? filtered : allQuestions;
          final safeIdx = draft.currentIndex.clamp(0, safeQuestions.length - 1);
          state = state.copyWith(
            isLoading: false,
            paper: paper,
            sections: sections,
            questions: safeQuestions,
            selectedParts: draft.selectedParts,
            currentIndex: safeIdx,
            selectedAnswers: Map<String, String>.from(draft.selectedAnswers),
            flaggedQuestionIds: Set<String>.from(draft.flaggedQuestionIds),
            remainingSeconds: draft.remainingSeconds,
            totalDurationSeconds: draft.totalDurationSeconds,
            isUntimed: draft.isUntimed,
            isPaused: false,
            isFinished: false,
            isSubmitting: false,
            isDrillMode: false,
            submission: null,
            wrongQuestions: const [],
          );
          if (!draft.isUntimed && draft.remainingSeconds > 0) {
            _startTimer();
          }
          return;
        }
      }

      final selectedParts = List<int>.from(config?.selectedParts ?? const []);
      final questions = ToeicScoreCalculator.filterQuestionsByParts(
        allQuestions,
        selectedParts,
      );
      final isUntimed = config?.isUntimed ?? false;
      final defaultMinutes = selectedParts.isNotEmpty
          ? ToeicScoreCalculator.recommendedMinutesForParts(selectedParts)
          : paper.durationMinutes;
      final durationMinutes = isUntimed
          ? 0
          : (config?.customDurationMinutes ?? defaultMinutes);
      final durationSec = durationMinutes * ExamConstants.secondsPerMinute;

      await _draftService.clearDraft(examId);
      if (!ref.mounted) return;

      state = state.copyWith(
        isLoading: false,
        paper: paper,
        sections: sections,
        questions: questions,
        selectedParts: selectedParts,
        currentIndex: 0,
        selectedAnswers: const {},
        flaggedQuestionIds: const {},
        remainingSeconds: durationSec,
        totalDurationSeconds: durationSec,
        isUntimed: isUntimed,
        isPaused: false,
        isFinished: false,
        isSubmitting: false,
        isDrillMode: false,
        submission: null,
        wrongQuestions: const [],
      );

      if (!isUntimed && durationSec > 0) {
        _startTimer();
      }
    } catch (e, st) {
      ErrorLogger.instance.captureException(
        e,
        stackTrace: st,
        context: 'ExamSessionNotifier.startExam',
        severity: ErrorSeverity.error,
      );
      if (!ref.mounted) return;
      state = state.copyWith(isLoading: false, error: '$errExamLoadPrefix$e');
    }
  }

  void initWrongNotebookDrill(List<ExamQuestionModel> drillQuestions) {
    _timer?.cancel();
    state = state.copyWith(
      isLoading: false,
      error: null,
      paper: null,
      sections: const [],
      questions: drillQuestions,
      currentIndex: 0,
      selectedAnswers: const {},
      flaggedQuestionIds: const {},
      remainingSeconds: 0,
      totalDurationSeconds: 0,
      isFinished: false,
      isSubmitting: false,
      isDrillMode: true,
      submission: null,
      wrongQuestions: const [],
    );
  }

  void _startTimer() {
    _timer?.cancel();
    if (state.isUntimed || state.isPaused || state.isFinished) return;
    _timer = Timer.periodic(AppConfig.examTimerTickInterval, (timer) {
      if (state.isPaused || state.isFinished) {
        timer.cancel();
        return;
      }
      if (state.remainingSeconds <= 1) {
        timer.cancel();
        submitExam();
      } else {
        state = state.copyWith(remainingSeconds: state.remainingSeconds - 1);
      }
    });
  }

  void togglePause() {
    if (state.isDrillMode || state.isFinished) return;
    if (state.isPaused) {
      state = state.copyWith(isPaused: false);
      if (!state.isUntimed && state.remainingSeconds > 0) {
        _startTimer();
      }
    } else {
      _timer?.cancel();
      state = state.copyWith(isPaused: true);
      unawaited(_persistDraft());
    }
  }

  Future<void> _persistDraft() async {
    final paper = state.paper;
    if (paper == null ||
        state.isDrillMode ||
        state.isFinished ||
        state.isSubmitting) {
      return;
    }
    await _draftService.saveDraft(
      ExamDraft(
        examId: paper.id,
        selectedParts: state.selectedParts,
        selectedAnswers: state.selectedAnswers,
        flaggedQuestionIds: state.flaggedQuestionIds,
        currentIndex: state.currentIndex,
        remainingSeconds: state.remainingSeconds,
        totalDurationSeconds: state.totalDurationSeconds,
        isUntimed: state.isUntimed,
        updatedAt: DateTime.now().toUtc(),
      ),
    );
  }

  void selectAnswer(String questionId, String optionId) {
    if (state.isFinished || state.isPaused) return;
    final updated = Map<String, String>.from(state.selectedAnswers);
    updated[questionId] = optionId;
    state = state.copyWith(selectedAnswers: updated);
    unawaited(_persistDraft());
  }

  void toggleFlag(String questionId) {
    final updated = Set<String>.from(state.flaggedQuestionIds);
    if (updated.contains(questionId)) {
      updated.remove(questionId);
    } else {
      updated.add(questionId);
    }
    state = state.copyWith(flaggedQuestionIds: updated);
    unawaited(_persistDraft());
  }

  void jumpTo(int index) {
    if (index >= 0 && index < state.questions.length) {
      state = state.copyWith(currentIndex: index);
      unawaited(_persistDraft());
    }
  }

  void nextQuestion() {
    if (state.currentIndex < state.questions.length - 1) {
      state = state.copyWith(currentIndex: state.currentIndex + 1);
      unawaited(_persistDraft());
    }
  }

  void prevQuestion() {
    if (state.currentIndex > 0) {
      state = state.copyWith(currentIndex: state.currentIndex - 1);
      unawaited(_persistDraft());
    }
  }

  Future<void> submitExam() async {
    if (state.isFinished || state.isSubmitting) return;
    _timer?.cancel();
    state = state.copyWith(isSubmitting: true);

    try {
      final now = DateTime.now().toUtc();
      final elapsedSec = state.totalDurationSeconds - state.remainingSeconds;

      int score = 0;
      int totalCorrect = 0;
      final wrongList = <WrongQuestionModel>[];

      for (final q in state.questions) {
        final userAnswer = state.selectedAnswers[q.id];
        final isCorrect =
            userAnswer != null &&
            userAnswer.trim().toUpperCase() ==
                q.correctAnswer.trim().toUpperCase();

        if (isCorrect) {
          score += q.points;
          totalCorrect++;
        } else {
          wrongList.add(
            WrongQuestionModel(
              id: IdHelper.wrongQuestionId(
                q.examId,
                q.id,
                now.millisecondsSinceEpoch,
              ),
              examId: q.examId,
              questionId: q.id,
              userAnswer: userAnswer ?? '',
              explanation: q.explanation,
              status: WrongQuestionStatus.newQuestion,
              createdAt: now,
              updatedAt: now,
            ),
          );
        }
      }

      final paperId = state.paper?.id ?? 'wrong_notebook_drill';
      final isFullToeic =
          !state.isDrillMode &&
          state.paper?.category == ExamCategory.toeic &&
          state.selectedParts.isEmpty;
      final toeicBreakdown = isFullToeic
          ? ToeicScoreCalculator.computeToeicBreakdown(
              state.questions,
              state.selectedAnswers,
            )
          : null;
      final finalScore = toeicBreakdown?.totalScaled ?? score;

      final submission = ExamSubmissionModel(
        id: IdHelper.examSubmissionId(paperId, now.millisecondsSinceEpoch),
        examId: paperId,
        score: finalScore,
        totalCorrect: totalCorrect,
        totalQuestions: state.questions.length,
        durationSeconds: elapsedSec,
        answers: state.selectedAnswers,
        submittedAt: now,
      );

      if (state.isDrillMode) {
        final masteredQuestionIds = <String>{
          for (final q in state.questions)
            if ((state.selectedAnswers[q.id] ?? '').trim().toUpperCase() ==
                    q.correctAnswer.trim().toUpperCase() &&
                q.correctAnswer.trim().isNotEmpty)
              q.id,
        };
        if (masteredQuestionIds.isNotEmpty) {
          final existingWrongs = await _repository.getWrongQuestions();
          for (final w in existingWrongs) {
            if (masteredQuestionIds.contains(w.questionId) &&
                w.status != WrongQuestionStatus.mastered) {
              await _repository.updateWrongQuestionStatus(
                w.id,
                WrongQuestionStatus.mastered,
              );
            }
          }
        }
      } else if (state.paper != null) {
        if (state.selectedParts.isEmpty) {
          await _repository.submitExam(
            submission: submission,
            wrongQuestions: wrongList,
          );
        }
        await _draftService.clearDraft(state.paper!.id);
      }

      if (!ref.mounted) return;

      state = state.copyWith(
        isFinished: true,
        isSubmitting: false,
        isPaused: false,
        submission: submission,
        wrongQuestions: wrongList,
      );
    } catch (e, st) {
      ErrorLogger.instance.captureException(
        e,
        stackTrace: st,
        context: 'ExamSessionNotifier.submitExam',
        severity: ErrorSeverity.error,
      );
      if (!ref.mounted) return;
      state = state.copyWith(
        isSubmitting: false,
        error: '$errExamSubmitPrefix$e',
      );
    }
  }
}
