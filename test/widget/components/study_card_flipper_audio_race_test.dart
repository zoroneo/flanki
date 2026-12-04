import 'dart:async';
import 'dart:io';

import 'package:audioplayers/audioplayers.dart';
import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' as m
    show GlobalMaterialLocalizations, Theme, ThemeData;
import 'package:path/path.dart' as p;
import 'package:shadcn_flutter/shadcn_flutter.dart';

import 'package:flanki/core/database/media_storage_service.dart';
import 'package:flanki/core/localization/shadcn_localizations_vi.dart';
import 'package:flanki/core/models/card.dart';
import 'package:flanki/core/services/card_audio_service.dart';
import 'package:flanki/core/theme/app_colors_extension.dart';
import 'package:flanki/features/study/ui/widgets/study_card_gesture_area.dart';
import 'package:flanki/features/study/ui/widgets/study_card_views.dart';
import 'package:flanki/l10n/generated/app_localizations.dart';

class _RecordingAudioPlayer extends Fake implements AudioPlayer {
  final completeCtrl = StreamController<void>.broadcast();
  final stateCtrl = StreamController<PlayerState>.broadcast();
  final posCtrl = StreamController<Duration>.broadcast();
  final List<String> playedPaths = [];
  int stopCalls = 0;

  @override
  Stream<void> get onPlayerComplete => completeCtrl.stream;

  @override
  Stream<PlayerState> get onPlayerStateChanged => stateCtrl.stream;

  @override
  Stream<Duration> get onPositionChanged => posCtrl.stream;

  @override
  Future<void> stop() async {
    stopCalls++;
  }

  @override
  Future<void> play(
    Source source, {
    double? volume,
    double? balance,
    AudioContext? ctx,
    Duration? position,
    PlayerMode? mode,
  }) async {
    if (source is DeviceFileSource) {
      playedPaths.add(p.basename(source.path));
    } else {
      playedPaths.add(source.toString());
    }
  }

  @override
  Future<void> dispose() async {
    await completeCtrl.close();
    await stateCtrl.close();
    await posCtrl.close();
  }
}

Widget _wrapStudyCard({
  required CardModel card,
  required bool isFlipped,
}) {
  return ShadcnApp(
    theme: const ThemeData(colorScheme: ColorSchemes.lightZinc, radius: 0.5),
    locale: const Locale('vi'),
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: const [
      AppLocalizations.delegate,
      ShadcnLocalizationsViDelegate(),
      m.GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    builder: (context, inner) => MediaQuery(
      data: const MediaQueryData(size: Size(400, 700)),
      child: m.Theme(
        data: m.ThemeData(extensions: const [AppColorsExtension.light]),
        child: inner ?? const SizedBox.shrink(),
      ),
    ),
    home: Scaffold(
      child: SizedBox(
        width: 400,
        height: 600,
        child: StudyCardGestureArea(
          currentCard: card,
          deckTitle: 'TOEIC Test',
          isFlipped: isFlipped,
          isWhiteboardOpen: false,
          typedAnswer: '',
          onAnswerChanged: (_) {},
          onSubmitAnswer: () {},
          cardHorizontalPadding: 16,
          onSwipeRate: (_) {},
          quickFocusTagOffset: null,
          onQuickFocusTagOffsetChanged: (_) {},
        ),
      ),
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tempMediaDir;

  setUp(() async {
    tempMediaDir = await Directory.systemTemp.createTemp('flanki_flip_audio_');
    await MediaStorageService.instance.init(customPath: tempMediaDir.path);
    File(p.join(tempMediaDir.path, 'card_a_front.mp3')).writeAsBytesSync([1]);
    File(p.join(tempMediaDir.path, 'card_a_back.mp3')).writeAsBytesSync([2]);
    File(p.join(tempMediaDir.path, 'card_b_front.mp3')).writeAsBytesSync([3]);
  });

  tearDown(() async {
    CardAudioService.resetInstance();
    if (tempMediaDir.existsSync()) {
      tempMediaDir.deleteSync(recursive: true);
    }
  });

  testWidgets(
    'transitioning from flipped Card A to Card B does not replay Card A front audio during AnimatedSwitcher exit',
    (WidgetTester tester) async {
      final player = _RecordingAudioPlayer();
      final audioService = CardAudioService.forTest(player: player);
      CardAudioService.setMockInstance(audioService);

      const cardA = CardModel(
        id: 'card_a',
        deckId: 'deck_1',
        front: '<b>alpha</b><br>[sound:card_a_front.mp3]',
        back: '<b>nghĩa A</b><br>[sound:card_a_back.mp3]',
      );
      const cardB = CardModel(
        id: 'card_b',
        deckId: 'deck_1',
        front: '<b>beta</b><br>[sound:card_b_front.mp3]',
        back: '<b>nghĩa B</b>',
      );

      // Mount Card A already flipped (CardBackView visible)
      await tester.pumpWidget(_wrapStudyCard(card: cardA, isFlipped: true));
      await tester.pumpAndSettle();
      expect(find.byType(CardBackView), findsOneWidget);
      expect(player.playedPaths, equals(['card_a_back.mp3']));

      // User rates Card A -> stop() + switch to Card B unflipped
      player.playedPaths.clear();
      await audioService.stop();
      await tester.pumpWidget(_wrapStudyCard(card: cardB, isFlipped: false));
      // Step through AnimatedSwitcher fade-out + fade-in animation frames
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pump(const Duration(milliseconds: 150));
      await tester.pumpAndSettle();

      expect(player.playedPaths, equals(['card_b_front.mp3']));
      expect(player.playedPaths.contains('card_a_front.mp3'), isFalse);
    },
  );
}
