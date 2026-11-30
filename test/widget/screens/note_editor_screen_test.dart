import 'dart:io';

import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:flanki/core/database/database_service.dart';
import 'package:flanki/core/database/media_storage_service.dart';
import 'package:flanki/core/localization/shadcn_localizations_vi.dart';
import 'package:flanki/core/models/deck.dart';
import 'package:flanki/core/theme/app_tokens.dart';
import 'package:flanki/core/widgets/audio_play_button.dart';
import 'package:flanki/features/editor/providers/note_editor_notifier.dart';
import 'package:flanki/features/editor/ui/note_editor_screen.dart';
import 'package:flanki/features/editor/ui/widgets/deck_picker_dropdown.dart';
import 'package:material_ui/material_ui.dart' as m;
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:shadcn_flutter/shadcn_flutter.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory tempDir;

  setUp(() async {
    tempDir = Directory.systemTemp.createTempSync('flanki_editor_test_');
    await DatabaseService.instance.init(
      customPath: '${tempDir.path}/test_editor.db',
    );
  });

  tearDown(() async {
    await DatabaseService.instance.close();
    try {
      if (tempDir.existsSync()) {
        tempDir.deleteSync(recursive: true);
      }
    } catch (_) {}
  });

  Widget createTestWidget() {
    return const ProviderScope(
      child: ShadcnApp(
        localizationsDelegates: [AppLocalizations.delegate],
        home: NoteEditorScreen(),
      ),
    );
  }

  testWidgets(
    'NoteEditorScreen desktop layout renders two columns when width >= 800',
    (tester) async {
      tester.view.physicalSize = const Size(1200, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      // Verify Title and Save button
      expect(find.text('Add New Card'), findsOneWidget);
      expect(find.text('Save card'), findsOneWidget);
      expect(find.text('Ctrl/⌘ + ↵'), findsOneWidget);

      // Verify desktop note type options
      expect(find.byType(NoteEditorScreen), findsOneWidget);
      expect(find.text('Basic'), findsOneWidget);
      expect(find.text('Cloze'), findsOneWidget);
      expect(find.text('Reversed'), findsOneWidget);
    },
  );

  testWidgets('NoteEditorScreen mobile layout renders when width < 800', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(createTestWidget());
    await tester.pumpAndSettle();

    // Verify components still render on mobile
    expect(find.text('Add New Card'), findsOneWidget);
    expect(find.text('Save card'), findsOneWidget);
    expect(find.text('Basic'), findsOneWidget);
  });

  testWidgets(
    'Mobile Stitch editor supports Cloze insertion, live metrics, deck modal, tags, and keep switch',
    (tester) async {
      await DatabaseService.instance.saveDeck(
        const DeckModel(
          id: 'deck_ielts',
          title: 'Từ vựng IELTS 7.5+',
          description: 'Academic & Collocations',
          totalCount: 145,
        ),
      );
      await DatabaseService.instance.saveDeck(
        const DeckModel(
          id: 'deck_jlpt',
          title: 'JLPT N2',
          description: 'Kanji',
          totalCount: 320,
        ),
      );

      const size = Size(390, 844);
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(
        ProviderScope(
          child: ShadcnApp(
            locale: const Locale('vi'),
            localizationsDelegates: const [
              AppLocalizations.delegate,
              ShadcnLocalizationsViDelegate(),
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: AppLocalizations.supportedLocales,
            theme: const ThemeData(
              colorScheme: ColorSchemes.lightZinc,
              radius: 0.5,
            ),
            builder: (context, inner) => MediaQuery(
              data: const MediaQueryData(size: size),
              child: m.Theme(
                data: m.ThemeData(extensions: const [AppColorsExtension.light]),
                child: inner ?? const SizedBox.shrink(),
              ),
            ),
            home: const NoteEditorScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Switch to Cloze note type
      await tester.tap(find.text('Cloze'));
      await tester.pumpAndSettle();
      expect(find.text('+ Cloze'), findsOneWidget);
      expect(find.text('0 thẻ Cloze'), findsOneWidget);

      // Insert a cloze placeholder
      await tester.tap(find.text('+ Cloze'));
      await tester.pumpAndSettle();
      expect(find.text('1 thẻ Cloze'), findsOneWidget);

      // Open deck picker modal and switch deck
      await tester.tap(find.byType(DeckPickerDropdown));
      await tester.pumpAndSettle();
      expect(find.text('Chọn bộ thẻ'), findsOneWidget);
      await tester.tap(find.text('JLPT N2').last);
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: find.byType(DeckPickerDropdown),
          matching: find.text('JLPT N2'),
        ),
        findsOneWidget,
      );

      // Scroll down to tags & keep toggle
      await tester.drag(
        find.byType(SingleChildScrollView),
        const Offset(0, -300),
      );
      await tester.pumpAndSettle();

      // Add and remove tag
      final tagField = find.widgetWithText(
        TextField,
        'Thêm tag (ví dụ: toeic, grammar)...',
      );
      await tester.enterText(tagField, 'academic');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(find.text('academic'), findsOneWidget);

      // Toggle keep deck & tags switch and save card (keeps editor open & preserves tags)
      await tester.tap(find.text('Giữ lại bộ thẻ và tags cho thẻ tiếp theo'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Lưu thẻ'));
      await tester.pumpAndSettle();

      expect(find.text('0 thẻ Cloze'), findsOneWidget);
      expect(find.text('academic'), findsOneWidget);
      expect(find.text('JLPT N2'), findsOneWidget);
      await tester.pump(const Duration(seconds: 6));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Editor attaches image/audio previews, persists Anki media tags, and clears on save',
    (tester) async {
      await MediaStorageService.instance.init(
        customPath: '${tempDir.path}/media',
      );
      await DatabaseService.instance.saveDeck(
        const DeckModel(id: 'deck_media', title: 'Media Deck', totalCount: 0),
      );

      const size = Size(390, 844);
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      late ProviderContainer container;
      await tester.pumpWidget(
        ProviderScope(
          child: Consumer(
            builder: (context, ref, child) {
              container = ProviderScope.containerOf(context);
              return ShadcnApp(
                locale: const Locale('vi'),
                localizationsDelegates: const [
                  AppLocalizations.delegate,
                  ShadcnLocalizationsViDelegate(),
                  GlobalMaterialLocalizations.delegate,
                  GlobalWidgetsLocalizations.delegate,
                  GlobalCupertinoLocalizations.delegate,
                ],
                supportedLocales: AppLocalizations.supportedLocales,
                theme: const ThemeData(
                  colorScheme: ColorSchemes.lightZinc,
                  radius: 0.5,
                ),
                builder: (context, inner) => MediaQuery(
                  data: const MediaQueryData(size: size),
                  child: m.Theme(
                    data: m.ThemeData(
                      extensions: const [AppColorsExtension.light],
                    ),
                    child: inner ?? const SizedBox.shrink(),
                  ),
                ),
                home: const NoteEditorScreen(),
              );
            },
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Media import toolbar buttons exist for both Front and Back
      expect(find.byIcon(LucideIcons.volume2), findsNWidgets(2));
      expect(find.byIcon(LucideIcons.image), findsNWidgets(2));

      // Attach image & audio via notifier (simulating FilePicker result)
      final notifier = container.read(noteEditorProvider.notifier);
      notifier.addFrontImage('sample_front.png');
      notifier.addBackAudio('sample_back.mp3');
      notifier.toggleKeepDeckAndTags(true);
      await tester.pumpAndSettle();

      expect(find.byType(AudioPlayButton), findsOneWidget);
      expect(find.text('sample_back.mp3'), findsOneWidget);

      await tester.tap(find.text('Lưu thẻ'));
      await tester.pumpAndSettle();

      final savedCards = DatabaseService.instance.getAllCards();
      expect(savedCards, hasLength(1));
      expect(savedCards.first.front, contains('<img src="sample_front.png">'));
      expect(savedCards.first.back, contains('[sound:sample_back.mp3]'));

      // Media attachments cleared after save
      expect(find.text('sample_back.mp3'), findsNothing);
      await tester.pump(const Duration(seconds: 6));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    },
  );
}
