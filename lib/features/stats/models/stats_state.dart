import 'package:freezed_annotation/freezed_annotation.dart';

part 'stats_state.freezed.dart';

enum StatsPeriod {
  days7(7),
  days30(30),
  days90(90),
  all(0);

  final int days;
  const StatsPeriod(this.days);
}

@freezed
abstract class StatsData with _$StatsData {
  const StatsData._();

  const factory StatsData({
    required double retentionRate,
    required int reviewedToday,
    required int totalReviews,
    required int studyTimeMinutes,
    required int streakDays,
    required List<List<int>> heatmapLevels,
    @Default(StatsPeriod.days30) StatsPeriod period,
    @Default(0) int reviewedYesterday,
    @Default(0) int avgSecondsPerCard,
    @Default(0) int matureCardsCount,
    @Default(0) int learningCardsCount,
    @Default(0) int newCardsCount,
    @Default([]) List<int> forecastNext7Days,
  }) = _StatsData;

  int get totalTrackedCards =>
      matureCardsCount + learningCardsCount + newCardsCount;

  int get reviewedTodayDelta => reviewedToday - reviewedYesterday;

  factory StatsData.initial() {
    return const StatsData(
      retentionRate: 0.0,
      reviewedToday: 0,
      totalReviews: 0,
      studyTimeMinutes: 0,
      streakDays: 0,
      heatmapLevels: [],
    );
  }
}
