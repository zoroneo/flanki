import 'package:fsrs/fsrs.dart' as fsrs;
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/models/card.dart';
import '../data/grammar_answer_evaluator.dart';
import '../data/grammar_repository.dart';
import '../models/grammar_models.dart';
import '../models/grammar_session_state.dart';

export '../data/grammar_answer_evaluator.dart';
export '../models/grammar_session_state.dart';

part 'grammar_session_notifier.g.dart';

@Riverpod(keepAlive: true, name: 'grammarSessionNotifierProvider')
class GrammarSessionNotifier extends _$GrammarSessionNotifier {
  final GrammarRepository? _repoOverride;
  final fsrs.Scheduler? _schedOverride;

  GrammarSessionNotifier({
    GrammarRepository? repository,
    fsrs.Scheduler? scheduler,
  }) : _repoOverride = repository,
       _schedOverride = scheduler;

  GrammarRepository get _repository =>
      _repoOverride ?? ref.read(grammarRepositoryProvider);

  fsrs.Scheduler get _scheduler =>
      _schedOverride ??
      fsrs.Scheduler(
        desiredRetention: GrammarConstants.defaultDesiredRetention,
      );

  @override
  GrammarSessionState build() {
    return const GrammarSessionState();
  }

  /// Start practice session for a specific GrammarUnit
  void startUnitSession(GrammarUnit unit) {
    state = GrammarSessionState(
      unit: unit,
      exercises: unit.exercises,
      exerciseUnitIds: List.filled(unit.exercises.length, unit.unitId),
      currentIndex: 0,
      startTime: DateTime.now(),
      questionStartTime: DateTime.now(),
    );
  }

  /// Start a focused micro-lesson session with Soft Mastery Gate inline retries.
  void startMicroLessonSession(GrammarUnit unit, GrammarMicroLesson lesson) {
    final lessonExercises = unit.exercisesForLesson(lesson);
    state = GrammarSessionState(
      unit: unit,
      activeMicroLesson: lesson,
      exercises: lessonExercises,
      exerciseUnitIds: List.filled(lessonExercises.length, unit.unitId),
      currentIndex: 0,
      startTime: DateTime.now(),
      questionStartTime: DateTime.now(),
    );
  }

  /// Skip the active micro-lesson without forcing the remaining retry round.
  void skipMicroLesson() {
    if (state.isFinished) return;
    state = state.copyWith(
      isFinished: true,
      wasSkipped: true,
      retryQueue: const [],
    );
  }

  /// Start review session for Ghost questions
  void startGhostSession(
    List<GrammarExercise> ghostExercises, {
    GrammarUnit? unit,
    List<String>? unitIds,
  }) {
    final resolvedUnitIds =
        unitIds ??
        (unit != null
            ? List.filled(ghostExercises.length, unit.unitId)
            : const <String>[]);
    state = GrammarSessionState(
      unit: unit,
      exercises: ghostExercises,
      exerciseUnitIds: resolvedUnitIds,
      currentIndex: 0,
      isGhostChallenge: true,
      startTime: DateTime.now(),
      questionStartTime: DateTime.now(),
    );
  }

  /// Start cross-unit review session for Ghost or FSRS Due questions
  void startCrossUnitSession(
    List<({String unitId, GrammarExercise exercise})> items, {
    required bool isGhostChallenge,
  }) {
    state = GrammarSessionState(
      unit: null,
      exercises: items.map((e) => e.exercise).toList(),
      exerciseUnitIds: items.map((e) => e.unitId).toList(),
      currentIndex: 0,
      isGhostChallenge: isGhostChallenge,
      startTime: DateTime.now(),
      questionStartTime: DateTime.now(),
    );
  }

  /// User selects or inputs an answer
  void selectAnswer(String answer) {
    if (state.isSubmitted || state.isFinished) return;
    state = state.copyWith(selectedAnswer: answer);
  }

  /// Toggle bookmark/flag for an exercise during practice
  void toggleExerciseFlag(String exerciseId) {
    final updated = Set<String>.from(state.flaggedExerciseIds);
    if (!updated.add(exerciseId)) {
      updated.remove(exerciseId);
    }
    state = state.copyWith(flaggedExerciseIds: updated);
  }

  /// Submit current answer, score it and schedule with FSRS
  Future<bool> submitAnswer() async {
    final current = state.currentExercise;
    if (current == null || state.isSubmitted || state.isFinished) {
      return false;
    }

    final answer = state.selectedAnswer ?? '';
    final isRight = GrammarAnswerEvaluator.isCorrect(current, answer);

    // Track user answers and results
    final updatedAnswers = Map<String, String>.from(state.userAnswers)
      ..[current.id] = answer;
    final updatedResults = Map<String, bool>.from(state.results)
      ..[current.id] = isRight;

    final updatedGhostQueue = List<GrammarExercise>.from(
      state.ghostChallengeQueue,
    );
    if (!isRight && !updatedGhostQueue.any((e) => e.id == current.id)) {
      updatedGhostQueue.add(current);
    }

    final updatedRetryQueue = List<GrammarExercise>.from(state.retryQueue);
    if (state.activeMicroLesson != null &&
        !isRight &&
        !updatedRetryQueue.any((e) => e.id == current.id)) {
      updatedRetryQueue.add(current);
    }

    // Schedule review via FSRS (resolve exact source unitId even in cross-unit sessions)
    final unitId =
        state.unit?.unitId ??
        (state.currentIndex < state.exerciseUnitIds.length
            ? state.exerciseUnitIds[state.currentIndex]
            : null) ??
        GrammarConstants.globalReviewUnitId;
    await _applyFsrsUpdate(
      unitId,
      current.id,
      isRight,
      answer,
      isRemediation: (state.isGhostChallenge && state.unit != null) || state.isRetryRound,
    );

    state = state.copyWith(
      userAnswers: updatedAnswers,
      results: updatedResults,
      ghostChallengeQueue: updatedGhostQueue,
      retryQueue: updatedRetryQueue,
      isSubmitted: true,
      isCurrentCorrect: isRight,
    );

    return isRight;
  }

  /// Move to the next question in queue or complete session
  void nextQuestion() {
    if (!state.isSubmitted) return;

    if (state.isLastQuestion) {
      if (state.activeMicroLesson != null && state.retryQueue.isNotEmpty) {
        final retries = List<GrammarExercise>.from(state.retryQueue);
        final unitId = state.unit?.unitId ?? GrammarConstants.globalReviewUnitId;
        state = state.copyWith(
          exercises: retries,
          exerciseUnitIds: List.filled(retries.length, unitId),
          retryQueue: const [],
          currentIndex: 0,
          selectedAnswer: null,
          isSubmitted: false,
          isCurrentCorrect: null,
          isRetryRound: true,
          questionStartTime: DateTime.now(),
        );
      } else {
        state = state.copyWith(isFinished: true);
      }
    } else {
      state = state.copyWith(
        currentIndex: state.currentIndex + 1,
        selectedAnswer: null,
        isCurrentCorrect: null,
        isSubmitted: false,
        questionStartTime: DateTime.now(),
      );
    }
  }

  /// Start post-session remediation for questions failed during this session
  void startGhostChallenge() {
    if (state.ghostChallengeQueue.isEmpty) return;

    final queueUnitIds = <String>[];
    for (final q in state.ghostChallengeQueue) {
      final idx = state.exercises.indexOf(q);
      final uid =
          state.unit?.unitId ??
          (idx >= 0 && idx < state.exerciseUnitIds.length
              ? state.exerciseUnitIds[idx]
              : GrammarConstants.globalReviewUnitId);
      queueUnitIds.add(uid);
    }

    state = GrammarSessionState(
      unit: state.unit,
      exercises: List.from(state.ghostChallengeQueue),
      exerciseUnitIds: queueUnitIds,
      currentIndex: 0,
      isGhostChallenge: true,
      startTime: DateTime.now(),
      questionStartTime: DateTime.now(),
    );
  }

  /// Restart current session from beginning
  void restartSession() {
    if (state.activeMicroLesson != null && state.unit != null) {
      startMicroLessonSession(state.unit!, state.activeMicroLesson!);
    } else if (state.unit != null) {
      startUnitSession(state.unit!);
    } else if (state.exercises.isNotEmpty) {
      startGhostSession(state.exercises, unitIds: state.exerciseUnitIds);
    }
  }

  Future<void> _applyFsrsUpdate(
    String unitId,
    String exerciseId,
    bool isCorrect,
    String userAnswer, {
    bool isRemediation = false,
  }) async {
    final now = DateTime.now().toUtc();
    final existing =
        _repository.getProgress(unitId, exerciseId) ??
        GrammarProgressModel(
          unitId: unitId,
          exerciseId: exerciseId,
          updatedAt: now,
        );

    if (isRemediation) {
      // End-of-session remediation clears active Ghost flag when answered right,
      // scheduling a 24h verification review without artificially inflating stability.
      final updated = existing.copyWith(
        due: isCorrect ? now.add(const Duration(hours: 24)) : now,
        lastStudied: now,
        isGhost: !isCorrect,
        isCompleted: true,
        lastUserAnswer: userAnswer,
        updatedAt: now,
      );
      await _repository.saveProgress(updated);
      return;
    }

    final rating = isCorrect ? ReviewRating.good : ReviewRating.again;

    fsrs.State stateType;
    if (existing.reps == 0 && existing.stability == 0.0) {
      stateType = fsrs.State.learning;
    } else if (existing.lapses > 0 &&
        existing.stability < GrammarConstants.fsrsLearningStabilityThreshold) {
      stateType = fsrs.State.learning;
    } else {
      stateType = fsrs.State.review;
    }

    final cardId = (unitId + exerciseId).hashCode.abs();
    final fsrsCard = fsrs.Card(
      cardId: cardId,
      state: stateType,
      stability: existing.stability > 0 ? existing.stability : null,
      difficulty: existing.difficulty > 0 ? existing.difficulty : null,
      due: (existing.due ?? now).toUtc(),
      lastReview: existing.lastStudied?.toUtc(),
    );

    final outcome = _scheduler.reviewCard(
      fsrsCard,
      fsrs.Rating.fromValue(rating.value),
      reviewDateTime: now,
    );
    final newCard = outcome.card;

    final updated = existing.copyWith(
      stability: newCard.stability ?? existing.stability,
      difficulty: newCard.difficulty ?? existing.difficulty,
      due: newCard.due.toUtc(),
      lastStudied: now,
      reps: existing.reps + 1,
      lapses: !isCorrect ? existing.lapses + 1 : existing.lapses,
      state: CardState.fromValue(newCard.state.index),
      isGhost: !isCorrect,
      isCompleted: true,
      lastUserAnswer: userAnswer,
      updatedAt: now,
    );

    await _repository.saveProgress(updated);
  }
}
