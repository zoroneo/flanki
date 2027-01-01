import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Serializable local snapshot of an in-progress exam attempt.
class ExamDraft {
  final String examId;
  final List<int> selectedParts;
  final Map<String, String> selectedAnswers;
  final Set<String> flaggedQuestionIds;
  final int currentIndex;
  final int remainingSeconds;
  final int totalDurationSeconds;
  final bool isUntimed;
  final DateTime updatedAt;

  const ExamDraft({
    required this.examId,
    this.selectedParts = const [],
    this.selectedAnswers = const {},
    this.flaggedQuestionIds = const {},
    this.currentIndex = 0,
    this.remainingSeconds = 0,
    this.totalDurationSeconds = 0,
    this.isUntimed = false,
    required this.updatedAt,
  });

  Map<String, dynamic> toJson() => {
    'examId': examId,
    'selectedParts': selectedParts,
    'selectedAnswers': selectedAnswers,
    'flaggedQuestionIds': flaggedQuestionIds.toList(),
    'currentIndex': currentIndex,
    'remainingSeconds': remainingSeconds,
    'totalDurationSeconds': totalDurationSeconds,
    'isUntimed': isUntimed,
    'updatedAt': updatedAt.toUtc().toIso8601String(),
  };

  factory ExamDraft.fromJson(Map<String, dynamic> json) => ExamDraft(
    examId: json['examId'] as String? ?? '',
    selectedParts: (json['selectedParts'] as List<dynamic>? ?? const [])
        .map((e) => (e as num).toInt())
        .toList(),
    selectedAnswers: (json['selectedAnswers'] as Map<String, dynamic>? ?? {})
        .map((k, v) => MapEntry(k, v.toString())),
    flaggedQuestionIds:
        (json['flaggedQuestionIds'] as List<dynamic>? ?? const [])
            .map((e) => e.toString())
            .toSet(),
    currentIndex: (json['currentIndex'] as num?)?.toInt() ?? 0,
    remainingSeconds: (json['remainingSeconds'] as num?)?.toInt() ?? 0,
    totalDurationSeconds: (json['totalDurationSeconds'] as num?)?.toInt() ?? 0,
    isUntimed: json['isUntimed'] as bool? ?? false,
    updatedAt:
        DateTime.tryParse(json['updatedAt'] as String? ?? '')?.toUtc() ??
        DateTime.now().toUtc(),
  );
}

/// Persists exam drafts locally as JSON files (zero database schema migration).
class ExamDraftService {
  static final ExamDraftService instance = ExamDraftService();

  final Directory? overrideDir;

  ExamDraftService({this.overrideDir});

  Future<Directory> _resolveDir() async {
    final base = overrideDir ?? await getApplicationDocumentsDirectory();
    final dir = Directory(p.join(base.path, 'exam_drafts'));
    if (!dir.existsSync()) {
      dir.createSync(recursive: true);
    }
    return dir;
  }

  String _safeFileName(String examId) =>
      '${examId.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_')}.json';

  Future<void> saveDraft(ExamDraft draft) async {
    try {
      final dir = await _resolveDir();
      final file = File(p.join(dir.path, _safeFileName(draft.examId)));
      await file.writeAsString(jsonEncode(draft.toJson()), flush: true);
    } catch (_) {
      // Best-effort local draft persistence.
    }
  }

  Future<ExamDraft?> loadDraft(String examId) async {
    try {
      final dir = await _resolveDir();
      final file = File(p.join(dir.path, _safeFileName(examId)));
      if (!file.existsSync()) return null;
      final raw = await file.readAsString();
      if (raw.trim().isEmpty) return null;
      final map = jsonDecode(raw) as Map<String, dynamic>;
      return ExamDraft.fromJson(map);
    } catch (_) {
      return null;
    }
  }

  Future<void> clearDraft(String examId) async {
    try {
      final dir = await _resolveDir();
      final file = File(p.join(dir.path, _safeFileName(examId)));
      if (file.existsSync()) {
        await file.delete();
      }
    } catch (_) {
      // Ignore cleanup errors.
    }
  }
}
