import '../models/exam_models.dart';

/// Metadata for a single TOEIC Listening & Reading test Part (1–7).
class ToeicPartInfo {
  final int number;
  final int startQuestion;
  final int endQuestion;
  final int defaultMinutes;
  final bool isListening;

  const ToeicPartInfo({
    required this.number,
    required this.startQuestion,
    required this.endQuestion,
    required this.defaultMinutes,
    required this.isListening,
  });

  int get questionCount => endQuestion - startQuestion + 1;
}

/// Converted TOEIC Listening & Reading score breakdown (10–990 scale).
class ToeicScoreBreakdown {
  final int listeningCorrect;
  final int listeningTotal;
  final int readingCorrect;
  final int readingTotal;
  final int listeningScaled;
  final int readingScaled;

  const ToeicScoreBreakdown({
    required this.listeningCorrect,
    required this.listeningTotal,
    required this.readingCorrect,
    required this.readingTotal,
    required this.listeningScaled,
    required this.readingScaled,
  });

  int get totalScaled => listeningScaled + readingScaled;
}

/// Standard ETS TOEIC Part ranges and raw-to-scaled (10–990) score calculator.
abstract final class ToeicScoreCalculator {
  static const List<ToeicPartInfo> parts = [
    ToeicPartInfo(
      number: 1,
      startQuestion: 1,
      endQuestion: 6,
      defaultMinutes: 4,
      isListening: true,
    ),
    ToeicPartInfo(
      number: 2,
      startQuestion: 7,
      endQuestion: 31,
      defaultMinutes: 10,
      isListening: true,
    ),
    ToeicPartInfo(
      number: 3,
      startQuestion: 32,
      endQuestion: 70,
      defaultMinutes: 17,
      isListening: true,
    ),
    ToeicPartInfo(
      number: 4,
      startQuestion: 71,
      endQuestion: 100,
      defaultMinutes: 14,
      isListening: true,
    ),
    ToeicPartInfo(
      number: 5,
      startQuestion: 101,
      endQuestion: 130,
      defaultMinutes: 15,
      isListening: false,
    ),
    ToeicPartInfo(
      number: 6,
      startQuestion: 131,
      endQuestion: 146,
      defaultMinutes: 10,
      isListening: false,
    ),
    ToeicPartInfo(
      number: 7,
      startQuestion: 147,
      endQuestion: 200,
      defaultMinutes: 50,
      isListening: false,
    ),
  ];

  // ETS-calibrated raw (0..100) -> scaled (5..495) tables in 5-point steps.
  // Source anchors reflect standard published ETS TOEIC Listening & Reading curves.
  static const List<int> _listeningTable = [
    5, 5, 5, 5, 5, 5, 5, 10, 15, 20, // 0..9
    25, 30, 35, 40, 45, 50, 55, 60, 65, 70, // 10..19
    75, 80, 85, 90, 95, 100, 105, 110, 115, 120, // 20..29
    125, 130, 135, 140, 145, 150, 155, 160, 165, 170, // 30..39
    175, 180, 185, 190, 195, 200, 205, 210, 215, 220, // 40..49
    225, 230, 235, 240, 245, 250, 255, 260, 265, 270, // 50..59
    275, 280, 285, 290, 295, 305, 310, 315, 320, 325, // 60..69
    330, 340, 345, 350, 360, 365, 370, 380, 385, 390, // 70..79
    400, 405, 415, 420, 430, 435, 445, 450, 460, 465, // 80..89
    475, 480, 485, 490, 495, 495, 495, 495, 495, 495, // 90..99
    495, // 100
  ];

  static const List<int> _readingTable = [
    5, 5, 5, 5, 5, 5, 5, 5, 5, 5, // 0..9
    10, 15, 20, 25, 30, 35, 40, 45, 50, 55, // 10..19
    60, 65, 70, 75, 80, 85, 90, 95, 100, 105, // 20..29
    110, 115, 120, 125, 130, 135, 140, 145, 150, 155, // 30..39
    160, 165, 170, 175, 180, 185, 190, 195, 200, 205, // 40..49
    210, 215, 220, 225, 230, 235, 240, 245, 250, 255, // 50..59
    260, 265, 270, 275, 280, 285, 290, 295, 300, 305, // 60..69
    310, 320, 325, 330, 335, 345, 350, 355, 365, 370, // 70..79
    375, 385, 390, 395, 405, 410, 420, 425, 435, 440, // 80..89
    450, 455, 460, 470, 475, 480, 485, 490, 495, 495, // 90..99
    495, // 100
  ];

  static int? partForQuestionNumber(int questionNumber) {
    for (final p in parts) {
      if (questionNumber >= p.startQuestion &&
          questionNumber <= p.endQuestion) {
        return p.number;
      }
    }
    return null;
  }

  static List<ExamQuestionModel> filterQuestionsByParts(
    List<ExamQuestionModel> questions,
    Iterable<int> selectedParts,
  ) {
    final partSet = selectedParts.toSet();
    if (partSet.isEmpty) return questions;
    return [
      for (final q in questions)
        if (partSet.contains(partForQuestionNumber(q.questionNumber))) q,
    ];
  }

  static int recommendedMinutesForParts(Iterable<int> selectedParts) {
    final partSet = selectedParts.toSet();
    if (partSet.isEmpty) return 120;
    var total = 0;
    for (final p in parts) {
      if (partSet.contains(p.number)) total += p.defaultMinutes;
    }
    return total > 0 ? total : 15;
  }

  static int convertListeningRawToScaled(int rawCorrect) =>
      _listeningTable[rawCorrect.clamp(0, 100)];

  static int convertReadingRawToScaled(int rawCorrect) =>
      _readingTable[rawCorrect.clamp(0, 100)];

  /// Returns a TOEIC 990 breakdown when [questions] covers both LC (1–100) and RC (101–200).
  static ToeicScoreBreakdown? computeToeicBreakdown(
    List<ExamQuestionModel> questions,
    Map<String, String> answers,
  ) {
    if (questions.length < 180) return null;
    var lcTotal = 0;
    var lcCorrect = 0;
    var rcTotal = 0;
    var rcCorrect = 0;
    for (final q in questions) {
      final ans = answers[q.id];
      final isRight =
          ans != null &&
          ans.trim().isNotEmpty &&
          ans.trim().toUpperCase() == q.correctAnswer.trim().toUpperCase();
      if (q.questionNumber >= 1 && q.questionNumber <= 100) {
        lcTotal++;
        if (isRight) lcCorrect++;
      } else if (q.questionNumber >= 101 && q.questionNumber <= 200) {
        rcTotal++;
        if (isRight) rcCorrect++;
      }
    }
    if (lcTotal == 0 || rcTotal == 0) return null;
    final lcNorm = ((lcCorrect / lcTotal) * 100).round();
    final rcNorm = ((rcCorrect / rcTotal) * 100).round();
    return ToeicScoreBreakdown(
      listeningCorrect: lcCorrect,
      listeningTotal: lcTotal,
      readingCorrect: rcCorrect,
      readingTotal: rcTotal,
      listeningScaled: convertListeningRawToScaled(lcNorm),
      readingScaled: convertReadingRawToScaled(rcNorm),
    );
  }
}
