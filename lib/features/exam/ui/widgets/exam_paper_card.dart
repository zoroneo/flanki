import 'package:go_router/go_router.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/flanki_hairline_card.dart';
import '../../../../core/widgets/flanki_status_pill.dart';
import '../../../../router/app_router.dart';
import '../../models/exam_models.dart';
import '../../providers/exam_catalog_notifier.dart';
import 'exam_launch_modal.dart';

/// Adaptive-height Stitch exam card displaying metadata, download state,
/// latest attempt score, and a single primary CTA on the featured card.
class ExamPaperCard extends StatelessWidget {
  final ExamPaperModel paper;
  final ExamCatalogNotifier notifier;
  final bool isDesktop;
  final bool isFeatured;
  final bool isDownloading;
  final int? latestScore;

  const ExamPaperCard({
    super.key,
    required this.paper,
    required this.notifier,
    this.isDesktop = false,
    this.isFeatured = false,
    this.isDownloading = false,
    this.latestScore,
  });

  Future<void> _openExam(BuildContext context) async {
    if (paper.category == ExamCategory.toeic) {
      final config = await ExamLaunchModal.show(context, paper: paper);
      if (config == null || !context.mounted) return;
      context.push(AppRoutes.examTaking(paper.id), extra: config);
    } else {
      context.push(AppRoutes.examTaking(paper.id));
    }
  }

  VoidCallback? _actionTapHandler(BuildContext context) {
    if (paper.isDownloaded) {
      return () => _openExam(context);
    }
    if (isDownloading) return null;
    return () => notifier.downloadExam(paper.id);
  }

  Widget _buildDownloadBadge(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.colors;
    final l10n = context.l10n;

    final Color inkColor = paper.isDownloaded
        ? colors.ratingEasyInk
        : theme.colorScheme.mutedForeground;
    final String label = paper.isDownloaded
        ? l10n.examDownloadedBadge
        : l10n.examNotDownloadedBadge;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          paper.isDownloaded
              ? LucideIcons.circleCheck
              : LucideIcons.cloudDownload,
          size: AppIconSize.sm,
          color: inkColor,
        ),
        AppGaps.h4,
        Text(
          label,
          style: context.textStyles.xSmall.copyWith(
            fontWeight: paper.isDownloaded ? FontWeight.w500 : FontWeight.w400,
            color: inkColor,
          ),
        ),
      ],
    );
  }

  Widget _buildActionContent(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final Color inkColor = isDownloading
        ? theme.colorScheme.mutedForeground
        : theme.colorScheme.foreground;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (!paper.isDownloaded && isDownloading) ...[
          const SizedBox(
            width: AppIconSize.sm,
            height: AppIconSize.sm,
            child: CircularProgressIndicator(
              strokeWidth: AppDimensions.spinnerStrokeWidth,
            ),
          ),
          AppGaps.h4,
        ] else if (!paper.isDownloaded) ...[
          Icon(LucideIcons.download, size: AppIconSize.sm, color: inkColor),
          AppGaps.h4,
        ],
        Text(
          paper.isDownloaded
              ? l10n.takeExam
              : (isDownloading ? l10n.downloadingExam : l10n.downloadExam),
          maxLines: 1,
          softWrap: false,
          style: context.textStyles.nav.copyWith(color: inkColor),
        ),
        if (paper.isDownloaded) ...[
          AppGaps.h2,
          Icon(LucideIcons.chevronRight, size: AppIconSize.sm, color: inkColor),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.colors;
    final l10n = context.l10n;
    final onActionTap = _actionTapHandler(context);
    final actionCursor = isDownloading
        ? SystemMouseCursors.basic
        : SystemMouseCursors.click;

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
              if (!isDownloading) ...[
                AppGaps.h8,
                _buildDownloadBadge(context),
              ],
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
                if (latestScore != null)
                  Expanded(
                    child: Text(
                      l10n.examLatestScoreLabel(
                        latestScore!,
                        paper.totalQuestions,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.textStyles.xSmallMuted.copyWith(
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  )
                else
                  const Spacer(),
                AppGaps.h8,
                if (isFeatured)
                  SizedBox(
                    height: AppDimensions.buttonHeightStandard,
                    child: PrimaryButton(
                      size: ButtonSize.small,
                      alignment: Alignment.center,
                      onPressed: () => _openExam(context),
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
                    onTap: onActionTap,
                    child: MouseRegion(
                      cursor: actionCursor,
                      child: Container(
                        height: AppDimensions.buttonHeightStandard,
                        padding: AppEdgeInsets.h12,
                        decoration: BoxDecoration(
                          color: colors.surfaceSubtle,
                          borderRadius: AppRadius.borderMd,
                        ),
                        child: _buildActionContent(context),
                      ),
                    ),
                  ),
              ],
            ),
          ] else if (isFeatured)
            SizedBox(
              width: double.infinity,
              child: PrimaryButton(
                onPressed: () => _openExam(context),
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
                if (latestScore != null)
                  Expanded(
                    child: Text(
                      l10n.examLatestScoreLabel(
                        latestScore!,
                        paper.totalQuestions,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.textStyles.xSmallMuted.copyWith(
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  )
                else
                  const Spacer(),
                AppGaps.h8,
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: onActionTap,
                  child: MouseRegion(
                    cursor: actionCursor,
                    child: Padding(
                      padding: AppEdgeInsets.v4,
                      child: _buildActionContent(context),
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
