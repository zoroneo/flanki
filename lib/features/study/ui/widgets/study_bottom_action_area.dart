import 'package:shadcn_flutter/shadcn_flutter.dart';

import '../../../../core/models/card.dart';
import '../../../../core/theme/app_tokens.dart';
import 'study_rating_bar.dart';

class StudyBottomActionArea extends StatelessWidget {
  final bool isFlipped;
  final bool isMobile;
  final bool isDesktop;
  final double maxWidth;
  final Map<ReviewRating, String> intervals;
  final ValueChanged<ReviewRating> onRate;
  final VoidCallback onFlip;
  final double bottomHorizontalPadding;
  final dynamic l10n;

  const StudyBottomActionArea({
    super.key,
    required this.isFlipped,
    required this.isMobile,
    this.isDesktop = false,
    this.maxWidth = AppDimensions.cardMaxWidth,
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
            constraints: BoxConstraints(maxWidth: maxWidth),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: bottomHorizontalPadding,
                vertical: AppSpacing.smPlus,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AnimatedSwitcher(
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
                  if (isDesktop) ...[
                    AppGaps.v12,
                    Wrap(
                      alignment: WrapAlignment.center,
                      spacing: AppSpacing.lg,
                      runSpacing: AppSpacing.xs,
                      children: [
                        _ShortcutLegendItem(
                          keyLabel: 'Space',
                          text: '${l10n.tapToFlip} / ${l10n.ratingGood}',
                        ),
                        const _ShortcutLegendItem(
                          keyLabel: '1-4',
                          text: 'FSRS',
                        ),
                        _ShortcutLegendItem(keyLabel: 'Z', text: l10n.undo),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ShortcutLegendItem extends StatelessWidget {
  final String keyLabel;
  final String text;

  const _ShortcutLegendItem({required this.keyLabel, required this.text});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.colors;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          decoration: BoxDecoration(
            color: colors.surfaceSubtle,
            borderRadius: AppRadius.borderSm,
          ),
          child: Text(
            keyLabel,
            style: theme.typography.xSmall.copyWith(
              fontFamily: AppTypography.fontFamilyMono,
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: theme.colorScheme.foreground,
            ),
          ),
        ),
        AppGaps.h6,
        Text(
          text,
          style: context.textStyles.xSmall.copyWith(
            color: theme.colorScheme.mutedForeground,
          ),
        ),
      ],
    );
  }
}
