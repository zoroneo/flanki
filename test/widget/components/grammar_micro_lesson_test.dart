import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' as m
    show GlobalMaterialLocalizations, Theme, ThemeData;
import 'package:shadcn_flutter/shadcn_flutter.dart';

import 'package:flanki/core/localization/shadcn_localizations_vi.dart';
import 'package:flanki/core/theme/app_colors_extension.dart';
import 'package:flanki/features/grammar/data/grammar_repository.dart';
import 'package:flanki/features/grammar/models/grammar_models.dart';
import 'package:flanki/features/grammar/ui/widgets/grammar_example_audio_button.dart';
import 'package:flanki/features/grammar/ui/widgets/grammar_micro_lesson_list.dart';
import 'package:flanki/l10n/generated/app_localizations.dart';

class _FakeGrammarRepository extends Fake implements GrammarRepository {
  @override
  Stream<int> get changes => const Stream<int>.empty();

  @override
  bool isMicroLessonCompleted(String unitId, GrammarMicroLesson lesson) => false;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('GrammarMicroLessonList renders step cards without overflow on 320px mobile', (tester) async {
    tester.view.physicalSize = const Size(320, 740);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final repo = _FakeGrammarRepository();

    const unit = GrammarUnit(
      unitId: 'unit-01-tenses',
      title: 'Unit 01: Thì trong tiếng Anh',
      category: GrammarCategory.tenses,
      level: GrammarLevel.foundation,
      coreConcept: 'Lý thuyết ngắn gọn.',
      formulas: {},
      commonTraps: [],
      microLessons: [
        GrammarMicroLesson(
          id: 'unit-01-tenses-ml-01',
          title: 'Quá khứ đơn',
          summary: 'Dùng khi hành động đã kết thúc và có mốc thời gian rõ ràng.',
          example: 'She watched TV yesterday.',
          exampleBreakdown: 'She (cô ấy) + watched (đã xem) + yesterday (hôm qua).',
          tip: 'Thấy yesterday thì chọn V2/ed.',
          exerciseIds: ['q1', 'q2', 'q3', 'q4'],
        ),
        GrammarMicroLesson(
          id: 'unit-01-tenses-ml-02',
          title: 'Hiện tại hoàn thành',
          summary: 'Dùng khi hành động bắt đầu ở quá khứ và kéo dài đến hiện tại.',
          example: 'We have lived here since 2020.',
          exampleBreakdown: 'have lived (đã sống) + since 2020 (từ 2020).',
          tip: 'Thấy since hoặc for thì nghĩ ngay tới have/has + V3.',
          exerciseIds: ['q5', 'q6', 'q7', 'q8'],
        ),
      ],
      exercises: [],
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [grammarRepositoryProvider.overrideWithValue(repo)],
        child: ShadcnApp(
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
            data: const MediaQueryData(size: Size(320, 740)),
            child: m.Theme(
              data: m.ThemeData(extensions: const [AppColorsExtension.light]),
              child: inner ?? const SizedBox.shrink(),
            ),
          ),
          home: const Scaffold(
            child: SingleChildScrollView(
              child: GrammarMicroLessonList(unit: unit, isMobile: true),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Lộ trình từng chặng'), findsOneWidget);
    expect(find.text('Chặng 1/2'), findsOneWidget);
    expect(find.text('Chặng 2/2'), findsOneWidget);
    expect(find.text('Quá khứ đơn'), findsOneWidget);
    expect(find.text('She watched TV yesterday.'), findsOneWidget);
    expect(find.text('Kiểm tra nhanh (4 câu)'), findsOneWidget);
    expect(find.byType(GrammarExampleAudioButton), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('GrammarMicroLessonList renders inline audio button when exampleAudioUrl is set', (tester) async {
    const channels = ['xyz.luan/audioplayers.global', 'xyz.luan/audioplayers'];
    for (final name in channels) {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(MethodChannel(name), (call) async {
            if (call.method == 'create') return 1;
            return null;
          });
    }

    tester.view.physicalSize = const Size(320, 740);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final repo = _FakeGrammarRepository();
    const unit = GrammarUnit(
      unitId: 'unit-01-tenses',
      title: 'Unit 01: Thì trong tiếng Anh',
      category: GrammarCategory.tenses,
      level: GrammarLevel.foundation,
      coreConcept: 'Lý thuyết ngắn gọn.',
      formulas: {},
      commonTraps: [],
      microLessons: [
        GrammarMicroLesson(
          id: 'unit-01-tenses-ml-01',
          title: 'Quá khứ đơn',
          summary: 'Dùng khi hành động đã kết thúc.',
          example: 'She watched TV yesterday.',
          exampleAudioUrl: 'toeic/grammar/examples/abc123def456.mp3',
          exampleBreakdown: 'She + watched + yesterday.',
          tip: 'Thấy yesterday thì chọn V2/ed.',
          exerciseIds: ['q1', 'q2', 'q3'],
        ),
      ],
      exercises: [],
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [grammarRepositoryProvider.overrideWithValue(repo)],
        child: ShadcnApp(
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
            data: const MediaQueryData(size: Size(320, 740)),
            child: m.Theme(
              data: m.ThemeData(extensions: const [AppColorsExtension.light]),
              child: inner ?? const SizedBox.shrink(),
            ),
          ),
          home: const Scaffold(
            child: SingleChildScrollView(
              child: GrammarMicroLessonList(unit: unit, isMobile: true),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(GrammarExampleAudioButton), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
