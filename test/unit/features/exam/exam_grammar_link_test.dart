import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flanki/core/database/app_database.dart';
import 'package:flanki/core/database/database_service.dart';
import 'package:flanki/core/sync/supabase_sync_engine.dart';
import 'package:flanki/features/exam/models/exam_models.dart';
import 'package:flanki/features/exam/ui/widgets/exam_weak_grammar_card.dart';
import 'package:flanki/features/grammar/models/grammar_models.dart';
import 'package:flanki/router/app_router.dart';

import '../../../helpers/virtual_sync_cluster.dart';

class _FakeExamCatalogRpc extends MockSupabaseCloudHub {
  List<Map<String, dynamic>> catalogRows = [];
  Map<String, Map<String, dynamic>> paperDetailsById = {};
  final List<String> downloadedIds = [];

  @override
  Future<dynamic> rpc(String fn, {Map<String, dynamic>? params}) async {
    if (fn == 'fetch_exam_catalog') {
      return catalogRows;
    }
    if (fn == 'download_exam_paper') {
      final id = params?['p_exam_id'] as String? ?? '';
      downloadedIds.add(id);
      return paperDetailsById[id] ?? <String, dynamic>{};
    }
    return super.rpc(fn, params: params);
  }
}

GrammarUnit _unit(String id, String title, List<String> lessonIds) {
  return GrammarUnit(
    unitId: id,
    title: title,
    category: GrammarCategory.tenses,
    level: GrammarLevel.foundation,
    coreConcept: 'Core concept',
    formulas: const {},
    commonTraps: const [],
    exercises: const [],
    microLessons: [
      for (final lid in lessonIds)
        GrammarMicroLesson(id: lid, title: 'Lesson $lid', summary: 'Summary'),
    ],
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('computeWeakGrammarRecommendations', () {
    final units = [
      _unit('unit-01-tenses', 'Tenses', ['u1-ml-01', 'u1-ml-02']),
      _unit('unit-02-passive-voice', 'Passive', ['u2-ml-01']),
      _unit('unit-04-personal-reflexive-pronouns', 'Pronouns', ['u4-ml-01']),
      _unit('unit-12-prepositions', 'Prepositions', ['u12-ml-01']),
    ];

    test('groups wrong/unanswered questions, orders desc, caps at top 3', () {
      final questions = [
        for (var i = 1; i <= 3; i++)
          ExamQuestionModel(
            id: 't_$i',
            examId: 'e1',
            sectionId: 's1',
            questionNumber: 100 + i,
            questionText: 'Q',
            options: const [],
            correctAnswer: 'A',
            grammarUnitId: 'unit-01-tenses',
            grammarLessonId: 'u1-ml-01',
          ),
        for (var i = 1; i <= 2; i++)
          ExamQuestionModel(
            id: 'p_$i',
            examId: 'e1',
            sectionId: 's1',
            questionNumber: 110 + i,
            questionText: 'Q',
            options: const [],
            correctAnswer: 'B',
            grammarUnitId: 'unit-02-passive-voice',
            grammarLessonId: 'u2-ml-01',
          ),
        const ExamQuestionModel(
          id: 'pr_1',
          examId: 'e1',
          sectionId: 's1',
          questionNumber: 120,
          questionText: 'Q',
          options: [],
          correctAnswer: 'C',
          grammarUnitId: 'unit-04-personal-reflexive-pronouns',
          grammarLessonId: 'u4-ml-01',
        ),
        const ExamQuestionModel(
          id: 'prep_1',
          examId: 'e1',
          sectionId: 's1',
          questionNumber: 121,
          questionText: 'Q',
          options: [],
          correctAnswer: 'D',
          grammarUnitId: 'unit-12-prepositions',
          grammarLessonId: 'u12-ml-01',
        ),
        const ExamQuestionModel(
          id: 'right_1',
          examId: 'e1',
          sectionId: 's1',
          questionNumber: 122,
          questionText: 'Q',
          options: [],
          correctAnswer: 'A',
          grammarUnitId: 'unit-12-prepositions',
          grammarLessonId: 'u12-ml-01',
        ),
        const ExamQuestionModel(
          id: 'no_tag',
          examId: 'e1',
          sectionId: 's1',
          questionNumber: 150,
          questionText: 'Q',
          options: [],
          correctAnswer: 'A',
        ),
      ];

      final sub = ExamSubmissionModel(
        id: 'sub1',
        examId: 'e1',
        score: 0,
        totalCorrect: 1,
        totalQuestions: questions.length,
        durationSeconds: 60,
        answers: const {
          't_1': 'B', // wrong
          't_2': '', // unanswered -> counts as missed
          // t_3 omitted -> counts as missed
          'p_1': 'A', // wrong
          'p_2': 'C', // wrong
          'pr_1': 'A', // wrong
          'prep_1': 'A', // wrong
          'right_1': 'A', // correct -> ignored
          'no_tag': 'B', // null grammarUnitId -> ignored
        },
        submittedAt: DateTime(2027),
      );

      final recs = computeWeakGrammarRecommendations(
        questions: questions,
        submission: sub,
        units: units,
      );

      expect(recs.length, 3);
      expect(recs[0].unit.unitId, 'unit-01-tenses');
      expect(recs[0].lesson?.id, 'u1-ml-01');
      expect(recs[0].wrongCount, 3);
      expect(
        recs[0].targetRoute,
        AppRoutes.grammarPractice('unit-01-tenses', lessonId: 'u1-ml-01'),
      );
      expect(recs[1].unit.unitId, 'unit-02-passive-voice');
      expect(recs[1].wrongCount, 2);
      // Tie between unit-04 and unit-12 broken alphabetically by unitId
      expect(recs[2].unit.unitId, 'unit-04-personal-reflexive-pronouns');
      expect(recs[2].wrongCount, 1);
    });

    test('falls back to theory route when lessonId is null or invalid', () {
      const questions = [
        ExamQuestionModel(
          id: 'q1',
          examId: 'e1',
          sectionId: 's1',
          questionNumber: 101,
          questionText: 'Q',
          options: [],
          correctAnswer: 'A',
          grammarUnitId: 'unit-01-tenses',
          grammarLessonId: 'missing-lesson',
        ),
      ];
      final sub = ExamSubmissionModel(
        id: 'sub1',
        examId: 'e1',
        score: 0,
        totalCorrect: 0,
        totalQuestions: 1,
        durationSeconds: 10,
        answers: const {'q1': 'B'},
        submittedAt: DateTime(2027),
      );

      final recs = computeWeakGrammarRecommendations(
        questions: questions,
        submission: sub,
        units: units,
      );

      expect(recs.length, 1);
      expect(recs[0].lesson, isNull);
      expect(recs[0].targetRoute, AppRoutes.grammarTheory('unit-01-tenses'));
    });
  });

  group('ExamDao + auto-refresh version bump', () {
    late AppDatabase db;
    late DatabaseService dbService;
    late _FakeExamCatalogRpc rpc;
    late SupabaseSyncEngine syncEngine;

    setUp(() async {
      db = AppDatabase(NativeDatabase.memory());
      dbService = DatabaseService.forTest(db);
      dbService.configureNodeId('test_grammar_link_node');
      await dbService.init();
      rpc = _FakeExamCatalogRpc();
      syncEngine = SupabaseSyncEngine(rpcClient: rpc, dbService: dbService);
    });

    tearDown(() async {
      await dbService.close();
    });

    test('persists and reads grammarUnitId and grammarLessonId', () async {
      final now = DateTime(2027);
      await dbService.saveExamPaperWithQuestions(
        ExamPaperModel(
          id: 'toeic_01',
          title: 'TOEIC 01',
          category: ExamCategory.toeic,
          version: 1,
          isDownloaded: true,
          createdAt: now,
          updatedAt: now,
        ),
        const [
          ExamSectionModel(id: 'toeic_01_rc', examId: 'toeic_01', title: 'RC'),
        ],
        const [
          ExamQuestionModel(
            id: 'q101',
            examId: 'toeic_01',
            sectionId: 'toeic_01_rc',
            questionNumber: 101,
            questionText: 'Prompt',
            options: [ExamQuestionOption(id: 'A', text: 'opt')],
            correctAnswer: 'A',
            grammarUnitId: 'unit-01-tenses',
            grammarLessonId: 'unit-01-tenses-ml-01',
          ),
        ],
      );

      final qs = await dbService.getExamQuestions('toeic_01');
      expect(qs.single.grammarUnitId, 'unit-01-tenses');
      expect(qs.single.grammarLessonId, 'unit-01-tenses-ml-01');

      final byId = await dbService.getExamQuestionsByIds(['q101']);
      expect(byId['q101']?.grammarUnitId, 'unit-01-tenses');
      expect(byId['q101']?.grammarLessonId, 'unit-01-tenses-ml-01');
    });

    test(
      'fetchExamCatalogOnline auto-refreshes downloaded exam on version bump and keeps submissions/wrongs',
      () async {
        final now = DateTime(2027);
        final localPaper = ExamPaperModel(
          id: 'toeic_02',
          title: 'TOEIC 02',
          category: ExamCategory.toeic,
          version: 1,
          isDownloaded: true,
          createdAt: now,
          updatedAt: now,
        );
        await dbService.saveExamPaperWithQuestions(
          localPaper,
          const [
            ExamSectionModel(
              id: 'toeic_02_rc',
              examId: 'toeic_02',
              title: 'RC',
            ),
          ],
          const [
            ExamQuestionModel(
              id: 'q201',
              examId: 'toeic_02',
              sectionId: 'toeic_02_rc',
              questionNumber: 101,
              questionText: 'Old',
              options: [ExamQuestionOption(id: 'A', text: 'opt')],
              correctAnswer: 'A',
            ),
          ],
        );

        await dbService.submitExamResult(
          ExamSubmissionModel(
            id: 'sub_keep',
            examId: 'toeic_02',
            score: 0,
            totalCorrect: 0,
            totalQuestions: 1,
            durationSeconds: 30,
            answers: const {'q201': 'B'},
            submittedAt: now,
          ),
          [
            WrongQuestionModel(
              id: 'wrong_keep',
              examId: 'toeic_02',
              questionId: 'q201',
              userAnswer: 'B',
              createdAt: now,
              updatedAt: now,
            ),
          ],
          markOutbox: false,
        );

        final remotePaperJson = localPaper.copyWith(version: 2).toJson();
        rpc.catalogRows = [remotePaperJson];
        rpc.paperDetailsById = {
          'toeic_02': {
            'paper': remotePaperJson,
            'sections': const [
              ExamSectionModel(
                id: 'toeic_02_rc',
                examId: 'toeic_02',
                title: 'RC',
              ),
            ].map((s) => s.toJson()).toList(),
            'questions': const [
              ExamQuestionModel(
                id: 'q201',
                examId: 'toeic_02',
                sectionId: 'toeic_02_rc',
                questionNumber: 101,
                questionText: 'Updated',
                options: [ExamQuestionOption(id: 'A', text: 'opt')],
                correctAnswer: 'A',
                grammarUnitId: 'unit-02-passive-voice',
                grammarLessonId: 'unit-02-passive-voice-ml-02',
              ),
            ].map((q) => q.toJson()).toList(),
          },
        };

        await syncEngine.fetchExamCatalogOnline();

        expect(rpc.downloadedIds, ['toeic_02']);
        final refreshed = await dbService.getExamQuestions('toeic_02');
        expect(refreshed.single.grammarUnitId, 'unit-02-passive-voice');
        expect(refreshed.single.grammarLessonId, 'unit-02-passive-voice-ml-02');

        final subs = await dbService.getExamSubmissions('toeic_02');
        expect(subs.map((s) => s.id), ['sub_keep']);
        final wrongs = await dbService.getWrongQuestions(examId: 'toeic_02');
        expect(wrongs.map((w) => w.id), ['wrong_keep']);
      },
    );
  });
}
