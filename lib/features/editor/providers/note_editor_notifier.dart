import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/models/card.dart';
import '../models/note_editor_state.dart';

export '../models/note_editor_state.dart';

final noteEditorProvider =
    NotifierProvider.autoDispose<NoteEditorNotifier, NoteEditorState>(
      NoteEditorNotifier.new,
    );

class NoteEditorNotifier extends Notifier<NoteEditorState> {
  @override
  NoteEditorState build() => const NoteEditorState();

  void initDeckIfEmpty(String deckId) {
    if (state.selectedDeckId.isEmpty && deckId.isNotEmpty) {
      state = state.copyWith(selectedDeckId: deckId);
    }
  }

  void setNoteType(NoteType type) {
    state = state.copyWith(noteType: type);
  }

  void setSelectedDeck(String deckId) {
    state = state.copyWith(selectedDeckId: deckId);
  }

  void addTag(String rawTag) {
    final tag = rawTag.trim().toLowerCase();
    if (tag.isNotEmpty && !state.tags.contains(tag)) {
      state = state.copyWith(tags: [...state.tags, tag]);
    }
  }

  void removeTag(String tag) {
    state = state.copyWith(tags: state.tags.where((t) => t != tag).toList());
  }

  void toggleKeepDeckAndTags([bool? value]) {
    state = state.copyWith(keepDeckAndTags: value ?? !state.keepDeckAndTags);
  }

  void updateFrontMetrics(String front) {
    state = state.copyWith(
      frontCharCount: front.length,
      clozeCardCount: NoteEditorState.countClozeCards(front),
    );
  }

  void addFrontImage(String filename) {
    if (!state.frontImages.contains(filename)) {
      state = state.copyWith(frontImages: [...state.frontImages, filename]);
    }
  }

  void removeFrontImage(String filename) {
    state = state.copyWith(
      frontImages: state.frontImages.where((f) => f != filename).toList(),
    );
  }

  void addFrontAudio(String filename) {
    if (!state.frontAudios.contains(filename)) {
      state = state.copyWith(frontAudios: [...state.frontAudios, filename]);
    }
  }

  void removeFrontAudio(String filename) {
    state = state.copyWith(
      frontAudios: state.frontAudios.where((f) => f != filename).toList(),
    );
  }

  void addBackImage(String filename) {
    if (!state.backImages.contains(filename)) {
      state = state.copyWith(backImages: [...state.backImages, filename]);
    }
  }

  void removeBackImage(String filename) {
    state = state.copyWith(
      backImages: state.backImages.where((f) => f != filename).toList(),
    );
  }

  void addBackAudio(String filename) {
    if (!state.backAudios.contains(filename)) {
      state = state.copyWith(backAudios: [...state.backAudios, filename]);
    }
  }

  void removeBackAudio(String filename) {
    state = state.copyWith(
      backAudios: state.backAudios.where((f) => f != filename).toList(),
    );
  }

  void resetAfterSave({String? defaultDeckId}) {
    state = state.copyWith(
      frontCharCount: 0,
      clozeCardCount: 0,
      frontImages: const [],
      frontAudios: const [],
      backImages: const [],
      backAudios: const [],
      selectedDeckId: state.keepDeckAndTags
          ? state.selectedDeckId
          : (defaultDeckId ?? state.selectedDeckId),
      tags: state.keepDeckAndTags ? state.tags : const [],
    );
  }
}
