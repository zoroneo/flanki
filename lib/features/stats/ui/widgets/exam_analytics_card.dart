import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/flanki_hairline_card.dart';
import '../../../../core/widgets/flanki_segmented_control.dart';
import '../../../../core/widgets/flanki_status_pill.dart';
import '../../../../router/app_router.dart';
import '../../../exam/models/exam_models.dart';
import '../../../exam/providers/exam_catalog_notifier.dart';
import '../../../exam/ui/widgets/exam_launch_modal.dart';
import '../../providers/exam_analytics_provider.dart';
import '../../providers/toeic_study_hub_provider.dart';
import 'exam_analytics_score_chart.dart';

const int _kEtsPaceBenchmarkSeconds = 36;

/// Combined TOEIC Exam Analytics card: 990 LC/RC trend + Part 1–7 heatmap.
class ExamAnalyticsCard extends ConsumerWidget {
  final bool isDesktop;

  const ExamAnalyticsCard({super.key, this.isDesktop = false});

  Future<void> _launchPartPractice(
    BuildContext context,
    WidgetRef ref,
    int partNumber,
  ) async {
    final papers = ref.read(examCatalogProvider).papers;
    ExamPaperModel? target;
    for (final p in papers) {
      if (p.category != ExamCategory.toeic) continue;
      if (p.isDownloaded) {
        target = p;
        break;
      }
      target ??= p;
    }

    if (target == null) {
      context.go(AppRoutes.exams);
      return;
    }

    final config = await ExamLaunchModal.show(
      context,
      paper: target,
      initialSelectedParts: [partNumber],
    );
    if (config == null || !context.mounted) return;
    context.push(AppRoutes.examTaking(target.id), extra: config);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final analytics =
        ref.watch(examAnalyticsProvider).value ??
        const ExamAnalyticsSummary.empty();
    final targetBand = ref.watch(toeicTargetBandProvider);

    return ExamAnalyticsCardView(
      summary: analytics,
      targetScore: targetBand.score,
      isDesktop: isDesktop,
      onOpenExams: () => context.go(AppRoutes.exams),
      onPracticePart: (part) => _launchPartPractice(context, ref, part),
    );
  }
}

/// Stateless/hooked presentational view for [ExamAnalyticsCard].
class ExamAnalyticsCardView extends HookWidget {
  final ExamAnalyticsSummary summary;
  final int targetScore;
  final bool isDesktop;
  final VoidCallback onOpenExams;
  final ValueChanged<int> onPracticePart;

  const ExamAnalyticsCardView({
    super.key,
    required this.summary,
    required this.targetScore,
    required this.onOpenExams,
    required this.onPracticePart,
    this.isDesktop = false,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tabIndex = useState(0); // 0 = 990 Trend, 1 = Part 1–7
    final paceSec = summary.avgSecondsPerQuestion?.round();

    return FlankiHairlineCard(
      padding: isDesktop ? AppEdgeInsets.all20 : AppEdgeInsets.all16,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              const Icon(LucideIcons.trendingUp, size: AppIconSize.sm),
              AppGaps.h8,
              Expanded(
                child: Text(
                  l10n.examAnalyticsTitle,
                  style: context.textStyles.bodySemiBold,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (paceSec != null) ...[
                AppGaps.h8,
                FlankiStatusPill(
                  label: l10n.examAnalyticsPaceChip(paceSec),
                  tone: paceSec <= _kEtsPaceBenchmarkSeconds
                      ? FlankiPillTone.success
                      : FlankiPillTone.warning,
                  borderRadius: AppRadius.borderFull,
                  padding: AppEdgeInsets.h8v4,
                  fontSize: AppTypography.sub,
                ),
              ],
            ],
          ),
          AppGaps.v12,
          FlankiSegmentedControl<int>(
            currentValue: tabIndex.value,
            useBrandFillForSelected: false,
            options: [
              (value: 0, label: l10n.examAnalyticsTabTrend),
              (value: 1, label: l10n.examAnalyticsTabParts),
            ],
            onChanged: (value) => tabIndex.value = value,
          ),
          AppGaps.v12,
          if (tabIndex.value == 0)
            _TrendTabContent(
              summary: summary,
              targetScore: targetScore,
              onOpenExams: onOpenExams,
            )
          else
            _PartHeatmapContent(
              parts: summary.partBreakdown,
              weakestPartNumber: summary.weakestPart?.partNumber,
              onPracticePart: onPracticePart,
            ),
        ],
      ),
    );
  }
}

class _TrendTabContent extends StatelessWidget {
  final ExamAnalyticsSummary summary;
  final int targetScore;
  final VoidCallback onOpenExams;

  const _TrendTabContent({
    required this.summary,
    required this.targetScore,
    required this.onOpenExams,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;

    if (summary.scoreTrend.isEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            l10n.examAnalyticsEmptyTrendTitle,
            style: context.textStyles.smallSemiBold,
          ),
          AppGaps.v4,
          Text(
            l10n.examAnalyticsEmptyTrendBody,
            style: context.textStyles.xSmallMuted,
          ),
          AppGaps.v12,
          Align(
            alignment: Alignment.centerLeft,
            child: OutlineButton(
              size: ButtonSize.small,
              onPressed: onOpenExams,
              child: Text(l10n.examAnalyticsTakeFullTestCta),
            ),
          ),
        ],
      );
    }

    final latest = summary.scoreTrend.last;
    final delta = summary.latestDelta;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.xs,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              '${latest.totalScaled}/990',
              style: context.textStyles.h4.copyWith(
                fontWeight: FontWeight.w700,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
            if (delta != null)
              FlankiStatusPill(
                label: delta >= 0 ? '+$delta' : '$delta',
                tone: delta >= 0
                    ? FlankiPillTone.success
                    : FlankiPillTone.due,
                borderRadius: AppRadius.borderFull,
                padding: AppEdgeInsets.h8v4,
                fontSize: AppTypography.sub,
              ),
            Text(
              '${l10n.examAnalyticsListeningShort} ${latest.listeningScaled} · '
              '${l10n.examAnalyticsReadingShort} ${latest.readingScaled}',
              style: context.textStyles.xSmallMuted.copyWith(
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
        AppGaps.v4,
        Text(
          '${l10n.examAnalyticsFullTestCount(summary.fullTestCount)} · '
          '${l10n.examAnalyticsPaceBenchmark(_kEtsPaceBenchmarkSeconds)}',
          style: context.textStyles.xSmallMuted,
        ),
        Divider(
          height: AppSpacing.lg,
          thickness: AppDimensions.hairline,
          color: colors.borderHairline,
        ),
        ExamAnalyticsScoreChart(
          points: summary.scoreTrend,
          targetScore: targetScore,
        ),
      ],
    );
  }
}

class _PartHeatmapContent extends StatelessWidget {
  final List<ToeicPartAnalytics> parts;
  final int? weakestPartNumber;
  final ValueChanged<int> onPracticePart;

  const _PartHeatmapContent({
    required this.parts,
    required this.weakestPartNumber,
    required this.onPracticePart,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          l10n.examAnalyticsWeakestHint,
          style: context.textStyles.xSmallMuted,
        ),
        AppGaps.v8,
        for (var i = 0; i < parts.length; i++) ...[
          if (i > 0)
            Divider(
              height: AppSpacing.md,
              thickness: AppDimensions.hairline,
              color: colors.borderHairline,
            ),
          _PartAccuracyRow(
            part: parts[i],
            isWeakest: parts[i].partNumber == weakestPartNumber,
            onTap: () => onPracticePart(parts[i].partNumber),
          ),
        ],
      ],
    );
  }
}

class _PartAccuracyRow extends StatelessWidget {
  final ToeicPartAnalytics part;
  final bool isWeakest;
  final VoidCallback onTap;

  const _PartAccuracyRow({
    required this.part,
    required this.isWeakest,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final theme = Theme.of(context);

    final Color barColor = !part.hasData
        ? colors.borderHairline
        : (part.accuracy < 0.6
              ? colors.error
              : (part.accuracy < 0.8 ? colors.warning : colors.success));

    final paceSec = part.avgSecondsPerQuestion?.round();

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Text(
                  'Part ${part.partNumber}',
                  style: context.textStyles.smallSemiBold.copyWith(
                    color: isWeakest ? colors.error : null,
                  ),
                ),
                AppGaps.h6,
                Text(
                  part.isListening
                      ? l10n.examAnalyticsListeningShort
                      : l10n.examAnalyticsReadingShort,
                  style: context.textStyles.xSmallMuted,
                ),
                const Spacer(),
                if (paceSec != null) ...[
                  Text(
                    l10n.examAnalyticsPartPace(paceSec),
                    style: context.textStyles.xSmallMuted.copyWith(
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  AppGaps.h8,
                ],
                Text(
                  part.hasData
                      ? '${part.accuracyPercent}%'
                      : l10n.examAnalyticsPartNoData,
                  style: context.textStyles.xSmallSemiBold.copyWith(
                    color: part.hasData
                        ? barColor
                        : theme.colorScheme.mutedForeground,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                AppGaps.h4,
                Icon(
                  LucideIcons.chevronRight,
                  size: AppIconSize.xsPlus,
                  color: theme.colorScheme.mutedForeground,
                ),
              ],
            ),
            AppGaps.v6,
            ClipRRect(
              borderRadius: AppRadius.borderFull,
              child: SizedBox(
                height: 6,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    ColoredBox(color: colors.surfaceSubtle),
                    if (part.hasData)
                      FractionallySizedBox(
                        alignment: Alignment.centerLeft,
                        widthFactor: part.accuracy.clamp(0.0, 1.0),
                        child: ColoredBox(color: barColor),
                      ),
                  ],
                ),
              ),
            ),
            if (part.hasData) ...[
              AppGaps.v4,
              Text(
                l10n.examAnalyticsPartAttempted(
                  part.correctCount,
                  part.attemptedCount,
                ),
                style: context.textStyles.xSmallMuted,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
