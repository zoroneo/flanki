import 'package:go_router/go_router.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/flanki_hairline_card.dart';
import '../../../../core/widgets/flanki_status_pill.dart';
import '../../../../router/app_router.dart';
import '../../models/exam_models.dart';
import '../../providers/exam_catalog_notifier.dart';

/// Adaptive-height Stitch exam card displaying metadata, download state,
/// latest attempt score, and a single primary CTA on the featured card.
class ExamPaperCard extends StatelessWidget {
  final ExamPaperModel paper;
  final ExamCatalogNotifier notifier;
  final bool isDesktop;
  final bool isFeatured;
  final int? latestScore;

  const ExamPaperCard({
    super.key,
    required this.paper,
    required this.notifier,
    this.isDesktop = false,
    this.isFeatured = false,
    this.latestScore,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.colors;
    final l10n = context.l10n;

    return FlankiHairlineCard(
      padding: isDesktop ? AppEdgeInsets.all20 : AppEdgeInsets.all16,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: Row(
                  children: [
                    FlankiStatusPill(
                      label: '${paper.category.code} ${paper.level}',
                      tone: FlankiPillTone.neutral,
                      padding: AppEdgeInsets.h8v4,
                      fontSize: AppTypography.sub,
                    ),
                    AppGaps.h8,
                    Flexible(
                      child: Text(
                        l10n.examDurationAndQuestions(
                          paper.durationMinutes,
                          paper.totalQuestions,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.textStyles.xSmallMuted.copyWith(
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              AppGaps.h8,
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    paper.isDownloaded
                        ? LucideIcons.circleCheck
                        : LucideIcons.cloudDownload,
                    size: AppIconSize.sm,
                    color: paper.isDownloaded
                        ? colors.ratingEasyInk
                        : theme.colorScheme.mutedForeground,
                  ),
                  AppGaps.h4,
                  Text(
                    paper.isDownloaded
                        ? l10n.examDownloadedBadge
                        : l10n.examNotDownloadedBadge,
                    style: context.textStyles.xSmall.copyWith(
                      fontWeight: paper.isDownloaded
                          ? FontWeight.w500
                          : FontWeight.w400,
                      color: paper.isDownloaded
                          ? colors.ratingEasyInk
                          : theme.colorScheme.mutedForeground,
                    ),
                  ),
                ],
              ),
            ],
          ),
          AppGaps.v12,
          Text(
            paper.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: context.textStyles.bodySemiBold,
          ),
          if (paper.description.trim().isNotEmpty) ...[
            AppGaps.v4,
            Text(
              paper.description.trim(),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: context.textStyles.nav.copyWith(
                fontWeight: FontWeight.w400,
                color: theme.colorScheme.mutedForeground,
              ),
            ),
          ],
          AppGaps.v12,
          if (isDesktop) ...[
            Divider(
              height: AppDimensions.hairline,
              thickness: AppDimensions.hairline,
              color: colors.borderHairline,
            ),
            AppGaps.v12,
            Row(
              children: [
                Expanded(
                  child: Text(
                    latestScore != null
                        ? l10n.examLatestScoreLabel(
                            latestScore!,
                            paper.totalQuestions,
                          )
                        : l10n.examDurationAndQuestions(
                            paper.durationMinutes,
                            paper.totalQuestions,
                          ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.textStyles.xSmallMuted.copyWith(
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
                AppGaps.h8,
                if (isFeatured)
                  SizedBox(
                    height: AppDimensions.buttonHeightStandard,
                    child: PrimaryButton(
                      size: ButtonSize.small,
                      alignment: Alignment.center,
                      onPressed: () =>
                          context.push(AppRoutes.examTaking(paper.id)),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(l10n.takeExam, maxLines: 1, softWrap: false),
                          AppGaps.h4,
                          const Icon(
                            LucideIcons.arrowRight,
                            size: AppIconSize.sm,
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: paper.isDownloaded
                        ? () => context.push(AppRoutes.examTaking(paper.id))
                        : () => notifier.downloadExam(paper.id),
                    child: MouseRegion(
                      cursor: SystemMouseCursors.click,
                      child: Container(
                        height: AppDimensions.buttonHeightStandard,
                        padding: AppEdgeInsets.h12,
                        decoration: BoxDecoration(
                          color: colors.surfaceSubtle,
                          borderRadius: AppRadius.borderMd,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (!paper.isDownloaded) ...[
                              Icon(
                                LucideIcons.download,
                                size: AppIconSize.sm,
                                color: theme.colorScheme.foreground,
                              ),
                              AppGaps.h4,
                            ],
                            Text(
                              paper.isDownloaded
                                  ? l10n.takeExam
                                  : l10n.downloadExam,
                              maxLines: 1,
                              softWrap: false,
                              style: context.textStyles.nav.copyWith(
                                color: theme.colorScheme.foreground,
                              ),
                            ),
                            if (paper.isDownloaded) ...[
                              AppGaps.h2,
                              Icon(
                                LucideIcons.chevronRight,
                                size: AppIconSize.sm,
                                color: theme.colorScheme.foreground,
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ] else if (isFeatured)
            SizedBox(
              width: double.infinity,
              child: PrimaryButton(
                onPressed: () => context.push(AppRoutes.examTaking(paper.id)),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(l10n.takeExam),
                    AppGaps.h6,
                    const Icon(LucideIcons.arrowRight, size: AppIconSize.sm),
                  ],
                ),
              ),
            )
          else ...[
            Divider(
              height: AppDimensions.hairline,
              thickness: AppDimensions.hairline,
              color: colors.borderHairline,
            ),
            AppGaps.v10,
            Row(
              children: [
                Expanded(
                  child: Text(
                    latestScore != null
                        ? l10n.examLatestScoreLabel(
                            latestScore!,
                            paper.totalQuestions,
                          )
                        : (paper.isDownloaded
                              ? l10n.examDownloadedBadge
                              : l10n.examNotDownloadedBadge),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.textStyles.xSmallMuted.copyWith(
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
                AppGaps.h8,
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: paper.isDownloaded
                      ? () => context.push(AppRoutes.examTaking(paper.id))
                      : () => notifier.downloadExam(paper.id),
                  child: MouseRegion(
                    cursor: SystemMouseCursors.click,
                    child: Padding(
                      padding: AppEdgeInsets.v4,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (!paper.isDownloaded) ...[
                            Icon(
                              LucideIcons.download,
                              size: AppIconSize.sm,
                              color: theme.colorScheme.foreground,
                            ),
                            AppGaps.h4,
                          ],
                          Text(
                            paper.isDownloaded
                                ? l10n.takeExam
                                : l10n.downloadExam,
                            style: context.textStyles.nav.copyWith(
                              color: theme.colorScheme.foreground,
                            ),
                          ),
                          if (paper.isDownloaded) ...[
                            AppGaps.h2,
                            Icon(
                              LucideIcons.chevronRight,
                              size: AppIconSize.sm,
                              color: theme.colorScheme.foreground,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
