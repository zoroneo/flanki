import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:flanki/features/exam/data/exam_draft_service.dart';
import 'package:flanki/features/exam/data/toeic_score_calculator.dart';
import 'package:flanki/features/exam/models/exam_models.dart';

ExamQuestionModel _q(int num, {String correct = 'A'}) => ExamQuestionModel(
  id: 'q_$num',
  examId: 'ets2024_test01',
  sectionId: num <= 100 ? 'lc' : 'rc',
  questionNumber: num,
  questionText: 'Question $num',
  options: const [
    ExamQuestionOption(id: 'A', text: 'A'),
    ExamQuestionOption(id: 'B', text: 'B'),
  ],
  correctAnswer: correct,
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('ToeicScoreCalculator', () {
    test('maps question numbers 1..200 to Parts 1..7 accurately', () {
      expect(ToeicScoreCalculator.partForQuestionNumber(1), 1);
      expect(ToeicScoreCalculator.partForQuestionNumber(6), 1);
      expect(ToeicScoreCalculator.partForQuestionNumber(7), 2);
      expect(ToeicScoreCalculator.partForQuestionNumber(32), 3);
      expect(ToeicScoreCalculator.partForQuestionNumber(71), 4);
      expect(ToeicScoreCalculator.partForQuestionNumber(101), 5);
      expect(ToeicScoreCalculator.partForQuestionNumber(131), 6);
      expect(ToeicScoreCalculator.partForQuestionNumber(147), 7);
      expect(ToeicScoreCalculator.partForQuestionNumber(200), 7);
      expect(ToeicScoreCalculator.partForQuestionNumber(201), isNull);
    });

    test('filterQuestionsByParts isolates selected Parts cleanly', () {
      final all = [for (var i = 1; i <= 200; i++) _q(i)];
      final p5 = ToeicScoreCalculator.filterQuestionsByParts(all, [5]);
      expect(p5.length, 30);
      expect(p5.first.questionNumber, 101);
      expect(p5.last.questionNumber, 130);

      final p1And6 = ToeicScoreCalculator.filterQuestionsByParts(all, [1, 6]);
      expect(p1And6.length, 6 + 16);
    });

    test('scaled scores stay within 5..495 and are monotonic', () {
      expect(ToeicScoreCalculator.convertListeningRawToScaled(0), 5);
      expect(ToeicScoreCalculator.convertListeningRawToScaled(100), 495);
      expect(ToeicScoreCalculator.convertReadingRawToScaled(0), 5);
      expect(ToeicScoreCalculator.convertReadingRawToScaled(100), 495);
      for (var i = 0; i < 100; i++) {
        expect(
          ToeicScoreCalculator.convertListeningRawToScaled(i + 1),
          greaterThanOrEqualTo(
            ToeicScoreCalculator.convertListeningRawToScaled(i),
          ),
        );
        expect(
          ToeicScoreCalculator.convertReadingRawToScaled(i + 1),
          greaterThanOrEqualTo(
            ToeicScoreCalculator.convertReadingRawToScaled(i),
          ),
        );
      }
    });

    test('computeToeicBreakdown returns 990 total on 200-question full test and null on partial', () {
      final full = [for (var i = 1; i <= 200; i++) _q(i, correct: 'A')];
      final allRight = {for (var i = 1; i <= 200; i++) 'q_$i': 'A'};
      final bd = ToeicScoreCalculator.computeToeicBreakdown(full, allRight);
      expect(bd, isNotNull);
      expect(bd!.listeningScaled, 495);
      expect(bd.readingScaled, 495);
      expect(bd.totalScaled, 990);

      final partial = ToeicScoreCalculator.filterQuestionsByParts(full, [5]);
      expect(ToeicScoreCalculator.computeToeicBreakdown(partial, allRight), isNull);
    });
  });

  group('ExamDraftService', () {
    late Directory tempDir;
    late ExamDraftService service;

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp('flanki_draft_test_');
      service = ExamDraftService(overrideDir: tempDir);
    });

    tearDown(() {
      if (tempDir.existsSync()) tempDir.deleteSync(recursive: true);
    });

    test('saveDraft, loadDraft, and clearDraft roundtrip cleanly', () async {
      expect(await service.loadDraft('ets2024_test01'), isNull);

      final draft = ExamDraft(
        examId: 'ets2024_test01',
        selectedParts: const [5, 6],
        selectedAnswers: const {'q_101': 'A', 'q_102': 'C'},
        flaggedQuestionIds: const {'q_102'},
        currentIndex: 3,
        remainingSeconds: 1200,
        totalDurationSeconds: 1500,
        isUntimed: false,
        updatedAt: DateTime.utc(2027, 1, 1),
      );
      await service.saveDraft(draft);

      final loaded = await service.loadDraft('ets2024_test01');
      expect(loaded, isNotNull);
      expect(loaded!.selectedParts, equals([5, 6]));
      expect(loaded.selectedAnswers, equals({'q_101': 'A', 'q_102': 'C'}));
      expect(loaded.flaggedQuestionIds, equals({'q_102'}));
      expect(loaded.currentIndex, equals(3));
      expect(loaded.remainingSeconds, equals(1200));

      await service.clearDraft('ets2024_test01');
      expect(await service.loadDraft('ets2024_test01'), isNull);
    });
  });
}
