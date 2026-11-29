import 'package:shadcn_flutter/shadcn_flutter.dart';

import '../../../../core/theme/app_tokens.dart';

class ExamTakingToolbar extends StatelessWidget {
  final bool isFirst;
  final bool isLast;
  final int answeredCount;
  final int totalQuestions;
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
    required this.onPrev,
    required this.onNext,
    required this.onSubmit,
    required this.onOpenSheet,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;

    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.card,
        border: Border(top: BorderSide(color: theme.colorScheme.border)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.pageMobile,
            vertical: AppSpacing.smPlus,
          ),
          child: SizedBox(
            height: AppSpacing.xxxl,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: OutlineButton(
                    alignment: Alignment.center,
                    size: ButtonSize.small,
                    density: ButtonDensity.compact,
                    onPressed: isFirst ? null : onPrev,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          RadixIcons.arrowLeft,
                          size: AppIconSize.xsPlus,
                        ),
                        AppGaps.h4,
                        Flexible(
                          child: Text(
                            l10n.previousQuestion,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.typography.xSmall.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                AppGaps.h8,
                SizedBox(
                  width: AppSpacing.xxxl,
                  child: OutlineButton(
                    alignment: Alignment.center,
                    size: ButtonSize.small,
                    density: ButtonDensity.compact,
                    onPressed: onOpenSheet,
                    child: const Icon(
                      RadixIcons.viewGrid,
                      size: AppIconSize.sm,
                    ),
                  ),
                ),
                AppGaps.h8,
                Expanded(
                  child: PrimaryButton(
                    alignment: Alignment.center,
                    size: ButtonSize.small,
                    density: ButtonDensity.compact,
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
                            style: theme.typography.xSmall.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        AppGaps.h4,
                        Icon(
                          isLast ? RadixIcons.check : RadixIcons.arrowRight,
                          size: AppIconSize.xsPlus,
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
