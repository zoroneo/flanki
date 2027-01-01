/// Configuration passed when launching an exam session from [ExamLaunchModal].
class ExamLaunchConfig {
  /// Selected TOEIC parts (1–7). Empty means Full Test (all questions).
  final List<int> selectedParts;

  /// Custom time limit in minutes (`null` = default duration, `0` = untimed).
  final int? customDurationMinutes;

  /// When true, restores the saved local draft instead of starting fresh.
  final bool resumeDraft;

  const ExamLaunchConfig({
    this.selectedParts = const [],
    this.customDurationMinutes,
    this.resumeDraft = false,
  });

  bool get isUntimed => customDurationMinutes == 0;
}
