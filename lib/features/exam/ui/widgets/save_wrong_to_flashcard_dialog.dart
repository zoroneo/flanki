import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart' as m;
import 'package:shadcn_flutter/shadcn_flutter.dart';

import '../../../../core/database/database_service.dart';
import '../../../../core/models/card.dart';
import '../../../../core/models/deck.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/adaptive_modal.dart';
import '../../../../core/widgets/flanki_filter_chip.dart';
import '../../../decks/providers/deck_notifier.dart';
import '../../models/exam_models.dart';

/// Pure helper producing a pre-filled flashcard draft from an exam question.
({String front, String back}) buildExamFlashcardDraft(
  ExamQuestionModel question,
) {
  String cleanText(String raw) => raw
      .replaceAll(RegExp(r'<br\s*/?>', caseSensitive: false), '\n')
      .replaceAll(RegExp(r'<[^>]+>'), '')
      .replaceAll(RegExp(r'[ \t]+'), ' ')
      .trim();

  final prompt = cleanText(question.questionText);
  final front = prompt.isNotEmpty ? prompt : 'Q${question.questionNumber}';

  final ansKey = question.correctAnswer.trim().toUpperCase();
  String ansText = question.correctAnswer.trim();
  for (final opt in question.options) {
    if (opt.id.trim().toUpperCase() == ansKey && opt.text.trim().isNotEmpty) {
      ansText = '${opt.id}. ${cleanText(opt.text)}';
      break;
    }
  }

  final explanation = cleanText(question.explanation);
  final back = explanation.isNotEmpty ? '$ansText\n\n$explanation' : ansText;
  return (front: front, back: back);
}

/// Modal dialog allowing learners to save a wrong exam question as an FSRS card.
class SaveWrongToFlashcardDialog extends HookConsumerWidget {
  final ExamQuestionModel question;
  final String? examTitle;

  const SaveWrongToFlashcardDialog({
    super.key,
    required this.question,
    this.examTitle,
  });

  static Future<void> show(
    BuildContext context, {
    required ExamQuestionModel question,
    String? examTitle,
  }) {
    return m.showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (dialogCtx) => AdaptiveModal.wrapMaterialTheme(
        dialogCtx,
        SaveWrongToFlashcardDialog(question: question, examTitle: examTitle),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final decks = ref.watch(deckListProvider);
    final defaultDeckName = l10n.examSaveFlashcardDefaultDeck;

    final draft = useMemoized(
      () => buildExamFlashcardDraft(question),
      [question],
    );
    final frontController = useTextEditingController(text: draft.front);
    final backController = useTextEditingController(text: draft.back);
    final isSaving = useState(false);

    final existingDefault = decks
        .where(
          (d) => d.title.trim().toLowerCase() == defaultDeckName.toLowerCase(),
        )
        .firstOrNull;
    // Empty string sentinel means "auto-create default TOEIC mistakes deck".
    final selectedDeckId = useState<String>(existingDefault?.id ?? '');

    Future<void> handleSave() async {
      final front = frontController.text.trim();
      final back = backController.text.trim();
      if (front.isEmpty || back.isEmpty || isSaving.value) return;

      isSaving.value = true;
      try {
        final db = DatabaseService.instance;
        var targetDeckId = selectedDeckId.value;
        var targetDeckTitle = defaultDeckName;

        if (targetDeckId.isEmpty) {
          final nowMs = DateTime.now().microsecondsSinceEpoch;
          targetDeckId = 'deck_toeic_mistakes_$nowMs';
          await db.saveDeck(
            DeckModel(
              id: targetDeckId,
              title: defaultDeckName,
              description: examTitle ?? 'TOEIC Exam Mistakes',
            ),
          );
        } else {
          targetDeckTitle =
              decks.where((d) => d.id == targetDeckId).firstOrNull?.title ??
              defaultDeckName;
        }

        final audioPrefix =
            (question.audioUrl != null && question.audioUrl!.trim().isNotEmpty)
            ? '[sound:${question.audioUrl!.trim()}]\n'
            : '';

        final card = CardModel(
          id: 'card_exam_${DateTime.now().microsecondsSinceEpoch}',
          deckId: targetDeckId,
          front: '$audioPrefix$front',
          back: back,
          tags: const ['toeic-wrong'],
          createdAt: DateTime.now().toUtc(),
        );
        await db.saveCard(card);
        await ref.read(deckListProvider.notifier).refresh();

        if (!context.mounted) return;
        Navigator.of(context).pop();
        showToast(
          context: context,
          location: ToastLocation.bottomCenter,
          builder: (ctx, overlay) => SurfaceCard(
            child: Basic(
              title: Text(l10n.examSaveFlashcardSavedToast(targetDeckTitle)),
            ),
          ),
        );
      } finally {
        if (context.mounted) isSaving.value = false;
      }
    }

    return AlertDialog(
      title: Text(l10n.examSaveFlashcardTitle),
      content: SizedBox(
        width: 440,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.examSaveFlashcardDeckLabel,
                style: context.textStyles.xSmallSemiBold,
              ),
              AppGaps.v6,
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    if (existingDefault == null) ...[
                      FlankiFilterChip(
                        label: defaultDeckName,
                        isSelected: selectedDeckId.value.isEmpty,
                        onTap: () => selectedDeckId.value = '',
                      ),
                      AppGaps.h6,
                    ],
                    for (final deck in decks) ...[
                      FlankiFilterChip(
                        label: deck.title,
                        isSelected: selectedDeckId.value == deck.id,
                        onTap: () => selectedDeckId.value = deck.id,
                      ),
                      AppGaps.h6,
                    ],
                  ],
                ),
              ),
              AppGaps.v12,
              Text(
                l10n.examSaveFlashcardFrontLabel,
                style: context.textStyles.xSmallSemiBold,
              ),
              AppGaps.v6,
              TextArea(
                controller: frontController,
                initialHeight: 80,
                maxLines: 5,
              ),
              AppGaps.v12,
              Text(
                l10n.examSaveFlashcardBackLabel,
                style: context.textStyles.xSmallSemiBold,
              ),
              AppGaps.v6,
              TextArea(
                controller: backController,
                initialHeight: 96,
                maxLines: 6,
              ),
            ],
          ),
        ),
      ),
      actions: [
        OutlineButton(
          onPressed: isSaving.value ? null : () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        PrimaryButton(
          onPressed: isSaving.value ? null : handleSave,
          child: Text(l10n.saveCard),
        ),
      ],
    );
  }
}
