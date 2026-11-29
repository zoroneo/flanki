import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/exam_repository.dart';
import '../models/exam_models.dart';
import '../models/wrong_notebook_state.dart';

export '../models/wrong_notebook_state.dart';

final wrongNotebookProvider =
    NotifierProvider<WrongNotebookNotifier, WrongNotebookState>(
      WrongNotebookNotifier.new,
    );

class WrongNotebookNotifier extends Notifier<WrongNotebookState> {
  static const String errWrongStatusUpdatePrefix = 'ERR_WRONG_STATUS_UPDATE:';

  late final ExamRepository _repository;

  @override
  WrongNotebookState build() {
    _repository = ref.watch(examRepositoryProvider);
    Future.microtask(() => loadNotebook());
    return const WrongNotebookState();
  }

  Future<void> loadNotebook() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final allWrongs = await _repository.getWrongQuestions();
      final questionIds = allWrongs.map((w) => w.questionId).toSet().toList();
      final results = await Future.wait([
        _repository.getExamQuestionsByIds(questionIds),
        _repository.getExamCatalog(),
      ]);
      final questionMap = results[0] as Map<String, ExamQuestionModel>;
      final papers = results[1] as List<ExamPaperModel>;
      final paperTitleMap = {for (final p in papers) p.id: p.title};

      final repeatCounts = <String, int>{};
      for (final w in allWrongs) {
        repeatCounts[w.questionId] = (repeatCounts[w.questionId] ?? 0) + 1;
      }

      final allItems = allWrongs
          .map(
            (w) => WrongNotebookItem(
              wrong: w,
              question: questionMap[w.questionId],
              examTitle: paperTitleMap[w.examId],
              repeatCount: repeatCounts[w.questionId] ?? 1,
            ),
          )
          .toList();

      final filteredQuestions = state.filterStatus == null
          ? allWrongs
          : allWrongs.where((q) => q.status == state.filterStatus).toList();

      if (!ref.mounted) return;
      state = state.copyWith(
        isLoading: false,
        questions: filteredQuestions,
        allItems: allItems,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  void filterStatus(WrongQuestionStatus? status) {
    if (state.filterStatus == status) return;
    final filteredQuestions = status == null
        ? state.allItems.map((i) => i.wrong).toList()
        : state.allItems
              .where((i) => i.wrong.status == status)
              .map((i) => i.wrong)
              .toList();
    state = state.copyWith(filterStatus: status, questions: filteredQuestions);
  }

  Future<void> markStatus(String id, WrongQuestionStatus newStatus) async {
    try {
      await _repository.updateWrongQuestionStatus(id, newStatus);
      final updatedAllItems = state.allItems.map((item) {
        if (item.wrong.id == id) {
          return item.copyWith(wrong: item.wrong.copyWith(status: newStatus));
        }
        return item;
      }).toList();
      final updatedQuestions = updatedAllItems
          .where(
            (i) =>
                state.filterStatus == null ||
                i.wrong.status == state.filterStatus,
          )
          .map((i) => i.wrong)
          .toList();
      state = state.copyWith(
        questions: updatedQuestions,
        allItems: updatedAllItems,
      );
    } catch (e) {
      state = state.copyWith(error: '$errWrongStatusUpdatePrefix$e');
    }
  }
}
