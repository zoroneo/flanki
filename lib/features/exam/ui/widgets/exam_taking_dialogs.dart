import 'package:material_ui/material_ui.dart' as m;
import 'package:go_router/go_router.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/adaptive_modal.dart';
import '../../../../core/widgets/flanki_hairline_card.dart';
import '../../providers/exam_session_notifier.dart';

class ExamTakingDialogs {
  const ExamTakingDialogs._();

  static void showConfirmSubmit({
    required BuildContext context,
    required ExamSessionState state,
    required ExamSessionNotifier notifier,
  }) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colors = context.colors;
    final unanswered = state.questions.length - state.answeredCount;
    final isWarning = unanswered > 0;

    m.showDialog(
      context: context,
      barrierDismissible: true,
      builder: (ctx) => AdaptiveModal.wrapMaterialTheme(
        ctx,
        Center(
          child: Container(
            constraints: const BoxConstraints(
              maxWidth: AppDimensions.dialogSmMaxWidth,
            ),
            margin: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            child: FlankiHairlineCard(
              borderRadius: AppRadius.borderXl,
              padding: AppEdgeInsets.all20,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: AppDimensions.iconBadgeSize,
                        height: AppDimensions.iconBadgeSize,
                        decoration: BoxDecoration(
                          color: isWarning
                              ? colors.cramAmberBg
                              : colors.surfaceSubtle,
                          borderRadius: AppRadius.borderMd,
                        ),
                        child: Icon(
                          isWarning
                              ? LucideIcons.triangleAlert
                              : LucideIcons.check,
                          size: AppIconSize.md,
                          color: isWarning
                              ? colors.ratingHardInk
                              : theme.colorScheme.foreground,
                        ),
                      ),
                      AppGaps.h12,
                      Expanded(
                        child: Text(
                          l10n.confirmSubmitExamTitle,
                          style: theme.typography.large.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  AppGaps.v12,
                  Text(
                    isWarning
                        ? l10n.confirmSubmitUnfinished(unanswered)
                        : l10n.confirmSubmitFinished,
                    style: theme.typography.small.copyWith(
                      color: theme.colorScheme.mutedForeground,
                      height: AppTypography.lineHeightNormal,
                    ),
                  ),
                  AppGaps.v20,
                  Row(
                    children: [
                      Expanded(
                        child: OutlineButton(
                          alignment: Alignment.center,
                          onPressed: () => Navigator.pop(ctx),
                          child: Text(
                            l10n.continueExam,
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                      AppGaps.h12,
                      Expanded(
                        child: PrimaryButton(
                          alignment: Alignment.center,
                          onPressed: () {
                            Navigator.pop(ctx);
                            notifier.submitExam();
                          },
                          child: Text(
                            l10n.submitExamNow,
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  static void showConfirmExit(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colors = context.colors;
    final router = GoRouter.of(context);

    m.showDialog(
      context: context,
      barrierDismissible: true,
      builder: (ctx) => AdaptiveModal.wrapMaterialTheme(
        ctx,
        Center(
          child: Container(
            constraints: const BoxConstraints(
              maxWidth: AppDimensions.dialogSmMaxWidth,
            ),
            margin: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            child: FlankiHairlineCard(
              borderRadius: AppRadius.borderXl,
              padding: AppEdgeInsets.all20,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: AppDimensions.iconBadgeSize,
                        height: AppDimensions.iconBadgeSize,
                        decoration: BoxDecoration(
                          color: colors.ratingAgainSoft,
                          borderRadius: AppRadius.borderMd,
                        ),
                        child: Icon(
                          LucideIcons.triangleAlert,
                          size: AppIconSize.md,
                          color: colors.ratingAgainInk,
                        ),
                      ),
                      AppGaps.h12,
                      Expanded(
                        child: Text(
                          l10n.confirmExitExamTitle,
                          style: theme.typography.large.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  AppGaps.v12,
                  Text(
                    l10n.confirmExitExamDesc,
                    style: theme.typography.small.copyWith(
                      color: theme.colorScheme.mutedForeground,
                      height: AppTypography.lineHeightNormal,
                    ),
                  ),
                  AppGaps.v20,
                  Row(
                    children: [
                      Expanded(
                        child: OutlineButton(
                          alignment: Alignment.center,
                          onPressed: () => Navigator.pop(ctx),
                          child: Text(
                            l10n.stayInExam,
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                      AppGaps.h12,
                      Expanded(
                        child: DestructiveButton(
                          alignment: Alignment.center,
                          onPressed: () {
                            Navigator.pop(ctx);
                            router.pop();
                          },
                          child: Text(
                            l10n.exitExam,
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
