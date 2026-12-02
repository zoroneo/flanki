import 'package:shadcn_flutter/shadcn_flutter.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/flanki_hairline_card.dart';

/// Desktop 7-day due card forecast card displayed alongside card maturity.
class StatsForecastCard extends StatelessWidget {
  final List<int> forecastNext7Days;
  final DateTime? referenceDate;

  const StatsForecastCard({
    super.key,
    required this.forecastNext7Days,
    this.referenceDate,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.colors;
    final l10n = context.l10n;
    final isVi = Localizations.localeOf(context).languageCode == 'vi';
    final baseDate = referenceDate ?? DateTime.now();

    final counts = List<int>.generate(
      7,
      (i) => i < forecastNext7Days.length ? forecastNext7Days[i] : 0,
    );
    final total = counts.fold<int>(0, (sum, c) => sum + c);
    final maxCount = counts.reduce((a, b) => a > b ? a : b);

    return FlankiHairlineCard(
      padding: AppEdgeInsets.all20,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.statsForecastTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.textStyles.smallSemiBold,
                ),
              ),
              AppGaps.h8,
              Text(
                l10n.cardsCount(total),
                style: context.textStyles.xSmallMuted.copyWith(
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
          AppGaps.v12,
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (int i = 0; i < 7; i++) ...[
                _ForecastDayRow(
                  label: i == 0
                      ? l10n.statsForecastToday
                      : _weekdayLabel(
                          baseDate.add(Duration(days: i)).weekday,
                          isVi: isVi,
                        ),
                  count: counts[i],
                  maxCount: maxCount,
                  isToday: i == 0,
                  barTrackColor: colors.surfaceSubtle,
                  primaryColor: theme.colorScheme.primary,
                ),
                if (i < 6) AppGaps.v8,
              ],
            ],
          ),
        ],
      ),
    );
  }

  static String _weekdayLabel(int weekday, {required bool isVi}) {
    if (isVi) {
      return switch (weekday) {
        DateTime.monday => 'T2',
        DateTime.tuesday => 'T3',
        DateTime.wednesday => 'T4',
        DateTime.thursday => 'T5',
        DateTime.friday => 'T6',
        DateTime.saturday => 'T7',
        _ => 'CN',
      };
    }
    return switch (weekday) {
      DateTime.monday => 'Mon',
      DateTime.tuesday => 'Tue',
      DateTime.wednesday => 'Wed',
      DateTime.thursday => 'Thu',
      DateTime.friday => 'Fri',
      DateTime.saturday => 'Sat',
      _ => 'Sun',
    };
  }
}

class _ForecastDayRow extends StatelessWidget {
  final String label;
  final int count;
  final int maxCount;
  final bool isToday;
  final Color barTrackColor;
  final Color primaryColor;

  const _ForecastDayRow({
    required this.label,
    required this.count,
    required this.maxCount,
    required this.isToday,
    required this.barTrackColor,
    required this.primaryColor,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final widthFactor = maxCount == 0
        ? 0.0
        : (count / maxCount).clamp(0.0, 1.0);

    return Row(
      children: [
        SizedBox(
          width: 56,
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.textStyles.xSmall.copyWith(
              fontWeight: isToday ? FontWeight.w600 : FontWeight.w500,
              color: isToday
                  ? theme.colorScheme.foreground
                  : theme.colorScheme.mutedForeground,
            ),
          ),
        ),
        AppGaps.h8,
        Expanded(
          child: ClipRRect(
            borderRadius: AppRadius.borderFull,
            child: Container(
              height: AppSpacing.sm,
              color: barTrackColor,
              child: Align(
                alignment: Alignment.centerLeft,
                child: FractionallySizedBox(
                  widthFactor: widthFactor,
                  child: Container(
                    decoration: BoxDecoration(
                      color: isToday
                          ? primaryColor
                          : primaryColor.withValues(alpha: 0.3),
                      borderRadius: AppRadius.borderFull,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        AppGaps.h8,
        SizedBox(
          width: 32,
          child: Text(
            '$count',
            textAlign: TextAlign.end,
            style: context.textStyles.monoMetric.copyWith(
              fontWeight: isToday ? FontWeight.w600 : FontWeight.w400,
              color: isToday
                  ? theme.colorScheme.foreground
                  : theme.colorScheme.mutedForeground,
            ),
          ),
        ),
      ],
    );
  }
}
