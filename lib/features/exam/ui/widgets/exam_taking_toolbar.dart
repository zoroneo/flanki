import 'package:shadcn_flutter/shadcn_flutter.dart';

import '../../../../core/theme/app_tokens.dart';

/// Sticky bottom hairline toolbar for Exam Taking navigation and palette sheet.
class ExamTakingToolbar extends StatelessWidget {
  final bool isFirst;
  final bool isLast;
  final int answeredCount;
  final int totalQuestions;
  final bool isDesktop;
  final VoidCallback? onPrev;
  final VoidCallback onNext;
  final VoidCallback onSubmit;
  final VoidCallback onOpenSheet;

  const ExamTakingToolbar({
    super.key,
    required this.isFirst,
    required this.isLast,
    required this.answeredCount,
    required this.totalQuestions,
    this.isDesktop = false,
    required this.onPrev,
    required this.onNext,
    required this.onSubmit,
    required this.onOpenSheet,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.colors;
    final l10n = context.l10n;

    if (isDesktop) {
      return Container(
        decoration: BoxDecoration(
          color: theme.colorScheme.background,
          border: Border(
            top: BorderSide(
              color: colors.borderHairline,
              width: AppDimensions.hairline,
            ),
          ),
        ),
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.smPlus),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            SizedBox(
              height: AppDimensions.buttonHeightStandard,
              child: OutlineButton(
                alignment: Alignment.center,
                onPressed: isFirst ? null : onPrev,
                leading: const Icon(LucideIcons.arrowLeft, size: AppIconSize.sm),
                child: Text(l10n.previousQuestion),
              ),
            ),
            SizedBox(
              height: AppDimensions.buttonHeightStandard,
              child: PrimaryButton(
                alignment: Alignment.center,
                onPressed: isLast ? onSubmit : onNext,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(isLast ? l10n.submitExam : l10n.nextQuestion),
                    AppGaps.h6,
                    Icon(
                      isLast ? LucideIcons.check : LucideIcons.arrowRight,
                      size: AppIconSize.sm,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.background,
        border: Border(
          top: BorderSide(
            color: colors.borderHairline,
            width: AppDimensions.hairline,
          ),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: AppEdgeInsets.h16v12,
          child: SizedBox(
            height: AppDimensions.touchTargetMin,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: OutlineButton(
                    alignment: Alignment.center,
                    onPressed: isFirst ? null : onPrev,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(LucideIcons.arrowLeft, size: AppIconSize.sm),
                        AppGaps.h6,
                        Flexible(
                          child: Text(
                            l10n.previousQuestion,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: AppTypography.nav,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                AppGaps.h8,
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: onOpenSheet,
                  child: MouseRegion(
                    cursor: SystemMouseCursors.click,
                    child: Container(
                      padding: AppEdgeInsets.h12,
                      decoration: BoxDecoration(
                        color: colors.surfaceSubtle,
                        borderRadius: AppRadius.borderMd,
                        border: Border.all(
                          color: colors.borderHairline,
                          width: AppDimensions.hairline,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            LucideIcons.layoutGrid,
                            size: AppIconSize.sm,
                            color: theme.colorScheme.foreground,
                          ),
                          AppGaps.h6,
                          Text(
                            '$answeredCount/$totalQuestions',
                            style: context.textStyles.code.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                AppGaps.h8,
                Expanded(
                  child: PrimaryButton(
                    alignment: Alignment.center,
                    onPressed: isLast ? onSubmit : onNext,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(
                          child: Text(
                            isLast ? l10n.submitExam : l10n.nextQuestion,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: AppTypography.nav,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        AppGaps.h6,
                        Icon(
                          isLast ? LucideIcons.check : LucideIcons.arrowRight,
                          size: AppIconSize.sm,
                        ),
                      ],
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
}
