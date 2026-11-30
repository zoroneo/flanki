import 'package:shadcn_flutter/shadcn_flutter.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/flanki_hairline_card.dart';
import '../../models/exam_models.dart';
import '../../models/wrong_notebook_state.dart';

/// Desktop 4-column sidebar for filtering Wrong Notebook entries and viewing
/// mistake distribution summary derived from live notebook items.
class WrongNotebookSidebar extends StatelessWidget {
  final WrongNotebookState state;
  final ValueChanged<WrongQuestionStatus?> onSelectFilter;

  const WrongNotebookSidebar({
    super.key,
    required this.state,
    required this.onSelectFilter,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.colors;
    final l10n = context.l10n;

    final topExam = _resolveTopMistakeExam(state.allItems);
    final lastReviewed = _resolveLastReviewedLabel(state.allItems);

    return FlankiHairlineCard(
      padding: AppEdgeInsets.all20,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.wrongSidebarCategoryTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.textStyles.smallSemiBold,
                ),
              ),
              AppGaps.h8,
              Text(
                l10n.wrongSidebarPendingCount(
                  state.unmasteredCount,
                  state.totalCount,
                ),
                style: context.textStyles.monoMetric.copyWith(
                  color: theme.colorScheme.mutedForeground,
                ),
              ),
            ],
          ),
          AppGaps.v12,
          _SidebarFilterRow(
            label: l10n.wrongSidebarAllQuestionsLabel,
            count: state.totalCount,
            isSelected: state.filterStatus == null,
            onTap: () => onSelectFilter(null),
          ),
          AppGaps.v4,
          _SidebarFilterRow(
            label: l10n.wrongStatusNew,
            count: state.newCount,
            isSelected: state.filterStatus == WrongQuestionStatus.newQuestion,
            onTap: () => onSelectFilter(WrongQuestionStatus.newQuestion),
          ),
          AppGaps.v4,
          _SidebarFilterRow(
            label: l10n.wrongStatusReviewing,
            count: state.reviewingCount,
            isSelected: state.filterStatus == WrongQuestionStatus.reviewing,
            onTap: () => onSelectFilter(WrongQuestionStatus.reviewing),
          ),
          AppGaps.v4,
          _SidebarFilterRow(
            label: l10n.wrongStatusMastered,
            count: state.masteredCount,
            isSelected: state.filterStatus == WrongQuestionStatus.mastered,
            onTap: () => onSelectFilter(WrongQuestionStatus.mastered),
          ),
          AppGaps.v16,
          Divider(
            height: AppDimensions.hairline,
            thickness: AppDimensions.hairline,
            color: colors.borderHairline,
          ),
          AppGaps.v12,
          _SummaryRow(
            label: l10n.wrongSidebarTopExamLabel,
            value: topExam ?? '—',
          ),
          AppGaps.v6,
          _SummaryRow(
            label: l10n.wrongSidebarLastReviewLabel,
            value: lastReviewed ?? '—',
          ),
        ],
      ),
    );
  }

  String? _resolveTopMistakeExam(List<WrongNotebookItem> items) {
    if (items.isEmpty) return null;
    final counts = <String, int>{};
    for (final item in items) {
      final label = (item.examTitle != null && item.examTitle!.isNotEmpty)
          ? item.examTitle!
          : item.wrong.examId;
      counts[label] = (counts[label] ?? 0) + 1;
    }
    String? best;
    var bestCount = 0;
    for (final entry in counts.entries) {
      if (entry.value > bestCount) {
        best = entry.key;
        bestCount = entry.value;
      }
    }
    return best;
  }

  String? _resolveLastReviewedLabel(List<WrongNotebookItem> items) {
    DateTime? latest;
    for (final item in items) {
      if (item.wrong.status == WrongQuestionStatus.newQuestion) continue;
      if (latest == null || item.wrong.updatedAt.isAfter(latest)) {
        latest = item.wrong.updatedAt;
      }
    }
    if (latest == null) return null;
    final local = latest.toLocal();
    final dd = local.day.toString().padLeft(2, '0');
    final mm = local.month.toString().padLeft(2, '0');
    return '$dd/$mm/${local.year}';
  }
}

class _SidebarFilterRow extends StatelessWidget {
  final String label;
  final int count;
  final bool isSelected;
  final VoidCallback onTap;

  const _SidebarFilterRow({
    required this.label,
    required this.count,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.colors;

    return Semantics(
      button: true,
      selected: isSelected,
      label: '$label $count',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          child: Container(
            constraints: const BoxConstraints(
              minHeight: AppDimensions.buttonHeightStandard,
            ),
            padding: AppEdgeInsets.h12,
            decoration: BoxDecoration(
              color: isSelected ? colors.brandSoft : AppColors.transparent,
              borderRadius: AppRadius.borderMd,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.textStyles.nav.copyWith(
                      fontWeight: isSelected
                          ? FontWeight.w600
                          : FontWeight.w500,
                      color: isSelected
                          ? theme.colorScheme.foreground
                          : theme.colorScheme.mutedForeground,
                    ),
                  ),
                ),
                AppGaps.h8,
                Text(
                  '$count',
                  style: context.textStyles.monoMetric.copyWith(
                    color: isSelected
                        ? theme.colorScheme.foreground
                        : theme.colorScheme.mutedForeground,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;

  const _SummaryRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Text(label, style: context.textStyles.xSmallMuted),
        AppGaps.h12,
        Expanded(
          child: Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.end,
            style: context.textStyles.xSmallSemiBold.copyWith(
              color: theme.colorScheme.foreground,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
      ],
    );
  }
}
