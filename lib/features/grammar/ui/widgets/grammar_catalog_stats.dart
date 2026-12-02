import 'package:go_router/go_router.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/flanki_hairline_card.dart';
import '../../../../core/widgets/flanki_progress_bar.dart';
import '../../../../router/app_router.dart';
import '../../models/grammar_models.dart';

/// Unified Grammar mastery progress + mistake/due review callout card.
class GrammarCatalogStats extends StatelessWidget {
  final bool isCompact;
  final int totalCompleted;
  final int totalExercises;
  final int totalDues;
  final int totalGhosts;

  const GrammarCatalogStats({
    super.key,
    required this.isCompact,
    required this.totalCompleted,
    int? totalExercises,
    required this.totalDues,
    required this.totalGhosts,
  }) : totalExercises =
           totalExercises ?? GrammarConstants.defaultTotalExercisesFallback;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colors = context.colors;
    final denominator = totalExercises > 0
        ? totalExercises
        : GrammarConstants.defaultTotalExercisesFallback;
    final progressRatio = (totalCompleted / denominator).clamp(0.0, 1.0);
    final percentText = '${(progressRatio * 100).round()}%';
    final hasIssues = totalGhosts > 0 || totalDues > 0;

    final progressPane = Padding(
      padding: AppEdgeInsets.all16,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.grammarMasteredProgressLabel(
                    totalCompleted,
                    denominator,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.textStyles.nav.copyWith(
                    color: theme.colorScheme.mutedForeground,
                    fontWeight: FontWeight.w500,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
              AppGaps.h8,
              Text(
                percentText,
                style: context.textStyles.navBold.copyWith(
                  color: theme.colorScheme.foreground,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
          AppGaps.v8,
          FlankiProgressBar(value: progressRatio),
        ],
      ),
    );

    final calloutPane = _buildCalloutPane(
      context,
      theme,
      colors,
      l10n,
      hasIssues: hasIssues,
    );

    if (isCompact) {
      return FlankiHairlineCard(
        padding: AppEdgeInsets.zero,
        clipAntiAlias: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            progressPane,
            const Divider(height: AppDimensions.hairline),
            calloutPane,
          ],
        ),
      );
    }

    return FlankiHairlineCard(
      padding: AppEdgeInsets.zero,
      clipAntiAlias: true,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(flex: 7, child: progressPane),
            const VerticalDivider(width: AppDimensions.hairline),
            Expanded(flex: 5, child: calloutPane),
          ],
        ),
      ),
    );
  }

  Widget _buildCalloutPane(
    BuildContext context,
    ThemeData theme,
    AppColorsExtension colors,
    AppLocalizations l10n, {
    required bool hasIssues,
  }) {
    final canReview = totalGhosts > 0 || totalDues > 0;
    final targetMode = totalGhosts > 0
        ? GrammarPracticeMode.ghost
        : GrammarPracticeMode.due;
    final bgColor = hasIssues ? colors.ratingAgainSoft : colors.surfaceSubtle;
    final accentColor = hasIssues
        ? colors.ratingAgainInk
        : colors.ratingEasyInk;
    final labelText = hasIssues
        ? l10n.grammarGhostsAndDueSummary(totalGhosts, totalDues)
        : l10n.grammarNoMistakesSummary;

    final content = Container(
      color: bgColor,
      padding: AppEdgeInsets.h16v12,
      child: Row(
        children: [
          Icon(
            hasIssues ? LucideIcons.rotateCcw : LucideIcons.circleCheck,
            size: AppIconSize.smPlus,
            color: accentColor,
          ),
          AppGaps.h8,
          Expanded(
            child: Text(
              labelText,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.textStyles.nav.copyWith(
                fontWeight: FontWeight.w600,
                color: hasIssues
                    ? colors.ratingAgainInk
                    : theme.colorScheme.foreground,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
          if (canReview) ...[
            if (!isCompact && totalGhosts > 0 && totalDues > 0) ...[
              AppGaps.h8,
              MouseRegion(
                cursor: SystemMouseCursors.click,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => context.push(
                    AppRoutes.grammarPractice(
                      GrammarConstants.globalReviewUnitId,
                      mode: GrammarPracticeMode.due.value,
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm,
                      vertical: AppSpacing.xs,
                    ),
                    child: Text(
                      l10n.dueCards,
                      style: context.textStyles.navBold.copyWith(
                        color: theme.colorScheme.foreground,
                      ),
                    ),
                  ),
                ),
              ),
            ],
            AppGaps.h8,
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  l10n.grammarReviewMistakesAction,
                  style: context.textStyles.navBold.copyWith(
                    color: colors.ratingAgainInk,
                  ),
                ),
                AppGaps.h4,
                Icon(
                  LucideIcons.chevronRight,
                  size: AppIconSize.sm,
                  color: colors.ratingAgainInk,
                ),
              ],
            ),
          ],
        ],
      ),
    );

    if (!canReview) return content;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => context.push(
          AppRoutes.grammarPractice(
            GrammarConstants.globalReviewUnitId,
            mode: targetMode.value,
          ),
        ),
        child: content,
      ),
    );
  }
}
