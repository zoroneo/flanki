import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:flanki/core/localization/shadcn_localizations_vi.dart';
import 'package:flanki/features/exam/ui/widgets/exam_passage_split_view.dart';
import 'package:flanki/l10n/generated/app_localizations.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:shadcn_flutter/shadcn_flutter.dart';

import '../../helpers/overflow_test_helper.dart';

Widget _wrap(Widget child) {
  return ShadcnApp(
    locale: const Locale('vi'),
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: const [
      AppLocalizations.delegate,
      ShadcnLocalizationsViDelegate(),
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    home: Scaffold(child: child),
  );
}

final _longPassageA = List.generate(
  40,
  (i) => 'Line $i of passage A about office policies and schedules.',
).join('\n\n');

final _longPassageB = List.generate(
  40,
  (i) => 'Line $i of passage B about quarterly travel expenses.',
).join('\n\n');

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'preserves passage scroll across same passage and resets on new passage',
    (tester) async {
      setTestViewport(tester, size: const Size(390, 844));

      await tester.pumpWidget(
        _wrap(
          ExamPassageSplitView(
            passage: _longPassageA,
            isDesktop: false,
            questionKey: 0,
            questionBody: const SizedBox(height: 600, child: Text('Q147')),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final passageScrollFinder = find.byKey(
        const ValueKey('exam_passage_scroll'),
      );
      await tester.drag(passageScrollFinder, const Offset(0, -300));
      await tester.pumpAndSettle();

      final beforeOffset = tester
          .widget<SingleChildScrollView>(passageScrollFinder)
          .controller!
          .offset;
      expect(beforeOffset, greaterThan(50));

      // Same passage, next question -> scroll offset preserved.
      await tester.pumpWidget(
        _wrap(
          ExamPassageSplitView(
            passage: _longPassageA,
            isDesktop: false,
            questionKey: 1,
            questionBody: const SizedBox(height: 600, child: Text('Q148')),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final keptOffset = tester
          .widget<SingleChildScrollView>(passageScrollFinder)
          .controller!
          .offset;
      expect(keptOffset, closeTo(beforeOffset, 1.0));

      // Different passage -> scroll offset resets to 0.
      await tester.pumpWidget(
        _wrap(
          ExamPassageSplitView(
            passage: _longPassageB,
            isDesktop: false,
            questionKey: 2,
            questionBody: const SizedBox(height: 600, child: Text('Q150')),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final resetOffset = tester
          .widget<SingleChildScrollView>(passageScrollFinder)
          .controller!
          .offset;
      expect(resetOffset, equals(0.0));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('dragging handle resizes split cleanly on mobile and desktop', (
    tester,
  ) async {
    for (final size in [const Size(320, 740), const Size(1280, 800)]) {
      setTestViewport(tester, size: size);
      final isDesktop = size.width >= 950;
      await tester.pumpWidget(
        _wrap(
          ExamPassageSplitView(
            passage: _longPassageA,
            isDesktop: isDesktop,
            questionKey: 0,
            questionBody: const SizedBox(height: 400, child: Text('Prompt')),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final handle = find.byKey(const ValueKey('exam_split_handle'));
      expect(handle, findsOneWidget);
      await tester.drag(
        handle,
        isDesktop ? const Offset(120, 0) : const Offset(0, 120),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
  });
}
