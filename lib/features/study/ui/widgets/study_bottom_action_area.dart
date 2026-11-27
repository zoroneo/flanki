import 'package:shadcn_flutter/shadcn_flutter.dart';

import '../../../../core/models/card.dart';
import '../../../../core/theme/app_tokens.dart';
import 'study_rating_bar.dart';

class StudyBottomActionArea extends StatelessWidget {
  final bool isFlipped;
  final bool isMobile;
  final Map<ReviewRating, String> intervals;
  final ValueChanged<ReviewRating> onRate;
  final VoidCallback onFlip;
  final double bottomHorizontalPadding;
  final dynamic l10n;

  const StudyBottomActionArea({
    super.key,
    required this.isFlipped,
    required this.isMobile,
    required this.intervals,
    required this.onRate,
    required this.onFlip,
    required this.bottomHorizontalPadding,
    required this.l10n,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.background,
        border: Border(
          top: BorderSide(
            color: theme.colorScheme.border,
            width: AppDimensions.hairline,
          ),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppDimensions.cardMaxWidth,
            ),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: bottomHorizontalPadding,
                vertical: AppSpacing.smPlus,
              ),
              child: AnimatedSwitcher(
                duration: AppDurations.switchSlide,
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeInCubic,
                transitionBuilder: (child, animation) {
                  return SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0.0, 0.15),
                      end: Offset.zero,
                    ).animate(animation),
                    child: FadeTransition(opacity: animation, child: child),
                  );
                },
                child: isFlipped
                    ? KeyedSubtree(
                        key: AppWidgetKeys.ratingBar,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            StudyRatingBar(
                              intervals: intervals,
                              isMobile: isMobile,
                              onRate: onRate,
                            ),
                            if (isMobile) ...[
                              AppGaps.v6,
                              Text(
                                l10n.studySwipeToRateHint,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                textAlign: TextAlign.center,
                                style: context.textStyles.subMuted,
                              ),
                            ],
                          ],
                        ),
                      )
                    : KeyedSubtree(
                        key: AppWidgetKeys.flipButton,
                        child: SizedBox(
                          width: double.infinity,
                          height: AppDimensions.ratingButtonMinHeight,
                          child: PrimaryButton(
                            alignment: Alignment.center,
                            onPressed: onFlip,
                            child: Text(
                              !isMobile
                                  ? '${l10n.tapToFlip}  [Space]'
                                  : l10n.tapToFlip,
                            ),
                          ),
                        ),
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
