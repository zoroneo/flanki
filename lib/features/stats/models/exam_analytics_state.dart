import '../../exam/data/toeic_score_calculator.dart';
import '../../exam/models/exam_models.dart';

/// One Full Test TOEIC score point on the 10–990 chronological trend chart.
class ExamScorePoint {
  final String submissionId;
  final String examId;
  final String examTitle;
  final DateTime submittedAt;
  final int listeningScaled;
  final int readingScaled;
  final int totalScaled;
  final int durationSeconds;
  final int totalQuestions;

  const ExamScorePoint({
    required this.submissionId,
    required this.examId,
    required this.examTitle,
    required this.submittedAt,
    required this.listeningScaled,
    required this.readingScaled,
    required this.totalScaled,
    required this.durationSeconds,
    required this.totalQuestions,
  });
}

/// Aggregated accuracy and optional single-part pace for a TOEIC Part (1–7).
class ToeicPartAnalytics {
  final int partNumber;
  final bool isListening;
  final int correctCount;
  final int attemptedCount;
  final double? avgSecondsPerQuestion;

  const ToeicPartAnalytics({
    required this.partNumber,
    required this.isListening,
    required this.correctCount,
    required this.attemptedCount,
    this.avgSecondsPerQuestion,
  });

  double get accuracy =>
      attemptedCount > 0 ? correctCount / attemptedCount : 0.0;

  int get accuracyPercent => (accuracy * 100).round().clamp(0, 100);

  bool get hasData => attemptedCount > 0;
}

/// Aggregated TOEIC exam performance: Full Test trend, Part 1–7 heatmap, pace.
class ExamAnalyticsSummary {
  final List<ExamScorePoint> scoreTrend;
  final List<ToeicPartAnalytics> partBreakdown;
  final int totalSubmissions;
  final int fullTestCount;
  final double? avgSecondsPerQuestion;
  final int? latestDelta;
  final ToeicPartAnalytics? weakestPart;

  const ExamAnalyticsSummary({
    required this.scoreTrend,
    required this.partBreakdown,
    required this.totalSubmissions,
    required this.fullTestCount,
    this.avgSecondsPerQuestion,
    this.latestDelta,
    this.weakestPart,
  });

  const ExamAnalyticsSummary.empty()
    : scoreTrend = const [],
      partBreakdown = const [
        ToeicPartAnalytics(
          partNumber: 1,
          isListening: true,
          correctCount: 0,
          attemptedCount: 0,
        ),
        ToeicPartAnalytics(
          partNumber: 2,
          isListening: true,
          correctCount: 0,
          attemptedCount: 0,
        ),
        ToeicPartAnalytics(
          partNumber: 3,
          isListening: true,
          correctCount: 0,
          attemptedCount: 0,
        ),
        ToeicPartAnalytics(
          partNumber: 4,
          isListening: true,
          correctCount: 0,
          attemptedCount: 0,
        ),
        ToeicPartAnalytics(
          partNumber: 5,
          isListening: false,
          correctCount: 0,
          attemptedCount: 0,
        ),
        ToeicPartAnalytics(
          partNumber: 6,
          isListening: false,
          correctCount: 0,
          attemptedCount: 0,
        ),
        ToeicPartAnalytics(
          partNumber: 7,
          isListening: false,
          correctCount: 0,
          attemptedCount: 0,
        ),
      ],
      totalSubmissions = 0,
      fullTestCount = 0,
      avgSecondsPerQuestion = null,
      latestDelta = null,
      weakestPart = null;

  bool get isEmpty => totalSubmissions == 0;
}

/// Pure computation of TOEIC exam analytics from submissions & question metadata.
ExamAnalyticsSummary computeExamAnalytics({
  required List<ExamSubmissionModel> submissions,
  required Map<String, ExamPaperModel> papersById,
  required Map<String, ExamQuestionModel> questionsById,
}) {
  final toeicSubs =
      submissions.where((s) {
        final paper = papersById[s.examId];
        return paper == null || paper.category == ExamCategory.toeic;
      }).toList()..sort((a, b) => a.submittedAt.compareTo(b.submittedAt));

  if (toeicSubs.isEmpty) return const ExamAnalyticsSummary.empty();

  final partCorrect = List<int>.filled(8, 0);
  final partAttempted = List<int>.filled(8, 0);
  final singlePartDuration = List<int>.filled(8, 0);
  final singlePartQuestions = List<int>.filled(8, 0);

  var totalDuration = 0;
  var totalTimedQuestions = 0;
  final scoreTrend = <ExamScorePoint>[];

  for (final sub in toeicSubs) {
    if (sub.durationSeconds > 0 && sub.totalQuestions > 0) {
      totalDuration += sub.durationSeconds;
      totalTimedQuestions += sub.totalQuestions;
    }

    final distinctParts = <int>{};
    var matchedQuestions = 0;
    var listeningCorrect = 0;
    var readingCorrect = 0;

    for (final entry in sub.answers.entries) {
      final q = questionsById[entry.key];
      if (q == null) continue;
      final partNum = ToeicScoreCalculator.partForQuestionNumber(
        q.questionNumber,
      );
      if (partNum == null || partNum < 1 || partNum > 7) continue;

      matchedQuestions++;
      distinctParts.add(partNum);
      partAttempted[partNum]++;

      final isCorrect =
          entry.value.trim().toUpperCase() ==
          q.correctAnswer.trim().toUpperCase();
      if (isCorrect) {
        partCorrect[partNum]++;
        if (partNum <= 4) {
          listeningCorrect++;
        } else {
          readingCorrect++;
        }
      }
    }

    if (distinctParts.length == 1 &&
        sub.durationSeconds > 0 &&
        sub.totalQuestions > 0) {
      final onlyPart = distinctParts.first;
      singlePartDuration[onlyPart] += sub.durationSeconds;
      singlePartQuestions[onlyPart] += sub.totalQuestions;
    }

    if (sub.totalQuestions >= 200) {
      final int listeningScaled;
      final int readingScaled;
      final int totalScaled;
      if (matchedQuestions > 0) {
        listeningScaled = ToeicScoreCalculator.convertListeningRawToScaled(
          listeningCorrect,
        );
        readingScaled = ToeicScoreCalculator.convertReadingRawToScaled(
          readingCorrect,
        );
        totalScaled = listeningScaled + readingScaled;
      } else {
        totalScaled = sub.score.clamp(10, 990);
        listeningScaled = totalScaled ~/ 2;
        readingScaled = totalScaled - listeningScaled;
      }

      scoreTrend.add(
        ExamScorePoint(
          submissionId: sub.id,
          examId: sub.examId,
          examTitle: papersById[sub.examId]?.title ?? sub.examId,
          submittedAt: sub.submittedAt,
          listeningScaled: listeningScaled,
          readingScaled: readingScaled,
          totalScaled: totalScaled,
          durationSeconds: sub.durationSeconds,
          totalQuestions: sub.totalQuestions,
        ),
      );
    }
  }

  final partBreakdown = [
    for (final p in ToeicScoreCalculator.parts)
      ToeicPartAnalytics(
        partNumber: p.number,
        isListening: p.isListening,
        correctCount: partCorrect[p.number],
        attemptedCount: partAttempted[p.number],
        avgSecondsPerQuestion: singlePartQuestions[p.number] > 0
            ? singlePartDuration[p.number] / singlePartQuestions[p.number]
            : null,
      ),
  ];

  ToeicPartAnalytics? weakestPart;
  for (final part in partBreakdown) {
    if (part.attemptedCount < 5 || part.accuracy >= 0.75) continue;
    if (weakestPart == null) {
      weakestPart = part;
      continue;
    }
    final accDiff = part.accuracy - weakestPart.accuracy;
    if (accDiff < -1e-9 ||
        (accDiff.abs() <= 1e-9 &&
            part.attemptedCount > weakestPart.attemptedCount) ||
        (accDiff.abs() <= 1e-9 &&
            part.attemptedCount == weakestPart.attemptedCount &&
            part.partNumber < weakestPart.partNumber)) {
      weakestPart = part;
    }
  }

  final int? latestDelta = scoreTrend.length >= 2
      ? scoreTrend.last.totalScaled - scoreTrend[scoreTrend.length - 2].totalScaled
      : null;

  return ExamAnalyticsSummary(
    scoreTrend: scoreTrend,
    partBreakdown: partBreakdown,
    totalSubmissions: toeicSubs.length,
    fullTestCount: scoreTrend.length,
    avgSecondsPerQuestion: totalTimedQuestions > 0
        ? totalDuration / totalTimedQuestions
        : null,
    latestDelta: latestDelta,
    weakestPart: weakestPart,
  );
}
