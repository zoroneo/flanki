import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flanki/core/database/app_database.dart';
import 'package:flanki/core/database/database_service.dart';
import 'package:flanki/features/grammar/data/grammar_repository.dart';
import 'package:flanki/features/grammar/models/grammar_models.dart';
import 'package:flanki/features/grammar/providers/grammar_session_notifier.dart';

GrammarUnit _buildSampleUnit() {
  const ex1 = GrammarExercise(
    id: 'ml_ex_1',
    type: GrammarExerciseType.choice,
    difficulty: GrammarDifficulty.recognition,
    prompt: 'She ___ yesterday.',
    options: ['went', 'goes'],
    correctAnswer: 'went',
    explanation: GrammarExplanation(
      translation: 'Cô ấy đã đi hôm qua.',
      keySignal: 'yesterday',
      rule: 'Dùng quá khứ đơn.',
      whyCorrect: 'Có mốc yesterday.',
    ),
  );
  const ex2 = GrammarExercise(
    id: 'ml_ex_2',
    type: GrammarExerciseType.choice,
    difficulty: GrammarDifficulty.analysis,
    prompt: 'They ___ here since 2020.',
    options: ['have worked', 'worked', 'work', 'will work'],
    correctAnswer: 'have worked',
    explanation: GrammarExplanation(
      translation: 'Họ đã làm việc ở đây từ năm 2020.',
      keySignal: 'since 2020',
      rule: 'Dùng hiện tại hoàn thành.',
      whyCorrect: 'Có mốc since 2020.',
    ),
  );
  return const GrammarUnit(
    unitId: 'unit-ml-test',
    title: 'Unit Test: Micro Lessons',
    category: GrammarCategory.tenses,
    level: GrammarLevel.foundation,
    coreConcept: 'Nội dung test.',
    formulas: {'Quá khứ đơn': 'S + V2/ed'},
    commonTraps: [],
    microLessons: [
      GrammarMicroLesson(
        id: 'unit-ml-test-ml-01',
        title: 'Chặng 1',
        summary: 'Tóm tắt chặng 1.',
        example: 'She went yesterday.',
        exampleBreakdown: 'She + went + yesterday.',
        tip: 'Thấy yesterday dùng V2/ed.',
        exerciseIds: ['ml_ex_1', 'ml_ex_2'],
      ),
    ],
    exercises: [ex1, ex2],
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('All 25 grammar JSON assets micro-lessons integrity', () {
    test('deserialize cleanly with valid microLessons and exerciseIds', () {
      final dir = Directory('assets/data/grammar');
      final files = dir
          .listSync()
          .whereType<File>()
          .where((f) => f.path.endsWith('.json'))
          .toList()
        ..sort((a, b) => a.path.compareTo(b.path));

      expect(files.length, equals(25));
      for (final file in files) {
        final jsonMap = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
        final unit = GrammarUnit.fromJson(jsonMap);
        expect(unit.microLessons, isNotEmpty, reason: '${unit.unitId} missing microLessons');
        expect(
          unit.extraGuides.containsKey('microLessons'),
          isFalse,
          reason: 'microLessons must not leak into extraGuides',
        );
        final allIds = unit.exercises.map((e) => e.id).toSet();
        for (final ml in unit.microLessons) {
          expect(ml.exerciseIds, isNotEmpty);
          for (final eid in ml.exerciseIds) {
            expect(allIds.contains(eid), isTrue, reason: 'Missing $eid in ${unit.unitId}');
          }
          expect(unit.exercisesForLesson(ml).length, equals(ml.exerciseIds.length));
        }
      }
    });
  });

  group('GrammarMicroLesson Soft Mastery Gate & Repository helpers', () {
    late AppDatabase db;
    late DatabaseService dbService;
    late GrammarRepository repo;

    setUp(() async {
      db = AppDatabase(NativeDatabase.memory());
      dbService = DatabaseService.forTest(db);
      dbService.configureNodeId('ml_test_node');
      await dbService.init();
      repo = GrammarRepository(db);
      await repo.init();
    });

    tearDown(() async {
      repo.dispose();
      await dbService.close();
    });

    test('triggers inline retry round for missed questions and clears ghost on retry', () async {
      final unit = _buildSampleUnit();
      final lesson = unit.microLessons.first;
      final container = ProviderContainer(
        overrides: [
          grammarSessionNotifierProvider.overrideWith(
            () => GrammarSessionNotifier(repository: repo),
          ),
        ],
      );
      addTearDown(container.dispose);
      final notifier = container.read(grammarSessionNotifierProvider.notifier);

      notifier.startMicroLessonSession(unit, lesson);
      expect(container.read(grammarSessionNotifierProvider).exercises.length, equals(2));
      expect(container.read(grammarSessionNotifierProvider).isRetryRound, isFalse);

      // Q1 correct
      notifier.selectAnswer('went');
      expect(await notifier.submitAnswer(), isTrue);
      notifier.nextQuestion();

      // Q2 wrong -> queued into retryQueue
      notifier.selectAnswer('worked');
      expect(await notifier.submitAnswer(), isFalse);
      expect(container.read(grammarSessionNotifierProvider).retryQueue.length, equals(1));
      expect(repo.isMicroLessonCompleted(unit.unitId, lesson), isFalse);

      // Advancing past last question starts immediate retry round (Soft Mastery Gate)
      notifier.nextQuestion();
      final retryState = container.read(grammarSessionNotifierProvider);
      expect(retryState.isFinished, isFalse);
      expect(retryState.isRetryRound, isTrue);
      expect(retryState.exercises.length, equals(1));
      expect(retryState.currentExercise?.id, equals('ml_ex_2'));

      // Retry Q2 correctly -> clears Ghost, completes lesson
      notifier.selectAnswer('have worked');
      expect(await notifier.submitAnswer(), isTrue);
      notifier.nextQuestion();

      expect(container.read(grammarSessionNotifierProvider).isFinished, isTrue);
      expect(repo.isMicroLessonCompleted(unit.unitId, lesson), isTrue);
      expect(repo.countCompletedMicroLessons(unit), equals(1));
    });

    test('skipMicroLesson finishes cleanly with wasSkipped=true', () {
      final unit = _buildSampleUnit();
      final container = ProviderContainer(
        overrides: [
          grammarSessionNotifierProvider.overrideWith(
            () => GrammarSessionNotifier(repository: repo),
          ),
        ],
      );
      addTearDown(container.dispose);
      final notifier = container.read(grammarSessionNotifierProvider.notifier);

      notifier.startMicroLessonSession(unit, unit.microLessons.first);
      notifier.skipMicroLesson();

      final endState = container.read(grammarSessionNotifierProvider);
      expect(endState.isFinished, isTrue);
      expect(endState.wasSkipped, isTrue);
      expect(endState.retryQueue, isEmpty);
    });

    test('getNextRecommendedUnit returns first incomplete non-reference unit', () async {
      final u1 = _buildSampleUnit();
      final u2 = GrammarUnit(
        unitId: 'unit-ml-test-2',
        title: 'Unit 2',
        category: GrammarCategory.voice,
        level: GrammarLevel.foundation,
        coreConcept: 'Nội dung 2.',
        formulas: const {},
        commonTraps: const [],
        exercises: u1.exercises,
      );
      expect(repo.getNextRecommendedUnit([u2, u1])?.unitId, equals(u1.unitId));

      final now = DateTime.now().toUtc();
      for (final ex in u1.exercises) {
        await repo.saveProgress(
          GrammarProgressModel(
            unitId: u1.unitId,
            exerciseId: ex.id,
            isCompleted: true,
            isGhost: false,
            updatedAt: now,
          ),
        );
      }
      expect(repo.getNextRecommendedUnit([u2, u1])?.unitId, equals(u2.unitId));
    });
  });
}
