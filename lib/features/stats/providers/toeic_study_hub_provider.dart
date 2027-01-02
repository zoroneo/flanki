import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../../core/models/deck.dart';
import '../../../router/app_router.dart';
import '../../decks/providers/deck_notifier.dart';
import '../../exam/models/exam_launch_config.dart';
import '../../exam/models/exam_models.dart';
import '../../exam/providers/exam_catalog_notifier.dart';
import '../../grammar/data/grammar_repository.dart';
import '../../grammar/data/grammar_service.dart';
import '../../grammar/models/grammar_models.dart';
import '../models/toeic_study_hub_state.dart';
import 'exam_analytics_provider.dart';
import 'stats_notifier.dart';

export '../models/toeic_study_hub_state.dart';

const String _kToeicTargetBandKey = 'toeic_target_band';

final toeicTargetBandProvider =
    NotifierProvider<ToeicTargetBandNotifier, ToeicTargetBand>(
      ToeicTargetBandNotifier.new,
    );

class ToeicTargetBandNotifier extends Notifier<ToeicTargetBand> {
  static const _storage = FlutterSecureStorage();

  @override
  ToeicTargetBand build() {
    unawaited(_loadSavedBand());
    return ToeicTargetBand.band650;
  }

  Future<void> _loadSavedBand() async {
    try {
      final raw = await _storage.read(key: _kToeicTargetBandKey);
      final saved = raw != null ? int.tryParse(raw) : null;
      if (!ref.mounted || saved == null) return;
      state = ToeicTargetBand.fromScore(saved);
    } catch (_) {
      // Ignore storage read errors in headless/test environments.
    }
  }

  Future<void> setBand(ToeicTargetBand band) async {
    if (state == band) return;
    state = band;
    try {
      await _storage.write(
        key: _kToeicTargetBandKey,
        value: band.score.toString(),
      );
    } catch (_) {
      // Keep in-memory state even if persistence fails.
    }
  }
}

/// Pure aggregation computing 3-pillar TOEIC readiness and the Next Best Action.
ToeicStudyHubSummary computeToeicStudyHubSummary({
  required ToeicTargetBand band,
  required List<DeckModel> decks,
  required int matureCards,
  required int totalCards,
  required int grammarCompletedExercises,
  required int grammarTotalExercises,
  required int grammarGhostCount,
  required String? nextUnitId,
  required String? nextUnitTitle,
  required String? nextLessonId,
  required int bestToeicScore,
  required int unmasteredWrongs,
  int? weakestPartNumber,
  int? weakestPartAccuracyPercent,
  String? weakestPartExamId,
}) {
  var dueCards = 0;
  DeckModel? topDueDeck;
  for (final d in decks) {
    if (d.dueCount > 0) {
      dueCards += d.dueCount;
      if (topDueDeck == null || d.dueCount > topDueDeck.dueCount) {
        topDueDeck = d;
      }
    }
  }

  final vocabTarget = totalCards > 0 && totalCards < band.targetVocabCards
      ? totalCards
      : band.targetVocabCards;
  final vocabProgress = vocabTarget > 0
      ? (matureCards / vocabTarget).clamp(0.0, 1.0)
      : 0.0;

  final grammarProgress = grammarTotalExercises > 0
      ? (grammarCompletedExercises / grammarTotalExercises).clamp(0.0, 1.0)
      : 0.0;

  final examProgress = band.score > 0
      ? (bestToeicScore / band.score).clamp(0.0, 1.0)
      : 0.0;

  final overallProgress =
      ((vocabProgress + grammarProgress + examProgress) / 3.0).clamp(0.0, 1.0);

  final StudyHubNextAction nextAction;
  if (dueCards > 0 && topDueDeck != null) {
    nextAction = StudyHubNextAction(
      kind: StudyHubActionKind.reviewVocabDue,
      route: AppRoutes.study(topDueDeck.id),
      count: dueCards,
      subtitle: topDueDeck.title,
    );
  } else if (grammarGhostCount > 0) {
    nextAction = StudyHubNextAction(
      kind: StudyHubActionKind.clearGrammarGhosts,
      route: AppRoutes.grammarPractice(
        GrammarConstants.globalReviewUnitId,
        mode: GrammarPracticeMode.ghost.value,
      ),
      count: grammarGhostCount,
    );
  } else if (unmasteredWrongs > 0) {
    nextAction = StudyHubNextAction(
      kind: StudyHubActionKind.clearWrongNotebook,
      route: AppRoutes.wrongNotebook,
      count: unmasteredWrongs,
    );
  } else if (nextUnitId != null && nextUnitId.isNotEmpty) {
    nextAction = StudyHubNextAction(
      kind: StudyHubActionKind.studyNextGrammar,
      route: nextLessonId != null && nextLessonId.isNotEmpty
          ? AppRoutes.grammarPractice(nextUnitId, lessonId: nextLessonId)
          : AppRoutes.grammarTheory(nextUnitId),
      subtitle: nextUnitTitle,
    );
  } else if (weakestPartNumber != null && weakestPartExamId != null) {
    nextAction = StudyHubNextAction(
      kind: StudyHubActionKind.practiceWeakPart,
      route: AppRoutes.examTaking(weakestPartExamId),
      extra: ExamLaunchConfig(selectedParts: [weakestPartNumber]),
      count: weakestPartAccuracyPercent ?? 0,
      partNumber: weakestPartNumber,
    );
  } else {
    nextAction = const StudyHubNextAction(
      kind: StudyHubActionKind.takeMockExam,
      route: AppRoutes.exams,
      isTabRoute: true,
    );
  }

  return ToeicStudyHubSummary(
    band: band,
    matureCards: matureCards,
    totalCards: totalCards,
    dueCards: dueCards,
    topDueDeckId: topDueDeck?.id,
    topDueDeckTitle: topDueDeck?.title,
    vocabProgress: vocabProgress,
    completedExercises: grammarCompletedExercises,
    totalExercises: grammarTotalExercises,
    ghostCount: grammarGhostCount,
    nextUnitId: nextUnitId,
    nextUnitTitle: nextUnitTitle,
    nextLessonId: nextLessonId,
    grammarProgress: grammarProgress,
    bestToeicScore: bestToeicScore,
    unmasteredWrongs: unmasteredWrongs,
    examProgress: examProgress,
    overallProgress: overallProgress,
    nextAction: nextAction,
  );
}

final toeicStudyHubProvider = Provider<ToeicStudyHubSummary>((ref) {
  final band = ref.watch(toeicTargetBandProvider);
  final decks = ref.watch(deckListProvider);
  final matureCards = ref.watch(
    statsNotifierProvider.select((s) => s.matureCardsCount),
  );
  final totalTrackedCards = ref.watch(
    statsNotifierProvider.select((s) => s.totalTrackedCards),
  );

  final units = ref.watch(grammarUnitsProvider).value ?? const <GrammarUnit>[];
  final grammarRepo = ref.watch(grammarRepositoryProvider);
  ref.watch(grammarProgressChangesProvider);

  final bandUnits = units
      .where((u) => !u.isReferenceOnly && band.includesGrammarLevel(u.level))
      .toList();
  var grammarDone = 0;
  var grammarTotal = 0;
  var grammarGhosts = 0;
  for (final u in bandUnits) {
    final summary = grammarRepo.getUnitSummary(
      u.unitId,
      totalExercises: u.totalExercises,
    );
    grammarDone += summary.completedCount;
    grammarTotal += u.totalExercises;
    grammarGhosts += summary.ghostCount;
  }

  final nextUnit = grammarRepo.getNextRecommendedUnit(bandUnits);
  String? nextLessonId;
  if (nextUnit != null) {
    for (final lesson in nextUnit.microLessons) {
      if (!grammarRepo.isMicroLessonCompleted(nextUnit.unitId, lesson)) {
        nextLessonId = lesson.id;
        break;
      }
    }
  }

  final examState = ref.watch(examCatalogProvider);
  final analytics = ref.watch(examAnalyticsProvider).value;
  var bestToeicScore = 0;
  ExamPaperModel? firstDownloadedToeic;
  ExamPaperModel? firstToeic;
  for (final paper in examState.papers) {
    if (paper.category != ExamCategory.toeic) continue;
    firstToeic ??= paper;
    if (paper.isDownloaded) firstDownloadedToeic ??= paper;
    final score = examState.latestScores[paper.id] ?? 0;
    if (score > bestToeicScore) bestToeicScore = score;
  }

  final weakestPart = analytics?.weakestPart;
  final targetPaper = firstDownloadedToeic ?? firstToeic;

  return computeToeicStudyHubSummary(
    band: band,
    decks: decks,
    matureCards: matureCards,
    totalCards: totalTrackedCards,
    grammarCompletedExercises: grammarDone,
    grammarTotalExercises: grammarTotal,
    grammarGhostCount: grammarGhosts,
    nextUnitId: nextUnit?.unitId,
    nextUnitTitle: nextUnit?.title,
    nextLessonId: nextLessonId,
    bestToeicScore: bestToeicScore,
    unmasteredWrongs: examState.unresolvedWrongCount,
    weakestPartNumber: weakestPart?.partNumber,
    weakestPartAccuracyPercent: weakestPart?.accuracyPercent,
    weakestPartExamId: targetPaper?.id,
  );
});
