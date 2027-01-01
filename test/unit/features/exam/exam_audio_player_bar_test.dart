import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart';

import 'package:flanki/core/localization/shadcn_localizations_vi.dart';
import 'package:flanki/features/exam/models/exam_models.dart';
import 'package:flanki/features/exam/models/wrong_notebook_state.dart';
import 'package:flanki/features/exam/ui/widgets/exam_audio_player_bar.dart';
import 'package:flanki/features/exam/ui/widgets/wrong_notebook_card.dart';
import 'package:flanki/l10n/generated/app_localizations.dart';

Widget _wrap(Widget child, {double width = 320}) {
  return ShadcnApp(
    locale: const Locale('vi'),
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: const [
      ...AppLocalizations.localizationsDelegates,
      ShadcnLocalizationsViDelegate(),
    ],
    home: Scaffold(
      child: Center(
        child: SizedBox(width: width, child: child),
      ),
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    // Stub audioplayers method channels so widget tests never hit MissingPluginException.
    const channels = [
      'xyz.luan/audioplayers.global',
      'xyz.luan/audioplayers',
    ];
    for (final name in channels) {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(MethodChannel(name), (call) async {
            if (call.method == 'create') return 1;
            return null;
          });
    }
  });

  group('ExamAudioClipWindow math', () {
    const range = (startSec: 97, endSec: 123);
    const totalDur = Duration(seconds: 2700);

    test('clipToRange scopes duration and position to fragment window', () {
      expect(
        ExamAudioClipWindow.displayDuration(range, true, totalDur),
        const Duration(seconds: 26),
      );
      expect(
        ExamAudioClipWindow.displayPosition(
          const Duration(seconds: 102),
          range,
          true,
          totalDur,
        ),
        const Duration(seconds: 5),
      );
      // Below range start clamps to 00:00
      expect(
        ExamAudioClipWindow.displayPosition(
          const Duration(seconds: 90),
          range,
          true,
          totalDur,
        ),
        Duration.zero,
      );
      // Beyond range end clamps to clip duration
      expect(
        ExamAudioClipWindow.displayPosition(
          const Duration(seconds: 140),
          range,
          true,
          totalDur,
        ),
        const Duration(seconds: 26),
      );
    });

    test('clampSeekTarget enforces [startSec, endSec] bounds for -5s/+5s', () {
      expect(
        ExamAudioClipWindow.clampSeekTarget(
          const Duration(seconds: 93),
          range,
          true,
          totalDur,
        ),
        const Duration(seconds: 97),
      );
      expect(
        ExamAudioClipWindow.clampSeekTarget(
          const Duration(seconds: 128),
          range,
          true,
          totalDur,
        ),
        const Duration(seconds: 123),
      );
    });

    test('full track mode ignores fragment window', () {
      expect(
        ExamAudioClipWindow.displayDuration(range, false, totalDur),
        totalDur,
      );
      expect(
        ExamAudioClipWindow.displayPosition(
          const Duration(seconds: 102),
          range,
          false,
          totalDur,
        ),
        const Duration(seconds: 102),
      );
    });
  });

  group('ExamAudioPlayerBar widget modes', () {
    testWidgets(
      'clipToRange shows 00:26 span, -5/+5 controls, cycles 0.8x-1.5x, no 320px overflow',
      (tester) async {
        await tester.pumpWidget(
          _wrap(
            const ExamAudioPlayerBar(
              audioUrl: 'toeic/ets2023/audio/test_01.mp3#t=97,123',
              clipToRange: true,
            ),
            width: 320,
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('00:00'), findsOneWidget);
        expect(find.text('00:26'), findsOneWidget);
        expect(find.text('-5'), findsOneWidget);
        expect(find.text('+5'), findsOneWidget);
        expect(find.text('1.0x'), findsOneWidget);

        await tester.tap(find.text('1.0x'));
        await tester.pump();
        expect(find.text('1.2x'), findsOneWidget);

        await tester.tap(find.text('1.2x'));
        await tester.pump();
        expect(find.text('1.5x'), findsOneWidget);

        await tester.tap(find.text('1.5x'));
        await tester.pump();
        expect(find.text('0.8x'), findsOneWidget);
      },
    );

    testWidgets(
      'isRealExamMode hides speed and -5/+5 controls and has no 320px overflow',
      (tester) async {
        await tester.pumpWidget(
          _wrap(
            const ExamAudioPlayerBar(
              audioUrl: 'toeic/ets2023/audio/test_01.mp3#t=97,123',
              clipToRange: true,
              isRealExamMode: true,
            ),
            width: 320,
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('-5'), findsNothing);
        expect(find.text('+5'), findsNothing);
        expect(find.text('1.0x'), findsNothing);
        expect(find.text('0.8x'), findsNothing);
      },
    );
  });

  group('WrongNotebookCard audio replay', () {
    WrongNotebookItem buildItem({String? audioUrl}) {
      final now = DateTime(2027);
      return WrongNotebookItem(
        wrong: WrongQuestionModel(
          id: 'w1',
          examId: 'toeic_01',
          questionId: 'q1',
          userAnswer: 'A',
          createdAt: now,
          updatedAt: now,
        ),
        question: ExamQuestionModel(
          id: 'q1',
          examId: 'toeic_01',
          sectionId: 'toeic_01_lc',
          questionNumber: 1,
          questionText: 'Part 1 photo question',
          audioUrl: audioUrl,
          options: const [
            ExamQuestionOption(id: 'A', text: 'A'),
            ExamQuestionOption(id: 'B', text: 'B'),
          ],
          correctAnswer: 'B',
        ),
        examTitle: 'ETS TOEIC 2024 - Test 01',
        repeatCount: 1,
      );
    }

    testWidgets('hides replay button when audioUrl is null', (tester) async {
      await tester.pumpWidget(
        _wrap(
          WrongNotebookCard(
            item: buildItem(audioUrl: null),
            onMarkStatus: (_) {},
          ),
          width: 360,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(ExamAudioPlayerBar), findsNothing);
      expect(find.text('Nghe lại'), findsNothing);
    });

    testWidgets('toggles ExamAudioPlayerBar when audioUrl is present', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          WrongNotebookCard(
            item: buildItem(
              audioUrl: 'toeic/ets2024/audio/test_01.mp3#t=97,123',
            ),
            onMarkStatus: (_) {},
          ),
          width: 360,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Nghe lại'), findsOneWidget);
      expect(find.byType(ExamAudioPlayerBar), findsNothing);

      await tester.tap(find.text('Nghe lại'));
      await tester.pumpAndSettle();
      expect(find.byType(ExamAudioPlayerBar), findsOneWidget);
      expect(find.text('00:26'), findsOneWidget);
    });
  });
}
