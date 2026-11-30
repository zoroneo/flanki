import 'package:shadcn_flutter/shadcn_flutter.dart';

import '../../../../core/models/card.dart';
import '../../../../core/models/deck.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/flanki_hairline_card.dart';
import 'deck_picker_dropdown.dart';
import 'note_editor_fields.dart';
import 'note_tag_editor.dart';
import 'note_type_selectors.dart';

class NoteEditorDesktopLayout extends StatelessWidget {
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

  const NoteEditorDesktopLayout({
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

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 5,
          child: NoteEditorFields(
            noteType: noteType,
            frontController: frontController,
            backController: backController,
            frontFocusNode: frontFocusNode,
            backFocusNode: backFocusNode,
            isDesktop: true,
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
        ),
        AppGaps.h20,
        SizedBox(
          width: AppDimensions.noteEditorSidebarWidth,
          child: _buildDesktopSidebar(context),
        ),
      ],
    );
  }

  Widget _buildDesktopSidebar(BuildContext context) {
    return FlankiHairlineCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: AppEdgeInsets.all20,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildSectionHeader(
                  context,
                  LucideIcons.layers,
                  l10n.editorTargetDeckLabel as String,
                ),
                AppGaps.v10,
                DeckPickerDropdown(
                  l10n: l10n,
                  decks: decks,
                  selectedDeckId: selectedDeckId,
                  onSelected: onDeckSelected,
                ),
              ],
            ),
          ),
          const Divider(height: AppDimensions.hairline),
          Padding(
            padding: AppEdgeInsets.all20,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildSectionHeader(
                  context,
                  LucideIcons.sparkles,
                  l10n.noteType as String,
                ),
                AppGaps.v10,
                NoteTypeSegmentedSelector(
                  l10n: l10n,
                  currentType: noteType,
                  onChanged: onNoteTypeChanged,
                  useBrandFillForSelected: false,
                  showClozeHint: false,
                ),
              ],
            ),
          ),
          const Divider(height: AppDimensions.hairline),
          Padding(
            padding: AppEdgeInsets.all20,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildSectionHeader(
                  context,
                  LucideIcons.tag,
                  l10n.editorTagsHeader as String,
                ),
                AppGaps.v10,
                NoteTagEditor(
                  controller: tagController,
                  focusNode: tagFocusNode,
                  tags: tags,
                  onAddTag: onAddTag,
                  onRemoveTag: onRemoveTag,
                ),
              ],
            ),
          ),
          const Divider(height: AppDimensions.hairline),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => onToggleKeepDeckAndTags(!keepDeckAndTags),
            child: MouseRegion(
              cursor: SystemMouseCursors.click,
              child: Padding(
                padding: AppEdgeInsets.all20,
                child: Row(
                  children: [
                    Icon(
                      LucideIcons.repeat,
                      size: AppIconSize.smPlus,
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
                    AppGaps.h8,
                    Switch(
                      value: keepDeckAndTags,
                      onChanged: onToggleKeepDeckAndTags,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(
    BuildContext context,
    IconData icon,
    String title,
  ) {
    return Row(
      children: [
        Icon(
          icon,
          size: AppIconSize.smPlus,
          color: theme.colorScheme.mutedForeground,
        ),
        AppGaps.h8,
        Text(title, style: context.textStyles.navBold),
      ],
    );
  }
}
