import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/flanki_hairline_card.dart';
import '../../../../core/widgets/flanki_segmented_control.dart';
import '../../../../core/widgets/flanki_status_pill.dart';
import '../../providers/settings_notifier.dart';
import 'fsrs_optimizer_dialog.dart';

class SpacedRepetitionCard extends ConsumerWidget {
  const SpacedRepetitionCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colors = context.colors;
    final l10n = context.l10n;
    final studySettings = ref.watch(studySettingsProvider);
    final studySettingsNotifier = ref.read(studySettingsProvider.notifier);
    final isFsrsEnabled = studySettings.fsrsEnabled;

    return FlankiHairlineCard(
      padding: AppEdgeInsets.zero,
      clipAntiAlias: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: AppEdgeInsets.all16,
            child: _buildAlgorithmSwitch(
              context,
              theme,
              l10n,
              isFsrsEnabled,
              studySettings,
              studySettingsNotifier,
            ),
          ),
          if (isFsrsEnabled) ...[
            const Divider(height: AppDimensions.hairline),
            Padding(
              padding: AppEdgeInsets.all16,
              child: _buildRetentionRates(
                context,
                l10n,
                studySettings,
                studySettingsNotifier,
              ),
            ),
            const Divider(height: AppDimensions.hairline),
            _buildFsrsOptimizerRow(
              context,
              theme,
              colors,
              l10n,
              studySettings,
            ),
          ],
          const Divider(height: AppDimensions.hairline),
          Padding(
            padding: AppEdgeInsets.all16,
            child: _buildDailyLimits(
              context,
              l10n,
              studySettings,
              studySettingsNotifier,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAlgorithmSwitch(
    BuildContext context,
    ThemeData theme,
    dynamic l10n,
    bool isFsrsEnabled,
    StudySettings studySettings,
    StudySettingsNotifier studySettingsNotifier,
  ) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.enableFsrs as String,
                style: context.textStyles.smallSemiBold,
              ),
              AppGaps.v2,
              Text(
                isFsrsEnabled
                    ? l10n.fsrsSubtitle as String
                    : l10n.sm2Subtitle as String,
                style: context.textStyles.xSmallMuted,
              ),
            ],
          ),
        ),
        AppGaps.h12,
        Switch(
          value: isFsrsEnabled,
          onChanged: (val) {
            studySettingsNotifier.updateSettings(
              studySettings.copyWith(fsrsEnabled: val),
            );
          },
        ),
      ],
    );
  }

  Widget _buildRetentionRates(
    BuildContext context,
    dynamic l10n,
    StudySettings studySettings,
    StudySettingsNotifier studySettingsNotifier,
  ) {
    final currentPct = (studySettings.desiredRetention * 100).round();
    final matchedRate = [0.80, 0.85, 0.90, 0.95].firstWhere(
      (r) => (studySettings.desiredRetention - r).abs() < 0.001,
      orElse: () => 0.90,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                l10n.targetRetentionRate('$currentPct%') as String,
                style: context.textStyles.smallSemiBold,
              ),
            ),
            AppGaps.h8,
            FlankiStatusPill(
              label: '$currentPct%',
              tone: FlankiPillTone.neutral,
              padding: AppEdgeInsets.countBadge,
            ),
          ],
        ),
        AppGaps.v4,
        Text(
          l10n.settingsRetentionRecommendation as String,
          style: context.textStyles.xSmallMuted,
        ),
        AppGaps.v10,
        FlankiSegmentedControl<double>(
          currentValue: matchedRate,
          useBrandFillForSelected: true,
          options: const [
            (value: 0.80, label: '80%'),
            (value: 0.85, label: '85%'),
            (value: 0.90, label: '90%'),
            (value: 0.95, label: '95%'),
          ],
          onChanged: (rate) {
            studySettingsNotifier.updateSettings(
              studySettings.copyWith(desiredRetention: rate),
            );
          },
        ),
      ],
    );
  }

  Widget _buildFsrsOptimizerRow(
    BuildContext context,
    ThemeData theme,
    AppColorsExtension colors,
    dynamic l10n,
    StudySettings studySettings,
  ) {
    final hasCustomWeights = studySettings.fsrsCustomParameters != null;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => FsrsOptimizerDialog.show(context),
        child: Padding(
          padding: AppEdgeInsets.h16v12,
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.xs,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          l10n.fsrsOptimizerTitle as String,
                          style: context.textStyles.smallSemiBold,
                        ),
                        FlankiStatusPill(
                          label: hasCustomWeights
                              ? l10n.fsrsWeightsCustomBadge as String
                              : l10n.fsrsWeightsDefaultBadge as String,
                          tone: hasCustomWeights
                              ? FlankiPillTone.info
                              : FlankiPillTone.neutral,
                          padding: AppEdgeInsets.h8v4,
                        ),
                      ],
                    ),
                    AppGaps.v2,
                    Text(
                      l10n.fsrsOptimizerSubtitle as String,
                      style: context.textStyles.xSmallMuted,
                    ),
                  ],
                ),
              ),
              AppGaps.h8,
              Icon(
                LucideIcons.chevronRight,
                size: AppIconSize.smPlus,
                color: theme.colorScheme.mutedForeground,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDailyLimits(
    BuildContext context,
    dynamic l10n,
    StudySettings studySettings,
    StudySettingsNotifier studySettingsNotifier,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                l10n.newCardsPerDay as String,
                style: context.textStyles.smallSemiBold,
              ),
            ),
            AppGaps.h8,
            FlankiStatusPill(
              label: '${studySettings.newCardsPerDay}',
              tone: FlankiPillTone.neutral,
              padding: AppEdgeInsets.countBadge,
            ),
          ],
        ),
        AppGaps.v8,
        FlankiSegmentedControl<int>(
          currentValue: studySettings.newCardsPerDay,
          useBrandFillForSelected: true,
          options: const [
            (value: 10, label: '10'),
            (value: 20, label: '20'),
            (value: 30, label: '30'),
            (value: 50, label: '50'),
          ],
          onChanged: (count) {
            studySettingsNotifier.updateSettings(
              studySettings.copyWith(newCardsPerDay: count),
            );
          },
        ),
        AppGaps.v16,
        Row(
          children: [
            Expanded(
              child: Text(
                l10n.maxReviewsPerDay as String,
                style: context.textStyles.smallSemiBold,
              ),
            ),
            AppGaps.h8,
            FlankiStatusPill(
              label: '${studySettings.maxReviewsPerDay}',
              tone: FlankiPillTone.neutral,
              padding: AppEdgeInsets.countBadge,
            ),
          ],
        ),
        AppGaps.v8,
        FlankiSegmentedControl<int>(
          currentValue: studySettings.maxReviewsPerDay,
          useBrandFillForSelected: true,
          options: const [
            (value: 50, label: '50'),
            (value: 100, label: '100'),
            (value: 200, label: '200'),
            (value: 500, label: '500'),
          ],
          onChanged: (count) {
            studySettingsNotifier.updateSettings(
              studySettings.copyWith(maxReviewsPerDay: count),
            );
          },
        ),
      ],
    );
  }
}
