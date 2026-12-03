import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../core/models/card.dart';

part 'note_editor_state.freezed.dart';

@freezed
abstract class NoteEditorState with _$NoteEditorState {
  static final RegExp _clozePattern = RegExp(r'\{\{c(\d+)::');

  const NoteEditorState._();

  const factory NoteEditorState({
    @Default(NoteType.basic) NoteType noteType,
    @Default('') String selectedDeckId,
    @Default([]) List<String> tags,
    @Default(false) bool keepDeckAndTags,
    @Default(0) int frontCharCount,
    @Default(0) int clozeCardCount,
    @Default([]) List<String> frontImages,
    @Default([]) List<String> frontAudios,
    @Default([]) List<String> backImages,
    @Default([]) List<String> backAudios,
    @Default(false) bool isSaving,
  }) = _NoteEditorState;

  static int countClozeCards(String front) {
    final indices = <String>{};
    for (final match in _clozePattern.allMatches(front)) {
      final idx = match.group(1);
      if (idx != null) indices.add(idx);
    }
    return indices.length;
  }
}
