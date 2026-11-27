import 'package:flutter/foundation.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../l10n/generated/app_localizations.dart';
import 'exam_models.dart';

part 'wrong_notebook_state.freezed.dart';

@immutable
class WrongNotebookItem {
  final WrongQuestionModel wrong;
  final ExamQuestionModel? question;
  final String? examTitle;
  final int repeatCount;

  const WrongNotebookItem({
    required this.wrong,
    this.question,
    this.examTitle,
    this.repeatCount = 1,
  });

  WrongNotebookItem copyWith({
    WrongQuestionModel? wrong,
    ExamQuestionModel? question,
    String? examTitle,
    int? repeatCount,
  }) {
    return WrongNotebookItem(
      wrong: wrong ?? this.wrong,
      question: question ?? this.question,
      examTitle: examTitle ?? this.examTitle,
      repeatCount: repeatCount ?? this.repeatCount,
    );
  }
}

@freezed
abstract class WrongNotebookState with _$WrongNotebookState {
  const WrongNotebookState._();

  const factory WrongNotebookState({
    @Default(false) bool isLoading,
    @Default([]) List<WrongQuestionModel> questions,
    @Default([]) List<WrongNotebookItem> allItems,
    WrongQuestionStatus? filterStatus,
    String? error,
  }) = _WrongNotebookState;

  List<WrongNotebookItem> get filteredItems {
    if (filterStatus == null) return allItems;
    return allItems.where((i) => i.wrong.status == filterStatus).toList();
  }

  List<WrongNotebookItem> get unmasteredItems => allItems
      .where((i) => i.wrong.status != WrongQuestionStatus.mastered)
      .toList();

  int get totalCount => allItems.length;
  int get newCount => allItems
      .where((i) => i.wrong.status == WrongQuestionStatus.newQuestion)
      .length;
  int get reviewingCount => allItems
      .where((i) => i.wrong.status == WrongQuestionStatus.reviewing)
      .length;
  int get masteredCount => allItems
      .where((i) => i.wrong.status == WrongQuestionStatus.mastered)
      .length;
  int get unmasteredCount => newCount + reviewingCount;

  String? getLocalizedError(AppLocalizations l10n) {
    final err = error;
    if (err == null) return null;
    return switch (err) {
      _ when err.startsWith('ERR_WRONG_STATUS_UPDATE:') =>
        l10n.wrongStatusUpdateFailed(
          err.substring('ERR_WRONG_STATUS_UPDATE:'.length),
        ),
      _ => err,
    };
  }
}
