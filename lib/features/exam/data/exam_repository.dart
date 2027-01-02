import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/database_service.dart';
import '../../../core/sync/supabase_sync_engine.dart';
import '../models/exam_models.dart';

final examRepositoryProvider = Provider<ExamRepository>((ref) {
  return ExamRepository(
    dbService: DatabaseService.instance,
    syncEngine: SupabaseSyncEngine(),
  );
});

class ExamRepository {
  final DatabaseService dbService;
  final SupabaseSyncEngine syncEngine;

  ExamRepository({required this.dbService, required this.syncEngine});

  /// Retrieves cached exam catalog from local SQLite, filtered by category and level.
  Future<List<ExamPaperModel>> getExamCatalog({
    ExamCategory? category,
    String? level,
  }) async {
    return dbService.getExamCatalog(category: category, level: level);
  }

  /// Refreshes exam catalog from cloud via Supabase.
  Future<List<ExamPaperModel>> refreshOnlineCatalog({
    ExamCategory? category,
    String? level,
  }) async {
    return syncEngine.fetchExamCatalogOnline(category: category, level: level);
  }

  /// Downloads full exam paper questions on-demand (Sparse Sync).
  Future<ExamPaperModel> downloadExamOffline(String examId) async {
    try {
      return await syncEngine.downloadExamPaperOffline(examId);
    } catch (_) {
      // If offline, check if already in local DB
      final local = await dbService.getExamPaperById(examId);
      if (local != null) return local;
      rethrow;
    }
  }

  Future<ExamPaperModel?> getExamPaper(String examId) async {
    return dbService.getExamPaperById(examId);
  }

  Future<List<ExamSectionModel>> getExamSections(String examId) async {
    return dbService.getExamSections(examId);
  }

  Future<List<ExamQuestionModel>> getExamQuestions(String examId) async {
    return dbService.getExamQuestions(examId);
  }

  Future<void> submitExam({
    required ExamSubmissionModel submission,
    required List<WrongQuestionModel> wrongQuestions,
  }) async {
    await dbService.submitExamResult(submission, wrongQuestions);
  }

  Future<List<ExamSubmissionModel>> getSubmissions(String examId) async {
    return dbService.getExamSubmissions(examId);
  }

  Future<List<ExamSubmissionModel>> getAllSubmissions() async {
    return dbService.getAllExamSubmissions();
  }

  Future<Map<String, int>> getLatestExamScores() async {
    return dbService.getLatestExamScores();
  }

  Future<Map<String, ExamQuestionModel>> getExamQuestionsByIds(
    List<String> questionIds,
  ) async {
    return dbService.getExamQuestionsByIds(questionIds);
  }

  Future<List<WrongQuestionModel>> getWrongQuestions({
    String? examId,
    WrongQuestionStatus? status,
  }) async {
    return dbService.getWrongQuestions(examId: examId, status: status);
  }

  Future<void> updateWrongQuestionStatus(
    String id,
    WrongQuestionStatus status,
  ) async {
    await dbService.updateWrongQuestionStatus(id, status);
  }
}
