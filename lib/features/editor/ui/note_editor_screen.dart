import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:shadcn_flutter/shadcn_flutter.dart';

import 'package:flanki/core/widgets/form_focus_helper.dart';

import '../../../core/database/database_service.dart';
import '../../../core/database/media_storage_service.dart';
import '../../../core/extensions/responsive_extensions.dart';
import '../../../core/models/card.dart';
import '../../../core/providers/shared_deck_provider.dart';
import '../../../core/theme/app_tokens.dart';
import '../providers/note_editor_notifier.dart';
import 'widgets/note_editor_desktop_layout.dart';
import 'widgets/note_editor_mobile_layout.dart';

class NoteEditorScreen extends HookConsumerWidget {
  const NoteEditorScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colors = context.colors;
    final l10n = context.l10n;
    final decks = ref.watch(sharedDeckListProvider);
    final editorState = ref.watch(noteEditorProvider);
    final editorNotifier = ref.read(noteEditorProvider.notifier);
    final isDesktop = !context.isMobile;

    final frontController = useTextEditingController();
    final backController = useTextEditingController();
    final tagInputController = useTextEditingController();

    useEffect(() {
      if (decks.isNotEmpty && editorState.selectedDeckId.isEmpty) {
        Future.microtask(() => editorNotifier.initDeckIfEmpty(decks.first.id));
      }
      return null;
    }, [decks]);

    useEffect(() {
      void onFrontChanged() {
        editorNotifier.updateFrontMetrics(frontController.text);
      }

      frontController.addListener(onFrontChanged);
      return () => frontController.removeListener(onFrontChanged);
    }, [frontController]);

    void insertCloze(int index) {
      final text = frontController.text;
      final selection = frontController.selection;
      final clozeTag = 'c$index';

      if (selection.isValid && selection.start != selection.end) {
        final selectedText = text.substring(selection.start, selection.end);
        final replacement = '{{$clozeTag::$selectedText}}';
        final newText = text.replaceRange(
          selection.start,
          selection.end,
          replacement,
        );
        frontController.value = TextEditingValue(
          text: newText,
          selection: TextSelection.collapsed(
            offset: selection.start + replacement.length,
          ),
        );
      } else {
        final offset = selection.isValid ? selection.start : text.length;
        final insertion = '{{$clozeTag::...}}';
        final newText = text.replaceRange(offset, offset, insertion);
        frontController.value = TextEditingValue(
          text: newText,
          selection: TextSelection(
            baseOffset: offset + clozeTag.length + 4,
            extentOffset: offset + clozeTag.length + 7,
          ),
        );
      }
    }

    void handleAddTag() {
      final val = tagInputController.text.trim();
      if (val.isNotEmpty) {
        editorNotifier.addTag(val);
        tagInputController.clear();
      }
    }

    Future<void> pickMedia({
      required bool isImage,
      required bool isFront,
    }) async {
      final result = await FilePicker.pickFiles(
        type: isImage ? FileType.image : FileType.custom,
        allowedExtensions: isImage
            ? null
            : const ['mp3', 'wav', 'm4a', 'aac', 'ogg', 'flac'],
        withData: true,
      );
      if (result == null || result.files.isEmpty) return;

      final picked = result.files.single;
      final bytes =
          picked.bytes ??
          (picked.path != null ? await File(picked.path!).readAsBytes() : null);
      if (bytes == null || bytes.isEmpty) return;

      final ext = p.extension(picked.name).toLowerCase();
      final safeExt = ext.isNotEmpty ? ext : (isImage ? '.jpg' : '.mp3');
      final filename =
          'flanki_${isImage ? 'img' : 'aud'}_${DateTime.now().millisecondsSinceEpoch}$safeExt';

      await MediaStorageService.instance.saveMediaFile(filename, bytes);

      if (isFront) {
        if (isImage) {
          editorNotifier.addFrontImage(filename);
        } else {
          editorNotifier.addFrontAudio(filename);
        }
      } else {
        if (isImage) {
          editorNotifier.addBackImage(filename);
        } else {
          editorNotifier.addBackAudio(filename);
        }
      }
    }

    String composeFieldContent(
      String text,
      List<String> images,
      List<String> audios,
    ) {
      final parts = <String>[
        if (text.isNotEmpty) text,
        for (final img in images) '<img src="$img">',
        for (final aud in audios) '[sound:$aud]',
      ];
      return parts.join('\n');
    }

    late final FocusNode frontFocusNode;

    void handleSave({bool continueAdding = false}) {
      final frontText = frontController.text.trim();
      final backText = backController.text.trim();
      final hasFrontMedia =
          editorState.frontImages.isNotEmpty ||
          editorState.frontAudios.isNotEmpty;

      if (frontText.isEmpty && !hasFrontMedia) {
        showToast(
          context: context,
          builder: (context, overlay) {
            return SurfaceCard(
              child: Basic(
                title: Text(l10n.missingContent),
                subtitle: Text(l10n.missingContentDesc),
                leading: Icon(
                  LucideIcons.triangleAlert,
                  color: colors.warning,
                ),
                trailing: IconButton.ghost(
                  icon: const Icon(LucideIcons.x),
                  onPressed: () => overlay.close(),
                ),
              ),
            );
          },
        );
        return;
      }

      final defaultDeckId = decks.isNotEmpty ? decks.first.id : 'default';
      final deckId = editorState.selectedDeckId.isNotEmpty
          ? editorState.selectedDeckId
          : defaultDeckId;

      final newCard = CardModel(
        id: 'card-${DateTime.now().millisecondsSinceEpoch}',
        deckId: deckId,
        front: composeFieldContent(
          frontText,
          editorState.frontImages,
          editorState.frontAudios,
        ),
        back: composeFieldContent(
          backText,
          editorState.backImages,
          editorState.backAudios,
        ),
        noteType: editorState.noteType,
        tags: editorState.tags,
        createdAt: DateTime.now(),
      );

      DatabaseService.instance.saveCard(newCard);

      showToast(
        context: context,
        builder: (context, overlay) {
          return SurfaceCard(
            child: Basic(
              title: Text(l10n.cardCreatedSuccess),
              subtitle: Text(l10n.cardCreatedSuccessDesc),
              leading: Icon(LucideIcons.check, color: colors.success),
              trailing: IconButton.ghost(
                icon: const Icon(LucideIcons.x),
                onPressed: () => overlay.close(),
              ),
            ),
          );
        },
      );

      if (continueAdding || editorState.keepDeckAndTags) {
        frontController.clear();
        backController.clear();
        tagInputController.clear();
        editorNotifier.resetAfterSave(defaultDeckId: defaultDeckId);
        frontFocusNode.requestFocus();
      } else if (context.canPop()) {
        context.pop();
      }
    }

    final editorFocusNodes = useTabFocusChain(3, onSubmit: () => handleSave());
    frontFocusNode = editorFocusNodes[0];
    final backFocusNode = editorFocusNodes[1];
    final tagFocusNode = editorFocusNodes[2];
    final bottomPadding = MediaQuery.paddingOf(context).bottom;

    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.enter, control: true): () =>
            handleSave(),
        const SingleActivator(LogicalKeyboardKey.enter, meta: true): () =>
            handleSave(),
        const SingleActivator(
          LogicalKeyboardKey.keyC,
          control: true,
          shift: true,
        ): () {
          if (editorState.noteType == NoteType.cloze) {
            insertCloze(editorState.clozeCardCount + 1);
          }
        },
        const SingleActivator(LogicalKeyboardKey.escape): () {
          if (context.canPop()) context.pop();
        },
      },
      child: Focus(
        autofocus: true,
        child: Scaffold(
          headers: [
            _buildAppBar(
              context,
              l10n,
              theme,
              colors,
              isDesktop,
              onSave: () => handleSave(),
              onSaveAndNext: () => handleSave(continueAdding: true),
            ),
          ],
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: context.responsive(
                  mobile: AppDimensions.contentMaxWidth,
                  tablet: AppDimensions.cardMaxWidth,
                  desktop: AppDimensions.wideContentMaxWidth - 80,
                ),
              ),
              child: SingleChildScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: EdgeInsets.fromLTRB(
                  context.responsive(
                    mobile: AppSpacing.pageMobile,
                    tablet: AppSpacing.pageTablet,
                    desktop: AppSpacing.pageDesktop,
                  ),
                  context.responsive(
                    mobile: AppSpacing.pageMobile,
                    tablet: AppSpacing.pageTablet,
                    desktop: AppSpacing.pageDesktop,
                  ),
                  context.responsive(
                    mobile: AppSpacing.pageMobile,
                    tablet: AppSpacing.pageTablet,
                    desktop: AppSpacing.pageDesktop,
                  ),
                  AppSpacing.xxl + bottomPadding,
                ),
                child: isDesktop
                    ? NoteEditorDesktopLayout(
                        theme: theme,
                        l10n: l10n,
                        decks: decks,
                        noteType: editorState.noteType,
                        selectedDeckId: editorState.selectedDeckId,
                        frontController: frontController,
                        backController: backController,
                        frontFocusNode: frontFocusNode,
                        backFocusNode: backFocusNode,
                        tagController: tagInputController,
                        tagFocusNode: tagFocusNode,
                        tags: editorState.tags,
                        keepDeckAndTags: editorState.keepDeckAndTags,
                        frontCharCount: editorState.frontCharCount,
                        clozeCardCount: editorState.clozeCardCount,
                        frontImages: editorState.frontImages,
                        frontAudios: editorState.frontAudios,
                        backImages: editorState.backImages,
                        backAudios: editorState.backAudios,
                        onNoteTypeChanged: editorNotifier.setNoteType,
                        onDeckSelected: editorNotifier.setSelectedDeck,
                        onInsertCloze: insertCloze,
                        onPickFrontImage: () =>
                            pickMedia(isImage: true, isFront: true),
                        onPickFrontAudio: () =>
                            pickMedia(isImage: false, isFront: true),
                        onRemoveFrontImage: editorNotifier.removeFrontImage,
                        onRemoveFrontAudio: editorNotifier.removeFrontAudio,
                        onPickBackImage: () =>
                            pickMedia(isImage: true, isFront: false),
                        onPickBackAudio: () =>
                            pickMedia(isImage: false, isFront: false),
                        onRemoveBackImage: editorNotifier.removeBackImage,
                        onRemoveBackAudio: editorNotifier.removeBackAudio,
                        onAddTag: handleAddTag,
                        onRemoveTag: editorNotifier.removeTag,
                        onToggleKeepDeckAndTags:
                            editorNotifier.toggleKeepDeckAndTags,
                      )
                    : NoteEditorMobileLayout(
                        theme: theme,
                        l10n: l10n,
                        decks: decks,
                        noteType: editorState.noteType,
                        selectedDeckId: editorState.selectedDeckId,
                        frontController: frontController,
                        backController: backController,
                        frontFocusNode: frontFocusNode,
                        backFocusNode: backFocusNode,
                        tagController: tagInputController,
                        tagFocusNode: tagFocusNode,
                        tags: editorState.tags,
                        keepDeckAndTags: editorState.keepDeckAndTags,
                        frontCharCount: editorState.frontCharCount,
                        clozeCardCount: editorState.clozeCardCount,
                        frontImages: editorState.frontImages,
                        frontAudios: editorState.frontAudios,
                        backImages: editorState.backImages,
                        backAudios: editorState.backAudios,
                        onNoteTypeChanged: editorNotifier.setNoteType,
                        onDeckSelected: editorNotifier.setSelectedDeck,
                        onInsertCloze: insertCloze,
                        onPickFrontImage: () =>
                            pickMedia(isImage: true, isFront: true),
                        onPickFrontAudio: () =>
                            pickMedia(isImage: false, isFront: true),
                        onRemoveFrontImage: editorNotifier.removeFrontImage,
                        onRemoveFrontAudio: editorNotifier.removeFrontAudio,
                        onPickBackImage: () =>
                            pickMedia(isImage: true, isFront: false),
                        onPickBackAudio: () =>
                            pickMedia(isImage: false, isFront: false),
                        onRemoveBackImage: editorNotifier.removeBackImage,
                        onRemoveBackAudio: editorNotifier.removeBackAudio,
                        onAddTag: handleAddTag,
                        onRemoveTag: editorNotifier.removeTag,
                        onToggleKeepDeckAndTags:
                            editorNotifier.toggleKeepDeckAndTags,
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAppBar(
    BuildContext context,
    dynamic l10n,
    ThemeData theme,
    AppColorsExtension colors,
    bool isDesktop, {
    required VoidCallback onSave,
    required VoidCallback onSaveAndNext,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.background,
        border: Border(
          bottom: BorderSide(
            color: colors.borderHairline,
            width: AppDimensions.hairline,
          ),
        ),
      ),
      child: AppBar(
        leading: [
          Semantics(
            button: true,
            label: l10n.editorCloseTooltip as String,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                minWidth: AppDimensions.touchTargetMin,
                minHeight: AppDimensions.touchTargetMin,
              ),
              child: Center(
                child: IconButton.ghost(
                  icon: const Icon(LucideIcons.x),
                  onPressed: () {
                    if (context.canPop()) context.pop();
                  },
                ),
              ),
            ),
          ),
        ],
        title: Text(
          l10n.addCardTitle,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: context.textStyles.largeBold.copyWith(
            fontSize: isDesktop ? AppTypography.large : AppTypography.large - 1,
            letterSpacing: -0.34,
          ),
        ),
        trailing: [
          if (isDesktop) ...[
            Padding(
              padding: const EdgeInsets.only(right: AppSpacing.xs),
              child: Text(
                AppKeyboardShortcuts.saveNote,
                style: context.textStyles.codeSmall.copyWith(
                  color: theme.colorScheme.mutedForeground,
                ),
              ),
            ),
            OutlineButton(
              size: ButtonSize.small,
              onPressed: onSaveAndNext,
              child: Text(
                l10n.editorSaveAndAddAnother as String,
                maxLines: 1,
                softWrap: false,
              ),
            ),
            AppGaps.h8,
          ],
          PrimaryButton(
            size: ButtonSize.small,
            alignment: Alignment.center,
            onPressed: onSave,
            child: Text(l10n.saveCard, maxLines: 1, softWrap: false),
          ),
        ],
      ),
    );
  }
}
