import '../../grammar/models/grammar_models.dart';

/// User-selected TOEIC score target band driving Study Hub progress.
enum ToeicTargetBand {
  band450(450, 300),
  band650(650, 600),
  band800(800, 1000);

  final int score;
  final int targetVocabCards;

  const ToeicTargetBand(this.score, this.targetVocabCards);

  bool includesGrammarLevel(GrammarLevel level) {
    return switch (this) {
      ToeicTargetBand.band450 => level == GrammarLevel.foundation,
      ToeicTargetBand.band650 =>
        level == GrammarLevel.foundation || level == GrammarLevel.intermediate,
      ToeicTargetBand.band800 => true,
    };
  }

  static ToeicTargetBand fromScore(int? score) {
    return switch (score) {
      450 => ToeicTargetBand.band450,
      800 => ToeicTargetBand.band800,
      _ => ToeicTargetBand.band650,
    };
  }
}

enum StudyHubActionKind {
  reviewVocabDue,
  clearGrammarGhosts,
  clearWrongNotebook,
  studyNextGrammar,
  practiceWeakPart,
  takeMockExam,
}

class StudyHubNextAction {
  final StudyHubActionKind kind;
  final String route;
  final bool isTabRoute;
  final int count;
  final String? subtitle;
  final Object? extra;
  final int? partNumber;

  const StudyHubNextAction({
    required this.kind,
    required this.route,
    this.isTabRoute = false,
    this.count = 0,
    this.subtitle,
    this.extra,
    this.partNumber,
  });
}

class ToeicStudyHubSummary {
  final ToeicTargetBand band;

  // Vocab pillar
  final int matureCards;
  final int totalCards;
  final int dueCards;
  final String? topDueDeckId;
  final String? topDueDeckTitle;
  final double vocabProgress;

  // Grammar pillar
  final int completedExercises;
  final int totalExercises;
  final int ghostCount;
  final String? nextUnitId;
  final String? nextUnitTitle;
  final String? nextLessonId;
  final double grammarProgress;

  // Exam pillar
  final int bestToeicScore;
  final int unmasteredWrongs;
  final double examProgress;

  // Overall + recommendation
  final double overallProgress;
  final StudyHubNextAction nextAction;

  const ToeicStudyHubSummary({
    required this.band,
    required this.matureCards,
    required this.totalCards,
    required this.dueCards,
    this.topDueDeckId,
    this.topDueDeckTitle,
    required this.vocabProgress,
    required this.completedExercises,
    required this.totalExercises,
    required this.ghostCount,
    this.nextUnitId,
    this.nextUnitTitle,
    this.nextLessonId,
    required this.grammarProgress,
    required this.bestToeicScore,
    required this.unmasteredWrongs,
    required this.examProgress,
    required this.overallProgress,
    required this.nextAction,
  });

  int get overallPercent => (overallProgress * 100).round().clamp(0, 100);
}
