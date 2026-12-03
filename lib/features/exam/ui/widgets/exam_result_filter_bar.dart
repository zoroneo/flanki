import 'package:shadcn_flutter/shadcn_flutter.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/flanki_filter_chip.dart';
import '../../models/exam_models.dart';

enum ExamResultStatusFilter { all, wrong, correct, unanswered }

/// Stitch filter bar using reusable [FlankiFilterChip] controls for status
/// and exam section breakdown.
class ExamResultFilterBar extends StatelessWidget {
  final int totalCount;
  final int wrongCount;
  final int correctCount;
  final int unansweredCount;
  final int filteredCount;
  final ExamResultStatusFilter selectedStatus;
  final ValueChanged<ExamResultStatusFilter> onStatusChanged;
  final List<ExamSectionModel> sections;
  final String? selectedSectionId;
  final ValueChanged<String?> onSectionChanged;
  final double horizontalPadding;

  const ExamResultFilterBar({
    super.key,
    required this.totalCount,
    required this.wrongCount,
    required this.correctCount,
    required this.unansweredCount,
    required this.filteredCount,
    required this.selectedStatus,
    required this.onStatusChanged,
    required this.sections,
    required this.selectedSectionId,
    required this.onSectionChanged,
    this.horizontalPadding = 0.0,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final horizontalInsets = EdgeInsets.symmetric(horizontal: horizontalPadding);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: horizontalInsets,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  l10n.questionDetails,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.textStyles.mediumBold,
                ),
              ),
              AppGaps.h8,
              Text(
                '$filteredCount / $totalCount',
                style: context.textStyles.monoMetric.copyWith(
                  color: theme.colorScheme.mutedForeground,
                ),
              ),
            ],
          ),
        ),
        AppGaps.v10,
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: horizontalInsets,
          child: Row(
            children: [
              FlankiFilterChip(
                label: l10n.examFilterAll,
                count: totalCount,
                isSelected: selectedStatus == ExamResultStatusFilter.all,
                onTap: () => onStatusChanged(ExamResultStatusFilter.all),
              ),
              AppGaps.h8,
              FlankiFilterChip(
                label: l10n.examFilterWrong,
                count: wrongCount,
                isSelected: selectedStatus == ExamResultStatusFilter.wrong,
                onTap: () => onStatusChanged(ExamResultStatusFilter.wrong),
              ),
              AppGaps.h8,
              FlankiFilterChip(
                label: l10n.examFilterCorrect,
                count: correctCount,
                isSelected: selectedStatus == ExamResultStatusFilter.correct,
                onTap: () => onStatusChanged(ExamResultStatusFilter.correct),
              ),
              AppGaps.h8,
              FlankiFilterChip(
                label: l10n.examFilterUnanswered,
                count: unansweredCount,
                isSelected:
                    selectedStatus == ExamResultStatusFilter.unanswered,
                onTap: () => onStatusChanged(ExamResultStatusFilter.unanswered),
              ),
            ],
          ),
        ),
        if (sections.length > 1) ...[
          AppGaps.v8,
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: horizontalInsets,
            child: Row(
              children: [
                FlankiFilterChip(
                  label: l10n.examAllSections,
                  isSelected: selectedSectionId == null,
                  onTap: () => onSectionChanged(null),
                ),
                for (final sec in sections) ...[
                  AppGaps.h8,
                  FlankiFilterChip(
                    label: sec.title,
                    isSelected: selectedSectionId == sec.id,
                    onTap: () => onSectionChanged(sec.id),
                  ),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }
}
