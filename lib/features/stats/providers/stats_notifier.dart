import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/config/app_config.dart';
import '../../../core/database/data_change_bus.dart';
import '../../../core/database/database_service.dart';
import '../../../core/models/card.dart';
import '../../../core/services/study_timer_service.dart';
import '../../../core/theme/app_tokens.dart';
import '../models/stats_state.dart';

export '../models/stats_state.dart';

part 'stats_notifier.g.dart';

@Riverpod(keepAlive: true, name: 'statsNotifierProvider')
class StatsNotifier extends _$StatsNotifier {
  StatsPeriod _period = StatsPeriod.days30;

  @override
  StatsData build() {
    final sub = DataChangeBus.instance.stream.listen((scope) {
      if (scope == DataScope.all ||
          scope == DataScope.reviews ||
          scope == DataScope.cards) {
        refresh();
      }
    });
    ref.onDispose(sub.cancel);
    return _computeStats();
  }

  void refresh() {
    state = _computeStats();
  }

  void setPeriod(StatsPeriod period) {
    if (_period == period) return;
    _period = period;
    state = _computeStats();
  }

  void recordStudyDuration(int seconds) {
    StudyTimerService.instance.recordStudyDuration(seconds);
  }

  StatsData _computeStats() {
    final now = DateTime.now();
    final todayStart = DateTime(now.year, now.month, now.day);
    final forecast = List<int>.filled(7, 0);

    final cards = DatabaseService.instance.getAllCards();
    int matureCount = 0;
    int learningCount = 0;
    int newCount = 0;
    for (final card in cards) {
      if (card.isSuspended) continue;
      if (card.reps == 0) {
        newCount++;
      } else if (card.intervalDays >= 21) {
        matureCount++;
      } else {
        learningCount++;
      }
      final due = card.due;
      if (due != null) {
        final dueLocal = due.toLocal();
        final dueDay = DateTime(dueLocal.year, dueLocal.month, dueLocal.day);
        final diffDays = dueDay.difference(todayStart).inDays;
        if (diffDays <= 0) {
          forecast[0]++;
        } else if (diffDays < 7) {
          forecast[diffDays]++;
        }
      }
    }

    final logs = DatabaseService.instance.getAllReviewLogs();
    if (logs.isEmpty) {
      return StatsData.initial().copyWith(
        period: _period,
        matureCardsCount: matureCount,
        learningCardsCount: learningCount,
        newCardsCount: newCount,
        forecastNext7Days: forecast,
      );
    }

    final yesterdayStart = todayStart.subtract(AppDurations.day1);
    final periodCutoff = _period.days > 0
        ? todayStart.subtract(Duration(days: _period.days - 1))
        : null;

    int reviewedToday = 0;
    int reviewedYesterday = 0;
    int periodReviews = 0;
    int successfulPeriodReviews = 0;

    // Group reviews by Day (yyyy-mm-dd)
    final reviewsPerDay = <String, int>{};

    for (final log in logs) {
      if (periodCutoff == null || !log.reviewTime.isBefore(periodCutoff)) {
        periodReviews++;
        if (log.rating != ReviewRating.again) {
          successfulPeriodReviews++;
        }
      }

      if (!log.reviewTime.isBefore(todayStart)) {
        reviewedToday++;
      } else if (!log.reviewTime.isBefore(yesterdayStart)) {
        reviewedYesterday++;
      }

      final dayKey = AppConfig.formatDayKey(log.reviewTime);
      reviewsPerDay[dayKey] = (reviewsPerDay[dayKey] ?? 0) + 1;
    }

    final retention = periodReviews > 0
        ? (successfulPeriodReviews / periodReviews)
        : 0.0;

    // Study time: prefer tracked real duration, or fallback to configured seconds per card
    final trackedSeconds = StudyTimerService.instance.trackedStudySecondsToday;
    final studyTimeMinutes = trackedSeconds > 0
        ? (trackedSeconds / 60).ceil()
        : (reviewedToday * AppConfig.fallbackSecondsPerCard / 60).round();
    final avgSecondsPerCard = reviewedToday > 0
        ? (trackedSeconds > 0
              ? (trackedSeconds / reviewedToday).round()
              : AppConfig.fallbackSecondsPerCard)
        : 0;

    // Calculate Streak
    int streak = 0;
    var checkDate = todayStart;

    // Check if reviewed today, if not check from yesterday
    final todayKey = AppConfig.formatDayKey(checkDate);
    if ((reviewsPerDay[todayKey] ?? 0) == 0) {
      checkDate = checkDate.subtract(AppDurations.day1);
    }

    while (true) {
      final key = AppConfig.formatDayKey(checkDate);
      if ((reviewsPerDay[key] ?? 0) > 0) {
        streak++;
        checkDate = checkDate.subtract(AppDurations.day1);
      } else {
        break;
      }
    }

    // Build heatmap matrix (totalWeeks x 7 days)
    // Last column is current week
    const int totalWeeks = AppConfig.heatmapTotalWeeks;
    final heatmap = List.generate(totalWeeks, (_) => List.filled(7, 0));
    final currentWeekday = now.weekday; // 1: Mon .. 7: Sun

    for (int w = totalWeeks - 1; w >= 0; w--) {
      for (int d = 6; d >= 0; d--) {
        final daysAgo = ((totalWeeks - 1 - w) * 7) + (currentWeekday - 1 - d);
        if (daysAgo >= 0) {
          final targetDay = todayStart.subtract(Duration(days: daysAgo));
          final key = AppConfig.formatDayKey(targetDay);
          final count = reviewsPerDay[key] ?? 0;

          int level = 0;
          if (count >= AppConfig.heatmapLevel3Threshold) {
            level = 3;
          } else if (count >= AppConfig.heatmapLevel2Threshold) {
            level = 2;
          } else if (count >= AppConfig.heatmapLevel1Threshold) {
            level = 1;
          }
          heatmap[w][d] = level;
        }
      }
    }

    return StatsData(
      retentionRate: retention,
      reviewedToday: reviewedToday,
      totalReviews: logs.length,
      studyTimeMinutes: studyTimeMinutes,
      streakDays: streak,
      heatmapLevels: heatmap,
      period: _period,
      reviewedYesterday: reviewedYesterday,
      avgSecondsPerCard: avgSecondsPerCard,
      matureCardsCount: matureCount,
      learningCardsCount: learningCount,
      newCardsCount: newCount,
      forecastNext7Days: forecast,
    );
  }
}
