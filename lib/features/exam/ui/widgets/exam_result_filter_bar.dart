import 'package:shadcn_flutter/shadcn_flutter.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../models/exam_models.dart';

enum ExamResultStatusFilter { all, wrong, correct, unanswered }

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
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              l10n.questionDetails,
              style: theme.typography.base.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              '$filteredCount / $totalCount',
              style: theme.typography.xSmall.copyWith(
                fontFamily: 'JetBrainsMono',
                color: theme.colorScheme.mutedForeground,
              ),
            ),
          ],
        ),
        AppGaps.v10,
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _FilterChipButton(
                label: '${l10n.examFilterAll} $totalCount',
                isActive: selectedStatus == ExamResultStatusFilter.all,
                onTap: () => onStatusChanged(ExamResultStatusFilter.all),
                theme: theme,
              ),
              AppGaps.h8,
              _FilterChipButton(
                label: '${l10n.examFilterWrong} $wrongCount',
                isActive: selectedStatus == ExamResultStatusFilter.wrong,
                onTap: () => onStatusChanged(ExamResultStatusFilter.wrong),
                theme: theme,
              ),
              AppGaps.h8,
              _FilterChipButton(
                label: '${l10n.examFilterCorrect} $correctCount',
                isActive: selectedStatus == ExamResultStatusFilter.correct,
                onTap: () => onStatusChanged(ExamResultStatusFilter.correct),
                theme: theme,
              ),
              AppGaps.h8,
              _FilterChipButton(
                label: '${l10n.examFilterUnanswered} $unansweredCount',
                isActive: selectedStatus == ExamResultStatusFilter.unanswered,
                onTap: () => onStatusChanged(ExamResultStatusFilter.unanswered),
                theme: theme,
              ),
            ],
          ),
        ),
        if (sections.length > 1) ...[
          AppGaps.v8,
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _FilterChipButton(
                  label: l10n.examAllSections,
                  isActive: selectedSectionId == null,
                  onTap: () => onSectionChanged(null),
                  theme: theme,
                ),
                for (final sec in sections) ...[
                  AppGaps.h8,
                  _FilterChipButton(
                    label: sec.title,
                    isActive: selectedSectionId == sec.id,
                    onTap: () => onSectionChanged(sec.id),
                    theme: theme,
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

class _FilterChipButton extends StatelessWidget {
  final String label;
  final bool isActive;
  final VoidCallback onTap;
  final ThemeData theme;

  const _FilterChipButton({
    required this.label,
    required this.isActive,
    required this.onTap,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: AnimatedContainer(
        duration: AppDurations.short,
        height: AppDimensions.filterChipHeight,
        alignment: Alignment.center,
        padding: AppEdgeInsets.h12,
        decoration: BoxDecoration(
          color: isActive ? theme.colorScheme.primary : theme.colorScheme.card,
          borderRadius: AppRadius.borderFull,
          border: Border.all(
            color: isActive
                ? theme.colorScheme.primary
                : theme.colorScheme.border,
          ),
        ),
        child: Text(
          label,
          style: theme.typography.xSmall.copyWith(
            fontWeight: FontWeight.w600,
            color: isActive
                ? theme.colorScheme.primaryForeground
                : theme.colorScheme.mutedForeground,
          ),
        ),
      ),
    );
  }
}
