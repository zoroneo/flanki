import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart';

import 'package:flanki/core/database/app_database.dart';
import 'package:flanki/core/database/database_service.dart';
import 'package:flanki/core/models/exam_models.dart';
import 'package:flanki/core/services/exam_media_helper.dart';
import 'package:flanki/features/exam/ui/widgets/exam_media_widgets.dart';
import 'package:flanki/features/exam/ui/widgets/exam_question_cards.dart';
import 'package:flanki/l10n/generated/app_localizations.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Exam Media & image_url Integration Tests', () {
    test(
      'ExamMediaHelper avoids filename collisions and extracts all keys',
      () {
        expect(
          ExamMediaHelper.localCacheFilename('toeic/ets2023/audio/test_01.mp3'),
          isNot(
            equals(
              ExamMediaHelper.localCacheFilename(
                'toeic/ets2024/audio/test_01.mp3',
              ),
            ),
          ),
        );

        final keys = ExamMediaHelper.extractMediaKeys([
          const ExamQuestionModel(
            id: 'q1',
            examId: 'e1',
            sectionId: 's1',
            questionNumber: 1,
            questionText: 'Look at the picture.',
            audioUrl: 'toeic/ets2024/audio/test_01.mp3',
            imageUrl: 'toeic/ets2024/images/q1.webp',
            options: [ExamQuestionOption(id: 'A', text: '(Audio)')],
            correctAnswer: 'A',
          ),
          const ExamQuestionModel(
            id: 'q151',
            examId: 'e1',
            sectionId: 's2',
            questionNumber: 151,
            questionText: 'What is shown?',
            contextPassage:
                'Notice:\n![Image](toeic/ets2024/images/chart.webp)',
            options: [ExamQuestionOption(id: 'A', text: 'Opt A')],
            correctAnswer: 'A',
          ),
        ]);

        expect(
          keys,
          containsAll([
            'toeic/ets2024/audio/test_01.mp3',
            'toeic/ets2024/images/q1.webp',
            'toeic/ets2024/images/chart.webp',
          ]),
        );

        expect(
          ExamMediaHelper.stripMediaFragment(
            'toeic/ets2024/audio/test_01.mp3#t=78,104',
          ),
          'toeic/ets2024/audio/test_01.mp3',
        );
        expect(
          ExamMediaHelper.localCacheFilename(
            'toeic/ets2024/audio/test_01.mp3#t=78,104',
          ),
          'toeic_ets2024_audio_test_01.mp3',
        );
        final parsedRange = ExamMediaHelper.parseAudioRange(
          'toeic/ets2024/audio/test_01.mp3#t=78,104',
        );
        expect(parsedRange, isNotNull);
        expect(parsedRange!.startSec, 78);
        expect(parsedRange.endSec, 104);

        final dedupKeys = ExamMediaHelper.extractMediaKeys([
          const ExamQuestionModel(
            id: 'q1',
            examId: 'e1',
            sectionId: 's1',
            questionNumber: 1,
            questionText: 'Q1',
            audioUrl: 'toeic/ets2024/audio/test_01.mp3#t=10,30',
            options: [ExamQuestionOption(id: 'A', text: '(Audio)')],
            correctAnswer: 'A',
          ),
          const ExamQuestionModel(
            id: 'q2',
            examId: 'e1',
            sectionId: 's1',
            questionNumber: 2,
            questionText: 'Q2',
            audioUrl: 'toeic/ets2024/audio/test_01.mp3#t=31,55',
            options: [ExamQuestionOption(id: 'A', text: '(Audio)')],
            correctAnswer: 'A',
          ),
        ]);
        expect(dedupKeys, equals({'toeic/ets2024/audio/test_01.mp3'}));
      },
    );

    test(
      'Drift ExamQuestions persists and retrieves imageUrl roundtrip',
      () async {
        final db = AppDatabase(NativeDatabase.memory());
        final dbService = DatabaseService.forTest(db);
        await dbService.init();

        final now = DateTime.now().toUtc();
        await dbService.saveExamPaperWithQuestions(
          ExamPaperModel(
            id: 'toeic_test_01',
            title: 'ETS 2024 Test 01',
            category: ExamCategory.toeic,
            level: '750+',
            createdAt: now,
            updatedAt: now,
          ),
          const [
            ExamSectionModel(
              id: 'toeic_test_01_lc',
              examId: 'toeic_test_01',
              title: 'LC',
            ),
          ],
          const [
            ExamQuestionModel(
              id: 'q1',
              examId: 'toeic_test_01',
              sectionId: 'toeic_test_01_lc',
              questionNumber: 1,
              questionText: 'Look at the picture.',
              audioUrl: 'toeic/ets2024/audio/test_01.mp3',
              imageUrl: 'toeic/ets2024/images/p1.webp',
              options: [ExamQuestionOption(id: 'A', text: '(Audio)')],
              correctAnswer: 'A',
            ),
          ],
        );

        final qs = await dbService.getExamQuestions('toeic_test_01');
        expect(qs.length, equals(1));
        expect(qs.first.imageUrl, equals('toeic/ets2024/images/p1.webp'));
        expect(qs.first.audioUrl, equals('toeic/ets2024/audio/test_01.mp3'));

        final byIds = await dbService.getExamQuestionsByIds(['q1']);
        expect(byIds['q1']?.imageUrl, equals('toeic/ets2024/images/p1.webp'));

        await dbService.close();
      },
    );

    testWidgets('ExamPassageCard renders Markdown tables and bold text', (
      tester,
    ) async {
      const passage = '**MEMO**\n| Item | Qty |\n|---|---|\n| Pens | 3 |';
      await tester.pumpWidget(
        const ShadcnApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            child: SingleChildScrollView(
              child: ExamPassageCard(passage: passage),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(ExamRichText), findsOneWidget);
      expect(find.textContaining('MEMO', findRichText: true), findsOneWidget);
      expect(find.textContaining('Pens', findRichText: true), findsOneWidget);
    });
  });
}
