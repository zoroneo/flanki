import 'package:material_ui/material_ui.dart' as m;
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart';

import '../../../../core/fsrs/fsrs_engine_service.dart';
import '../../../../core/models/card.dart';
import '../../../../core/theme/app_tokens.dart';

class StudyRatingBar extends StatelessWidget {
  final Map<ReviewRating, String> intervals;
  final bool isMobile;
  final ValueChanged<ReviewRating> onRate;

  const StudyRatingBar({
    super.key,
    required this.intervals,
    required this.isMobile,
    required this.onRate,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;

    return Row(
      children: [
        Expanded(
          child: RatingButton(
            label: l10n.ratingAgain,
            shortcutHint: isMobile ? null : '1',
            interval:
                intervals[ReviewRating.again] ??
                '< ${l10n.intervalMinutes(FsrsEngineService.fallbackAgainMinutes)}',
            backgroundColor: colors.ratingAgainSoft,
            foregroundColor: colors.ratingAgainInk,
            borderColor: colors.ratingAgain.withValues(alpha: 0.35),
            onTap: () => onRate(ReviewRating.again),
          ),
        ),
        AppGaps.h8,
        Expanded(
          child: RatingButton(
            label: l10n.ratingHard,
            shortcutHint: isMobile ? null : '2',
            interval:
                intervals[ReviewRating.hard] ??
                l10n.intervalDays(FsrsEngineService.fallbackHardIntervalDays),
            backgroundColor: colors.ratingHardSoft,
            foregroundColor: colors.ratingHardInk,
            borderColor: colors.ratingHard.withValues(alpha: 0.35),
            onTap: () => onRate(ReviewRating.hard),
          ),
        ),
        AppGaps.h8,
        Expanded(
          child: RatingButton(
            label: l10n.ratingGood,
            shortcutHint: isMobile ? null : '3',
            interval:
                intervals[ReviewRating.good] ??
                l10n.intervalDays(FsrsEngineService.fallbackGoodIntervalDays),
            backgroundColor: colors.ratingGoodSoft,
            foregroundColor: colors.ratingGoodInk,
            borderColor: colors.ratingGood.withValues(alpha: 0.35),
            onTap: () => onRate(ReviewRating.good),
          ),
        ),
        AppGaps.h8,
        Expanded(
          child: RatingButton(
            label: l10n.ratingEasy,
            shortcutHint: isMobile ? null : '4',
            interval:
                intervals[ReviewRating.easy] ??
                l10n.intervalDays(FsrsEngineService.fallbackEasyIntervalDays),
            backgroundColor: colors.ratingEasySoft,
            foregroundColor: colors.ratingEasyInk,
            borderColor: colors.ratingEasy.withValues(alpha: 0.35),
            onTap: () => onRate(ReviewRating.easy),
          ),
        ),
      ],
    );
  }
}

class RatingButton extends HookWidget {
  final String label;
  final String interval;
  final String? shortcutHint;
  final m.Color backgroundColor;
  final m.Color? foregroundColor;
  final m.Color? borderColor;
  final VoidCallback onTap;

  const RatingButton({
    super.key,
    required this.label,
    required this.interval,
    this.shortcutHint,
    required this.backgroundColor,
    this.foregroundColor,
    this.borderColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isPressed = useState(false);
    final fg = foregroundColor ?? AppColors.white;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTapDown: (_) => isPressed.value = true,
        onTapUp: (_) => isPressed.value = false,
        onTapCancel: () => isPressed.value = false,
        onTap: onTap,
        child: AnimatedScale(
          scale: isPressed.value
              ? AppThemeValues.ratingButtonPressedScale
              : 1.0,
          duration: AppDurations.quick,
          curve: Curves.easeOutCubic,
          child: Container(
            constraints: const BoxConstraints(
              minHeight: AppDimensions.ratingButtonMinHeight + AppSpacing.xs,
            ),
            padding: AppEdgeInsets.h4v2,
            decoration: BoxDecoration(
              color: backgroundColor,
              borderRadius: AppRadius.borderMd,
              border: borderColor != null
                  ? Border.all(
                      color: borderColor!,
                      width: AppDimensions.hairline,
                    )
                  : null,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildLabelRow(context, fg),
                AppGaps.v2,
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    interval,
                    maxLines: 1,
                    style: context.textStyles.sub.copyWith(
                      color: fg.withValues(alpha: 0.9),
                      fontWeight: FontWeight.w500,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLabelRow(BuildContext context, m.Color fg) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            label,
            maxLines: 1,
            style: context.textStyles.navBold.copyWith(color: fg),
          ),
          if (shortcutHint != null) ...[
            AppGaps.h4,
            Container(
              padding: AppEdgeInsets.ratingKeyBadge,
              decoration: BoxDecoration(
                color: fg.withValues(alpha: 0.14),
                borderRadius: AppRadius.borderSm,
              ),
              child: Text(
                shortcutHint!,
                style: context.textStyles.badge.copyWith(color: fg),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
