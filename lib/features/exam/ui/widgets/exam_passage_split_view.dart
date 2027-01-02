import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart';

import '../../../../core/theme/app_tokens.dart';
import 'exam_question_cards.dart';

const double _kDefaultSplitRatio = 0.45;
const double _kMinSplitRatio = 0.25;
const double _kMaxSplitRatio = 0.70;

/// Resizable split view for Part 6/7 questions with a shared [passage].
///
/// - Mobile/Tablet: vertical split (passage on top, question below).
/// - Desktop: horizontal split (passage on left, question on right).
/// - Preserves passage scroll offset when switching questions that share the
///   same [passage] text; resets only when [passage] changes.
class ExamPassageSplitView extends HookWidget {
  final String passage;
  final Widget questionBody;
  final bool isDesktop;
  final int questionKey;
  final EdgeInsetsGeometry passagePadding;
  final EdgeInsetsGeometry questionPadding;

  const ExamPassageSplitView({
    super.key,
    required this.passage,
    required this.questionBody,
    required this.isDesktop,
    required this.questionKey,
    this.passagePadding = EdgeInsets.zero,
    this.questionPadding = EdgeInsets.zero,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final splitRatio = useState<double>(_kDefaultSplitRatio);
    final passageScrollController = useScrollController();
    final questionScrollController = useScrollController();

    // Reset passage scroll ONLY when the passage itself changes.
    useEffect(() {
      if (passageScrollController.hasClients) {
        passageScrollController.jumpTo(0);
      }
      return null;
    }, [passage]);

    // Always reset question scroll when moving to another question.
    useEffect(() {
      if (questionScrollController.hasClients) {
        questionScrollController.jumpTo(0);
      }
      return null;
    }, [questionKey]);

    return LayoutBuilder(
      builder: (context, constraints) {
        if (isDesktop) {
          const handleWidth = 16.0;
          final usableW = (constraints.maxWidth - handleWidth).clamp(
            1.0,
            constraints.maxWidth,
          );
          final leftW = usableW * splitRatio.value;

          return Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                width: leftW,
                child: SingleChildScrollView(
                  key: const ValueKey('exam_passage_scroll'),
                  controller: passageScrollController,
                  padding: passagePadding,
                  child: ExamPassageCard(passage: passage),
                ),
              ),
              MouseRegion(
                cursor: SystemMouseCursors.resizeColumn,
                child: GestureDetector(
                  key: const ValueKey('exam_split_handle'),
                  behavior: HitTestBehavior.opaque,
                  onHorizontalDragUpdate: (details) {
                    if (usableW <= 0) return;
                    splitRatio.value =
                        (splitRatio.value + details.delta.dx / usableW).clamp(
                          _kMinSplitRatio,
                          _kMaxSplitRatio,
                        );
                  },
                  child: SizedBox(
                    width: handleWidth,
                    child: Center(
                      child: Container(
                        width: AppDimensions.hairline,
                        color: colors.borderHairline,
                      ),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  key: const ValueKey('exam_question_scroll'),
                  controller: questionScrollController,
                  padding: questionPadding,
                  child: questionBody,
                ),
              ),
            ],
          );
        }

        const handleHeight = 20.0;
        final usableH = (constraints.maxHeight - handleHeight).clamp(
          1.0,
          constraints.maxHeight,
        );
        final topH = usableH * splitRatio.value;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              height: topH,
              child: SingleChildScrollView(
                key: const ValueKey('exam_passage_scroll'),
                controller: passageScrollController,
                padding: passagePadding,
                child: ExamPassageCard(passage: passage),
              ),
            ),
            MouseRegion(
              cursor: SystemMouseCursors.resizeRow,
              child: GestureDetector(
                key: const ValueKey('exam_split_handle'),
                behavior: HitTestBehavior.opaque,
                onVerticalDragUpdate: (details) {
                  if (usableH <= 0) return;
                  splitRatio.value =
                      (splitRatio.value + details.delta.dy / usableH).clamp(
                        _kMinSplitRatio,
                        _kMaxSplitRatio,
                      );
                },
                child: SizedBox(
                  height: handleHeight,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Divider(
                        height: AppDimensions.hairline,
                        thickness: AppDimensions.hairline,
                        color: colors.borderHairline,
                      ),
                      Container(
                        width: 36,
                        height: 4,
                        decoration: BoxDecoration(
                          color: colors.borderHairline,
                          borderRadius: AppRadius.borderFull,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                key: const ValueKey('exam_question_scroll'),
                controller: questionScrollController,
                padding: questionPadding,
                child: questionBody,
              ),
            ),
          ],
        );
      },
    );
  }
}
