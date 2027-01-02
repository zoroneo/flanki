import 'package:flanki/features/exam/models/exam_launch_config.dart';
import 'package:flanki/features/exam/models/exam_models.dart';
import 'package:flanki/features/stats/models/exam_analytics_state.dart';
import 'package:flanki/features/stats/providers/toeic_study_hub_provider.dart';
import 'package:flutter_test/flutter_test.dart';

ExamPaperModel _paper(String id, {ExamCategory category = ExamCategory.toeic}) {
  final now = DateTime.utc(2027, 1, 1);
  return ExamPaperModel(
    id: id,
    title: 'Paper $id',
    category: category,
    createdAt: now,
    updatedAt: now,
  );
}

ExamQuestionModel _question(String id, String examId, int number, String ans) {
  return ExamQuestionModel(
    id: id,
    examId: examId,
    sectionId: 'sec-$examId',
    questionNumber: number,
    questionText: 'Q$number',
    options: const [],
    correctAnswer: ans,
  );
}

ExamSubmissionModel _sub({
  required String id,
  required String examId,
  required int score,
  required int totalCorrect,
  required int totalQuestions,
  required int durationSeconds,
  required Map<String, String> answers,
  required DateTime submittedAt,
}) {
  return ExamSubmissionModel(
    id: id,
    examId: examId,
    score: score,
    totalCorrect: totalCorrect,
    totalQuestions: totalQuestions,
    durationSeconds: durationSeconds,
    answers: answers,
    submittedAt: submittedAt,
  );
}

void main() {
  group('computeExamAnalytics', () {
    test('returns empty summary when no TOEIC submissions exist', () {
      final result = computeExamAnalytics(
        submissions: [
          _sub(
            id: 's-jlpt',
            examId: 'jlpt-1',
            score: 120,
            totalCorrect: 40,
            totalQuestions: 60,
            durationSeconds: 1800,
            answers: const {},
            submittedAt: DateTime.utc(2027, 1, 1),
          ),
        ],
        papersById: {'jlpt-1': _paper('jlpt-1', category: ExamCategory.jlpt)},
        questionsById: const {},
      );

      expect(result.isEmpty, isTrue);
      expect(result.partBreakdown.length, 7);
      expect(result.scoreTrend, isEmpty);
      expect(result.weakestPart, isNull);
    });

    test('computes chronological Full Test LC/RC trend and latestDelta', () {
      final papers = {'t1': _paper('t1'), 't2': _paper('t2')};
      final questions = <String, ExamQuestionModel>{
        // Part 1 (listening) + Part 5 (reading) questions
        for (var i = 1; i <= 5; i++) 't1-l$i': _question('t1-l$i', 't1', i, 'A'),
        for (var i = 101; i <= 105; i++)
          't1-r$i': _question('t1-r$i', 't1', i, 'B'),
        for (var i = 1; i <= 6; i++) 't2-l$i': _question('t2-l$i', 't2', i, 'A'),
        for (var i = 101; i <= 106; i++)
          't2-r$i': _question('t2-r$i', 't2', i, 'B'),
      };

      final result = computeExamAnalytics(
        submissions: [
          _sub(
            id: 'sub-2',
            examId: 't2',
            score: 500,
            totalCorrect: 12,
            totalQuestions: 200,
            durationSeconds: 7000,
            answers: {
              for (var i = 1; i <= 6; i++) 't2-l$i': 'A',
              for (var i = 101; i <= 106; i++) 't2-r$i': 'B',
            },
            submittedAt: DateTime.utc(2027, 1, 5),
          ),
          _sub(
            id: 'sub-1',
            examId: 't1',
            score: 400,
            totalCorrect: 8,
            totalQuestions: 200,
            durationSeconds: 7200,
            answers: {
              for (var i = 1; i <= 4; i++) 't1-l$i': 'A',
              't1-l5': 'C',
              for (var i = 101; i <= 104; i++) 't1-r$i': 'B',
              't1-r105': 'D',
            },
            submittedAt: DateTime.utc(2027, 1, 1),
          ),
        ],
        papersById: papers,
        questionsById: questions,
      );

      expect(result.fullTestCount, 2);
      expect(result.scoreTrend.first.submissionId, 'sub-1');
      expect(result.scoreTrend.last.submissionId, 'sub-2');
      expect(result.latestDelta, isNotNull);
      expect(result.avgSecondsPerQuestion, closeTo((7000 + 7200) / 400, 0.01));
    });

    test('falls back to stored score when Full Test has no matched questions', () {
      final result = computeExamAnalytics(
        submissions: [
          _sub(
            id: 'sync-1',
            examId: 't1',
            score: 735,
            totalCorrect: 140,
            totalQuestions: 200,
            durationSeconds: 6000,
            answers: const {'missing-q': 'A'},
            submittedAt: DateTime.utc(2027, 1, 2),
          ),
        ],
        papersById: {'t1': _paper('t1')},
        questionsById: const {},
      );

      expect(result.fullTestCount, 1);
      final pt = result.scoreTrend.single;
      expect(pt.totalScaled, 735);
      expect(pt.listeningScaled + pt.readingScaled, 735);
    });

    test('merges Part 1–7 accuracy, single-part pace, and weakestPart', () {
      final questions = <String, ExamQuestionModel>{
        // Part 5: 6 questions (2 right -> 33%)
        for (var i = 101; i <= 106; i++)
          'p5-$i': _question('p5-$i', 't1', i, 'A'),
        // Part 2: 6 questions (5 right -> 83%)
        for (var i = 7; i <= 12; i++) 'p2-$i': _question('p2-$i', 't1', i, 'B'),
        // Part 1: 3 questions (<5 threshold, 0% -> must NOT be weakestPart)
        for (var i = 1; i <= 3; i++) 'p1-$i': _question('p1-$i', 't1', i, 'C'),
      };

      final result = computeExamAnalytics(
        submissions: [
          _sub(
            id: 'drill-p5',
            examId: 't1',
            score: 33,
            totalCorrect: 2,
            totalQuestions: 6,
            durationSeconds: 180, // 30s/q for Part 5 only
            answers: {
              'p5-101': 'A',
              'p5-102': 'a', // case-insensitive
              'p5-103': 'B',
              'p5-104': 'B',
              'p5-105': 'C',
              'p5-106': 'D',
            },
            submittedAt: DateTime.utc(2027, 1, 3),
          ),
          _sub(
            id: 'mixed',
            examId: 't1',
            score: 56,
            totalCorrect: 5,
            totalQuestions: 9,
            durationSeconds: 270,
            answers: {
              'p2-7': 'B',
              'p2-8': 'B',
              'p2-9': 'B',
              'p2-10': 'B',
              'p2-11': 'B',
              'p2-12': 'A',
              'p1-1': 'A',
              'p1-2': 'A',
              'p1-3': 'A',
            },
            submittedAt: DateTime.utc(2027, 1, 4),
          ),
        ],
        papersById: {'t1': _paper('t1')},
        questionsById: questions,
      );

      final p5 = result.partBreakdown.firstWhere((p) => p.partNumber == 5);
      expect(p5.correctCount, 2);
      expect(p5.attemptedCount, 6);
      expect(p5.avgSecondsPerQuestion, closeTo(30.0, 0.01));

      final p2 = result.partBreakdown.firstWhere((p) => p.partNumber == 2);
      expect(p2.correctCount, 5);
      expect(p2.attemptedCount, 6);
      expect(p2.avgSecondsPerQuestion, isNull); // mixed submission excluded

      expect(result.weakestPart?.partNumber, 5);
    });
  });

  group('computeToeicStudyHubSummary weak part action', () {
    test('recommends practiceWeakPart when vocab/grammar/wrongs are clear', () {
      final summary = computeToeicStudyHubSummary(
        band: ToeicTargetBand.band650,
        decks: const [],
        matureCards: 400,
        totalCards: 600,
        grammarCompletedExercises: 100,
        grammarTotalExercises: 100,
        grammarGhostCount: 0,
        nextUnitId: null,
        nextUnitTitle: null,
        nextLessonId: null,
        bestToeicScore: 550,
        unmasteredWrongs: 0,
        weakestPartNumber: 5,
        weakestPartAccuracyPercent: 42,
        weakestPartExamId: 'ets-2024-1',
      );

      expect(summary.nextAction.kind, StudyHubActionKind.practiceWeakPart);
      expect(summary.nextAction.partNumber, 5);
      expect(summary.nextAction.count, 42);
      expect(summary.nextAction.extra, isA<ExamLaunchConfig>());
      final cfg = summary.nextAction.extra! as ExamLaunchConfig;
      expect(cfg.selectedParts, [5]);
    });
  });
}
