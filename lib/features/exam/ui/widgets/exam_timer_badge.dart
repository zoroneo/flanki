import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../models/exam_models.dart';
import '../../providers/exam_session_notifier.dart';

/// Flat Stitch timer badge with semantic status dot and tabular monospace digits.
class ExamTimerBadge extends ConsumerWidget {
  const ExamTimerBadge({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colors = context.colors;
    final remainingSec = ref.watch(
      examSessionProvider.select((s) => s.remainingSeconds),
    );

    final mins = remainingSec ~/ ExamConstants.secondsPerMinute;
    final secs = remainingSec % ExamConstants.secondsPerMinute;
    final timeStr =
        '${mins.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
    final isUrgent = remainingSec < ExamConstants.urgentTimerSeconds;

    final dotColor = isUrgent ? colors.ratingAgain : colors.ratingEasy;
    final bgColor = isUrgent ? colors.ratingAgainSoft : colors.surfaceSubtle;
    final textColor = isUrgent
        ? colors.ratingAgainInk
        : theme.colorScheme.foreground;

    return Container(
      padding: AppEdgeInsets.h12v6,
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: AppRadius.borderMd,
        border: Border.all(
          color: colors.borderHairline,
          width: AppDimensions.hairline,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: AppDimensions.statusDotSize,
            height: AppDimensions.statusDotSize,
            decoration: BoxDecoration(
              color: dotColor,
              borderRadius: AppRadius.borderFull,
            ),
          ),
          AppGaps.h8,
          Text(
            timeStr,
            style: context.textStyles.code.copyWith(
              fontWeight: FontWeight.w600,
              color: textColor,
            ),
          ),
        ],
      ),
    );
  }
}
