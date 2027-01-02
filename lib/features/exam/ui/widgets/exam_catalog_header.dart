import 'package:shadcn_flutter/shadcn_flutter.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/flanki_desktop_header.dart';
import '../../../../core/widgets/flanki_hairline_card.dart';
import '../../../../core/widgets/flanki_progress_bar.dart';
import '../../../../core/widgets/flanki_status_pill.dart';

/// Desktop 56px header with exam count pill, search box, and refresh button.
class ExamCatalogDesktopHeader extends StatelessWidget {
  final int paperCount;
  final ValueNotifier<String> searchQuery;
  final VoidCallback onRefresh;
  final VoidCallback? onOpenAnalytics;
  final VoidCallback? onOpenDictation;

  const ExamCatalogDesktopHeader({
    super.key,
    required this.paperCount,
    required this.searchQuery,
    required this.onRefresh,
    this.onOpenAnalytics,
    this.onOpenDictation,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return FlankiDesktopHeader(
      child: Row(
        children: [
          Expanded(
            child: Row(
              children: [
                Flexible(
                  child: Text(
                    l10n.examBank,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.textStyles.h4.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                AppGaps.h8,
                FlankiStatusPill(
                  label: l10n.examCountPill(paperCount),
                  tone: FlankiPillTone.neutral,
                  padding: AppEdgeInsets.h8v4,
                  fontSize: AppTypography.sub,
                ),
              ],
            ),
          ),
          AppGaps.h12,
          SizedBox(
            width: 280,
            height: AppDimensions.buttonHeightStandard,
            child: TextField(
              features: const [
                InputFeature.leading(
                  Icon(LucideIcons.search, size: AppIconSize.sm),
                ),
              ],
              placeholder: Text(l10n.searchExamsPlaceholder),
              onChanged: (val) => searchQuery.value = val,
            ),
          ),
          if (onOpenDictation != null) ...[
            AppGaps.h8,
            Tooltip(
              tooltip: (context) => TooltipContainer(
                child: Text(l10n.examDictationShortcutTooltip),
              ),
              child: SizedBox(
                width: AppDimensions.buttonHeightStandard,
                height: AppDimensions.buttonHeightStandard,
                child: IconButton.outline(
                  size: ButtonSize.small,
                  icon: const Icon(
                    LucideIcons.headphones,
                    size: AppIconSize.md,
                  ),
                  onPressed: onOpenDictation,
                ),
              ),
            ),
          ],
          if (onOpenAnalytics != null) ...[
            AppGaps.h8,
            Tooltip(
              tooltip: (context) =>
                  TooltipContainer(child: Text(l10n.examAnalyticsTooltip)),
              child: SizedBox(
                width: AppDimensions.buttonHeightStandard,
                height: AppDimensions.buttonHeightStandard,
                child: IconButton.outline(
                  size: ButtonSize.small,
                  icon: const Icon(
                    LucideIcons.trendingUp,
                    size: AppIconSize.md,
                  ),
                  onPressed: onOpenAnalytics,
                ),
              ),
            ),
          ],
          AppGaps.h8,
          Tooltip(
            tooltip: (context) =>
                TooltipContainer(child: Text(l10n.refreshTooltip)),
            child: SizedBox(
              width: AppDimensions.buttonHeightStandard,
              height: AppDimensions.buttonHeightStandard,
              child: IconButton.outline(
                size: ButtonSize.small,
                icon: const Icon(LucideIcons.rotateCw, size: AppIconSize.md),
                onPressed: onRefresh,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Desktop split KPI strip combining completion progress and Wrong Notebook CTA.
class ExamCatalogDesktopStatsStrip extends StatelessWidget {
  final int completedCount;
  final int totalPapers;
  final int unresolvedCount;
  final VoidCallback onOpenWrongNotebook;

  const ExamCatalogDesktopStatsStrip({
    super.key,
    required this.completedCount,
    required this.totalPapers,
    required this.unresolvedCount,
    required this.onOpenWrongNotebook,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.colors;
    final l10n = context.l10n;
    final ratio = totalPapers > 0
        ? (completedCount / totalPapers).clamp(0.0, 1.0)
        : 0.0;
    final percent = (ratio * 100).round();
    final hasWrong = unresolvedCount > 0;

    return FlankiHairlineCard(
      padding: AppEdgeInsets.zero,
      clipAntiAlias: true,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              flex: 7,
              child: Padding(
                padding: AppEdgeInsets.all16,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '$completedCount / $totalPapers',
                          style: context.textStyles.smallSemiBold.copyWith(
                            fontFamily: AppTypography.fontFamilyMono,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                        Text(
                          '$percent%',
                          style: context.textStyles.smallSemiBold.copyWith(
                            fontFamily: AppTypography.fontFamilyMono,
                            color: theme.colorScheme.mutedForeground,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                    ),
                    AppGaps.v8,
                    FlankiProgressBar(value: ratio),
                  ],
                ),
              ),
            ),
            const VerticalDivider(width: AppDimensions.hairline),
            Expanded(
              flex: 5,
              child: MouseRegion(
                cursor: SystemMouseCursors.click,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: onOpenWrongNotebook,
                  child: Container(
                    color: hasWrong
                        ? colors.ratingAgainSoft
                        : colors.surfaceSubtle,
                    padding: AppEdgeInsets.all16,
                    child: Row(
                      children: [
                        Icon(
                          LucideIcons.filePenLine,
                          size: AppIconSize.md,
                          color: hasWrong
                              ? colors.ratingAgainInk
                              : theme.colorScheme.foreground,
                        ),
                        AppGaps.h12,
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                l10n.wrongNotebook,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: context.textStyles.navBold.copyWith(
                                  color: hasWrong
                                      ? colors.ratingAgainInk
                                      : theme.colorScheme.foreground,
                                ),
                              ),
                              AppGaps.v2,
                              Text(
                                l10n.examWrongStripDesc(unresolvedCount),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: context.textStyles.xSmall.copyWith(
                                  color: hasWrong
                                      ? colors.ratingAgainInk.withValues(
                                          alpha: 0.85,
                                        )
                                      : theme.colorScheme.mutedForeground,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        AppGaps.h8,
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              l10n.examReviewAction,
                              style: context.textStyles.navBold.copyWith(
                                color: hasWrong
                                    ? colors.ratingAgainInk
                                    : theme.colorScheme.foreground,
                              ),
                            ),
                            AppGaps.h2,
                            Icon(
                              LucideIcons.chevronRight,
                              size: AppIconSize.sm,
                              color: hasWrong
                                  ? colors.ratingAgainInk
                                  : theme.colorScheme.foreground,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Mobile Wrong Notebook navigation strip in [ExamCatalogScreen].
class ExamWrongNotebookStrip extends StatelessWidget {
  final int unresolvedCount;
  final VoidCallback onTap;

  const ExamWrongNotebookStrip({
    super.key,
    required this.unresolvedCount,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;

    return Semantics(
      button: true,
      label: l10n.wrongNotebook,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          child: Container(
            padding: AppEdgeInsets.all16,
            decoration: BoxDecoration(
              color: colors.surfaceSubtle,
              borderRadius: AppRadius.borderLg,
            ),
            child: Row(
              children: [
                Container(
                  width: AppDimensions.iconBadgeSize,
                  height: AppDimensions.iconBadgeSize,
                  decoration: BoxDecoration(
                    color: colors.ratingAgainSoft,
                    borderRadius: AppRadius.borderMd,
                  ),
                  child: Icon(
                    LucideIcons.filePenLine,
                    size: AppIconSize.md,
                    color: colors.ratingAgainInk,
                  ),
                ),
                AppGaps.h12,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        l10n.wrongNotebook,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.textStyles.smallSemiBold,
                      ),
                      AppGaps.v2,
                      Text(
                        l10n.examWrongStripDesc(unresolvedCount),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.textStyles.xSmallMuted.copyWith(
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                ),
                AppGaps.h8,
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      l10n.examReviewAction,
                      style: context.textStyles.nav.copyWith(
                        color: colors.ratingAgainInk,
                      ),
                    ),
                    AppGaps.h2,
                    Icon(
                      LucideIcons.chevronRight,
                      size: AppIconSize.sm,
                      color: colors.ratingAgainInk,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
