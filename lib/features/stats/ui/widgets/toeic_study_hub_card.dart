import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/flanki_hairline_card.dart';
import '../../../../core/widgets/flanki_segmented_control.dart';
import '../../../../core/widgets/flanki_status_pill.dart';
import '../../../../router/app_router.dart';
import '../../providers/toeic_study_hub_provider.dart';

String formatStudyHubActionLabel(
  AppLocalizations l10n,
  StudyHubNextAction action,
) {
  return switch (action.kind) {
    StudyHubActionKind.reviewVocabDue => l10n.studyHubActionVocabDue(
      action.count,
    ),
    StudyHubActionKind.clearGrammarGhosts => l10n.studyHubActionClearGhosts(
      action.count,
    ),
    StudyHubActionKind.clearWrongNotebook => l10n.studyHubActionWrongNotebook(
      action.count,
    ),
    StudyHubActionKind.studyNextGrammar => l10n.studyHubActionNextGrammar(
      action.subtitle ?? '',
    ),
    StudyHubActionKind.practiceWeakPart => l10n.studyHubActionPracticeWeakPart(
      action.partNumber ?? 1,
      action.count,
    ),
    StudyHubActionKind.takeMockExam => l10n.studyHubActionTakeExam,
  };
}

/// Aggregated TOEIC roadmap card shown at the top of [StatsScreen].
class ToeicStudyHubCard extends ConsumerWidget {
  final bool isDesktop;

  const ToeicStudyHubCard({super.key, this.isDesktop = false});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summary = ref.watch(toeicStudyHubProvider);
    final bandNotifier = ref.read(toeicTargetBandProvider.notifier);
    return ToeicStudyHubCardView(
      summary: summary,
      onBandChanged: bandNotifier.setBand,
      isDesktop: isDesktop,
    );
  }
}

/// Stateless presentational view for [ToeicStudyHubCard] (directly testable).
class ToeicStudyHubCardView extends StatelessWidget {
  final ToeicStudyHubSummary summary;
  final ValueChanged<ToeicTargetBand> onBandChanged;
  final bool isDesktop;

  const ToeicStudyHubCardView({
    super.key,
    required this.summary,
    required this.onBandChanged,
    this.isDesktop = false,
  });

  void _openNextAction(BuildContext context) {
    final action = summary.nextAction;
    if (action.isTabRoute) {
      context.go(action.route);
    } else {
      context.push(action.route, extra: action.extra);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final theme = Theme.of(context);

    return FlankiHairlineCard(
      padding: isDesktop ? AppEdgeInsets.all20 : AppEdgeInsets.all16,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              const Icon(LucideIcons.target, size: AppIconSize.sm),
              AppGaps.h8,
              Expanded(
                child: Text(
                  l10n.studyHubTitle,
                  style: context.textStyles.bodySemiBold,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              AppGaps.h8,
              FlankiStatusPill(
                label: l10n.studyHubOverallProgress(summary.overallPercent),
                tone: summary.overallPercent >= 80
                    ? FlankiPillTone.success
                    : FlankiPillTone.brandSoft,
                borderRadius: AppRadius.borderFull,
                padding: AppEdgeInsets.h8v4,
                fontSize: AppTypography.sub,
              ),
            ],
          ),
          AppGaps.v12,
          FlankiSegmentedControl<ToeicTargetBand>(
            currentValue: summary.band,
            useBrandFillForSelected: false,
            options: const [
              (value: ToeicTargetBand.band450, label: '450+'),
              (value: ToeicTargetBand.band650, label: '650+'),
              (value: ToeicTargetBand.band800, label: '800+'),
            ],
            onChanged: onBandChanged,
          ),
          AppGaps.v12,
          Container(
            padding: AppEdgeInsets.all12,
            decoration: BoxDecoration(
              color: colors.surfaceSubtle,
              borderRadius: AppRadius.borderMd,
              border: Border.all(
                color: colors.borderHairline,
                width: AppDimensions.hairline,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  formatStudyHubActionLabel(l10n, summary.nextAction),
                  style: context.textStyles.smallSemiBold,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                AppGaps.v10,
                SizedBox(
                  height: AppDimensions.buttonHeightStandard,
                  child: PrimaryButton(
                    size: ButtonSize.small,
                    alignment: Alignment.center,
                    onPressed: () => _openNextAction(context),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(l10n.studyHubNextActionCta),
                        AppGaps.h6,
                        const Icon(
                          LucideIcons.arrowRight,
                          size: AppIconSize.sm,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          AppGaps.v12,
          _PillarProgressRow(
            icon: LucideIcons.layers,
            title: l10n.studyHubPillarVocab,
            metric: l10n.studyHubVocabMetric(
              summary.matureCards,
              summary.dueCards,
            ),
            progress: summary.vocabProgress,
            onTap: () => context.go(AppRoutes.decks),
          ),
          Divider(
            height: AppSpacing.md,
            thickness: AppDimensions.hairline,
            color: colors.borderHairline,
          ),
          _PillarProgressRow(
            icon: LucideIcons.bookOpen,
            title: l10n.studyHubPillarGrammar,
            metric: l10n.studyHubGrammarMetric(
              summary.completedExercises,
              summary.totalExercises,
            ),
            progress: summary.grammarProgress,
            onTap: () => context.go(AppRoutes.grammar),
          ),
          Divider(
            height: AppSpacing.md,
            thickness: AppDimensions.hairline,
            color: colors.borderHairline,
          ),
          _PillarProgressRow(
            icon: LucideIcons.graduationCap,
            title: l10n.studyHubPillarExam,
            metric: l10n.studyHubExamMetric(
              summary.bestToeicScore,
              summary.band.score,
              summary.unmasteredWrongs,
            ),
            progress: summary.examProgress,
            onTap: () => context.go(AppRoutes.exams),
            barColor: theme.colorScheme.primary,
          ),
        ],
      ),
    );
  }
}

class _PillarProgressRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String metric;
  final double progress;
  final VoidCallback onTap;
  final Color? barColor;

  const _PillarProgressRow({
    required this.icon,
    required this.title,
    required this.metric,
    required this.progress,
    required this.onTap,
    this.barColor,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.colors;
    final pct = (progress.clamp(0.0, 1.0) * 100).round();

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
                Icon(
                  icon,
                  size: AppIconSize.xsPlus,
                  color: theme.colorScheme.mutedForeground,
                ),
                AppGaps.h6,
                Expanded(
                  child: Text(
                    title,
                    style: context.textStyles.smallSemiBold,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                AppGaps.h8,
                Text(
                  '$pct%',
                  style: context.textStyles.xSmallSemiBold.copyWith(
                    color: theme.colorScheme.mutedForeground,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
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
                    FractionallySizedBox(
                      alignment: Alignment.centerLeft,
                      widthFactor: progress.clamp(0.0, 1.0),
                      child: ColoredBox(
                        color: barColor ?? theme.colorScheme.primary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            AppGaps.v4,
            Text(
              metric,
              style: context.textStyles.xSmallMuted,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
