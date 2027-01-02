import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../exam/data/exam_repository.dart';
import '../../exam/models/exam_models.dart';
import '../../exam/providers/exam_catalog_notifier.dart';
import '../models/exam_analytics_state.dart';

export '../models/exam_analytics_state.dart';

const int _kQuestionQueryChunkSize = 500;

/// Loads all local exam submissions and computes TOEIC 990 trend, Part 1–7
/// accuracy heatmap, and pacing analytics without any schema migration.
final examAnalyticsProvider = FutureProvider<ExamAnalyticsSummary>((ref) async {
  // Watch catalog so submissions/paper refreshes invalidate analytics cleanly.
  final papers = ref.watch(examCatalogProvider.select((s) => s.papers));
  ref.watch(examCatalogProvider.select((s) => s.latestScores));

  final repo = ref.read(examRepositoryProvider);
  final submissions = await repo.getAllSubmissions();
  if (submissions.isEmpty) return const ExamAnalyticsSummary.empty();

  final papersById = {for (final p in papers) p.id: p};
  final uniqueQuestionIds = <String>{};
  for (final sub in submissions) {
    uniqueQuestionIds.addAll(sub.answers.keys);
  }

  final questionsById = <String, ExamQuestionModel>{};
  final idList = uniqueQuestionIds.toList();
  for (var i = 0; i < idList.length; i += _kQuestionQueryChunkSize) {
    final end = (i + _kQuestionQueryChunkSize).clamp(0, idList.length);
    final chunk = idList.sublist(i, end);
    questionsById.addAll(await repo.getExamQuestionsByIds(chunk));
  }

  return computeExamAnalytics(
    submissions: submissions,
    papersById: papersById,
    questionsById: questionsById,
  );
});
