import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:material_ui/material_ui.dart' as m;
import 'package:shadcn_flutter/shadcn_flutter.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/adaptive_modal.dart';
import '../../../../core/widgets/flanki_filter_chip.dart';
import '../../../../core/widgets/flanki_hairline_card.dart';
import '../../../../core/widgets/flanki_segmented_control.dart';
import '../../data/exam_draft_service.dart';
import '../../data/toeic_score_calculator.dart';
import '../../models/exam_launch_config.dart';
import '../../models/exam_models.dart';

/// Bottom sheet / dialog allowing learners to resume an unfinished attempt,
/// take the Full Test (200q / 120m), or practice selected TOEIC Parts (1–7).
class ExamLaunchModal extends HookWidget {
  final ExamPaperModel paper;
  final ExamDraft? existingDraft;
  final List<int>? initialSelectedParts;

  const ExamLaunchModal({
    super.key,
    required this.paper,
    this.existingDraft,
    this.initialSelectedParts,
  });

  static Future<ExamLaunchConfig?> show(
    BuildContext context, {
    required ExamPaperModel paper,
    ExamDraftService? draftService,
    List<int>? initialSelectedParts,
  }) async {
    final draft = await (draftService ?? ExamDraftService.instance).loadDraft(
      paper.id,
    );
    if (!context.mounted) return null;
    return m.showDialog<ExamLaunchConfig>(
      context: context,
      barrierDismissible: true,
      builder: (dialogCtx) => AdaptiveModal.wrapMaterialTheme(
        dialogCtx,
        ExamLaunchModal(
          paper: paper,
          existingDraft: draft,
          initialSelectedParts: initialSelectedParts,
        ),
      ),
    );
  }

  String _formatRemaining(int seconds) {
    final m = (seconds ~/ 60).toString().padLeft(2, '0');
    final s = (seconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final hasInitialParts =
        initialSelectedParts != null && initialSelectedParts!.isNotEmpty;
    final modeIndex = useState(hasInitialParts ? 1 : 0); // 0 = Full, 1 = Part
    final selectedParts = useState<Set<int>>(
      hasInitialParts ? initialSelectedParts!.toSet() : {5},
    );
    final timerChoice = useState<int?>(-1); // -1 = default, 0 = untimed, >0 = mins

    final draft = existingDraft;
    final draftTotal = draft == null
        ? 0
        : (draft.selectedParts.isEmpty
              ? paper.totalQuestions
              : ToeicScoreCalculator.parts
                    .where((p) => draft.selectedParts.contains(p.number))
                    .fold<int>(0, (sum, p) => sum + p.questionCount));
    final canStart =
        modeIndex.value == 0 || selectedParts.value.isNotEmpty;

    void launch() {
      if (modeIndex.value == 0) {
        Navigator.of(context).pop(const ExamLaunchConfig());
      } else {
        final parts = selectedParts.value.toList()..sort();
        final customMins = timerChoice.value == -1 ? null : timerChoice.value;
        Navigator.of(context).pop(
          ExamLaunchConfig(
            selectedParts: parts,
            customDurationMinutes: customMins,
          ),
        );
      }
    }

    return AlertDialog(
      title: Text(
        l10n.examModeModalTitle,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      content: SizedBox(
        width: 440,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                paper.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: context.textStyles.xSmallMuted,
              ),
              if (draft != null) ...[
                AppGaps.v12,
                FlankiHairlineCard(
                  padding: AppEdgeInsets.all12,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        l10n.examModeResumeTitle,
                        style: context.textStyles.smallSemiBold,
                      ),
                      AppGaps.v4,
                      Text(
                        l10n.examModeResumeDesc(
                          (draft.currentIndex + 1).clamp(
                            1,
                            draftTotal > 0 ? draftTotal : 1,
                          ),
                          draftTotal > 0 ? draftTotal : paper.totalQuestions,
                          draft.isUntimed
                              ? l10n.examModeUntimed
                              : _formatRemaining(draft.remainingSeconds),
                        ),
                        style: context.textStyles.xSmallMuted,
                      ),
                      AppGaps.v10,
                      Row(
                        children: [
                          Expanded(
                            child: PrimaryButton(
                              size: ButtonSize.small,
                              onPressed: () => Navigator.of(context).pop(
                                const ExamLaunchConfig(resumeDraft: true),
                              ),
                              child: Text(l10n.examModeResumeCta),
                            ),
                          ),
                          AppGaps.h8,
                          OutlineButton(
                            size: ButtonSize.small,
                            onPressed: () => Navigator.of(context).pop(
                              const ExamLaunchConfig(),
                            ),
                            child: Text(l10n.examModeRestartCta),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
              AppGaps.v12,
              FlankiSegmentedControl<int>(
                currentValue: modeIndex.value,
                useBrandFillForSelected: false,
                options: [
                  (value: 0, label: l10n.examModeFullTest),
                  (value: 1, label: l10n.examModeByPart),
                ],
                onChanged: (v) => modeIndex.value = v,
              ),
              AppGaps.v12,
              if (modeIndex.value == 0)
                Text(
                  l10n.examModeFullTestDesc,
                  style: context.textStyles.xSmallMuted.copyWith(
                    color: theme.colorScheme.mutedForeground,
                  ),
                )
              else ...[
                Text(
                  l10n.examModeByPartDesc,
                  style: context.textStyles.xSmallMuted,
                ),
                AppGaps.v10,
                Wrap(
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.xs,
                  children: [
                    for (final part in ToeicScoreCalculator.parts)
                      FlankiFilterChip(
                        label: 'Part ${part.number}',
                        count: part.questionCount,
                        isSelected: selectedParts.value.contains(part.number),
                        onTap: () {
                          final next = Set<int>.from(selectedParts.value);
                          if (!next.add(part.number)) {
                            next.remove(part.number);
                          }
                          selectedParts.value = next;
                        },
                      ),
                  ],
                ),
                AppGaps.v12,
                Text(
                  l10n.examModeTimerLabel,
                  style: context.textStyles.xSmallSemiBold,
                ),
                AppGaps.v8,
                Wrap(
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.xs,
                  children: [
                    FlankiFilterChip(
                      label:
                          '${ToeicScoreCalculator.recommendedMinutesForParts(selectedParts.value)}m',
                      isSelected: timerChoice.value == -1,
                      onTap: () => timerChoice.value = -1,
                    ),
                    FlankiFilterChip(
                      label: l10n.examModeUntimed,
                      isSelected: timerChoice.value == 0,
                      onTap: () => timerChoice.value = 0,
                    ),
                    for (final mins in const [15, 30, 60])
                      FlankiFilterChip(
                        label: '${mins}m',
                        isSelected: timerChoice.value == mins,
                        onTap: () => timerChoice.value = mins,
                      ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        OutlineButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.backButton),
        ),
        PrimaryButton(
          onPressed: canStart ? launch : null,
          child: Text(l10n.examModeStartCta),
        ),
      ],
    );
  }
}
