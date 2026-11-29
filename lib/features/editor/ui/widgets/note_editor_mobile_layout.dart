import 'package:shadcn_flutter/shadcn_flutter.dart';

import '../../../../core/models/card.dart';
import '../../../../core/models/deck.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/flanki_hairline_card.dart';
import 'deck_picker_dropdown.dart';
import 'note_editor_fields.dart';
import 'note_tag_editor.dart';
import 'note_type_selectors.dart';

class NoteEditorMobileLayout extends StatelessWidget {
  final ThemeData theme;
  final dynamic l10n;
  final List<DeckModel> decks;
  final NoteType noteType;
  final String selectedDeckId;
  final TextEditingController frontController;
  final TextEditingController backController;
  final FocusNode frontFocusNode;
  final FocusNode backFocusNode;
  final TextEditingController tagController;
  final FocusNode tagFocusNode;
  final List<String> tags;
  final bool keepDeckAndTags;
  final int frontCharCount;
  final int clozeCardCount;
  final List<String> frontImages;
  final List<String> frontAudios;
  final List<String> backImages;
  final List<String> backAudios;
  final ValueChanged<NoteType> onNoteTypeChanged;
  final ValueChanged<String> onDeckSelected;
  final ValueChanged<int> onInsertCloze;
  final VoidCallback onPickFrontImage;
  final VoidCallback onPickFrontAudio;
  final ValueChanged<String> onRemoveFrontImage;
  final ValueChanged<String> onRemoveFrontAudio;
  final VoidCallback onPickBackImage;
  final VoidCallback onPickBackAudio;
  final ValueChanged<String> onRemoveBackImage;
  final ValueChanged<String> onRemoveBackAudio;
  final VoidCallback onAddTag;
  final ValueChanged<String> onRemoveTag;
  final ValueChanged<bool> onToggleKeepDeckAndTags;

  const NoteEditorMobileLayout({
    super.key,
    required this.theme,
    required this.l10n,
    required this.decks,
    required this.noteType,
    required this.selectedDeckId,
    required this.frontController,
    required this.backController,
    required this.frontFocusNode,
    required this.backFocusNode,
    required this.tagController,
    required this.tagFocusNode,
    required this.tags,
    required this.keepDeckAndTags,
    required this.frontCharCount,
    required this.clozeCardCount,
    this.frontImages = const [],
    this.frontAudios = const [],
    this.backImages = const [],
    this.backAudios = const [],
    required this.onNoteTypeChanged,
    required this.onDeckSelected,
    required this.onInsertCloze,
    required this.onPickFrontImage,
    required this.onPickFrontAudio,
    required this.onRemoveFrontImage,
    required this.onRemoveFrontAudio,
    required this.onPickBackImage,
    required this.onPickBackAudio,
    required this.onRemoveBackImage,
    required this.onRemoveBackAudio,
    required this.onAddTag,
    required this.onRemoveTag,
    required this.onToggleKeepDeckAndTags,
  });

  int get _selectedDeckCardCount {
    for (final deck in decks) {
      if (deck.id == selectedDeckId) return deck.totalCount;
    }
    return decks.isNotEmpty ? decks.first.totalCount : 0;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        NoteTypeSegmentedSelector(
          l10n: l10n,
          currentType: noteType,
          onChanged: onNoteTypeChanged,
          useBrandFillForSelected: true,
          showClozeHint: true,
        ),
        AppGaps.v20,
        Row(
          children: [
            Expanded(
              child: Text(
                l10n.editorTargetDeckLabel as String,
                style: context.textStyles.smallSemiBold,
              ),
            ),
            Text(
              l10n.browserCardCountPill(_selectedDeckCardCount) as String,
              style: context.textStyles.xSmallMuted.copyWith(
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
        AppGaps.v8,
        DeckPickerDropdown(
          l10n: l10n,
          decks: decks,
          selectedDeckId: selectedDeckId,
          onSelected: onDeckSelected,
        ),
        AppGaps.v20,
        NoteEditorFields(
          noteType: noteType,
          frontController: frontController,
          backController: backController,
          frontFocusNode: frontFocusNode,
          backFocusNode: backFocusNode,
          isDesktop: false,
          frontCharCount: frontCharCount,
          clozeCardCount: clozeCardCount,
          frontImages: frontImages,
          frontAudios: frontAudios,
          backImages: backImages,
          backAudios: backAudios,
          onInsertCloze: onInsertCloze,
          onPickFrontImage: onPickFrontImage,
          onPickFrontAudio: onPickFrontAudio,
          onRemoveFrontImage: onRemoveFrontImage,
          onRemoveFrontAudio: onRemoveFrontAudio,
          onPickBackImage: onPickBackImage,
          onPickBackAudio: onPickBackAudio,
          onRemoveBackImage: onRemoveBackImage,
          onRemoveBackAudio: onRemoveBackAudio,
        ),
        AppGaps.v20,
        Text(
          l10n.editorTagsHeader as String,
          style: context.textStyles.smallSemiBold,
        ),
        AppGaps.v8,
        NoteTagEditor(
          controller: tagController,
          focusNode: tagFocusNode,
          tags: tags,
          onAddTag: onAddTag,
          onRemoveTag: onRemoveTag,
        ),
        AppGaps.v20,
        FlankiHairlineCard(
          padding: AppEdgeInsets.h16v12,
          onTap: () => onToggleKeepDeckAndTags(!keepDeckAndTags),
          child: Row(
            children: [
              Icon(
                LucideIcons.repeat,
                size: AppIconSize.md,
                color: theme.colorScheme.mutedForeground,
              ),
              AppGaps.h10,
              Expanded(
                child: Text(
                  l10n.editorKeepDeckAndTags as String,
                  style: context.textStyles.small.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              AppGaps.h12,
              Switch(
                value: keepDeckAndTags,
                onChanged: onToggleKeepDeckAndTags,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
