import 'package:material_ui/material_ui.dart' as m;
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../models/exam_models.dart';
import 'exam_media_widgets.dart';

class ExamPassageCard extends HookWidget {
  final String passage;

  const ExamPassageCard({super.key, required this.passage});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final isCollapsible = passage.length > 260;
    final isExpanded = useState(true);

    return Card(
      padding: const EdgeInsets.all(AppSpacing.smPlus),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                l10n.readingPassage,
                style: theme.typography.xSmall.copyWith(
                  color: theme.colorScheme.mutedForeground,
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (isCollapsible)
                GhostButton(
                  size: ButtonSize.xSmall,
                  density: ButtonDensity.compact,
                  onPressed: () => isExpanded.value = !isExpanded.value,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        isExpanded.value
                            ? l10n.examHidePassage
                            : l10n.examShowPassage,
                        style: theme.typography.xSmall.copyWith(
                          color: theme.colorScheme.mutedForeground,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      AppGaps.h4,
                      Icon(
                        isExpanded.value
                            ? RadixIcons.chevronUp
                            : RadixIcons.chevronDown,
                        size: AppIconSize.xs,
                        color: theme.colorScheme.mutedForeground,
                      ),
                    ],
                  ),
                ),
            ],
          ),
          if (isExpanded.value) ...[
            AppGaps.v6,
            ExamRichText(content: passage, style: theme.typography.small),
          ],
        ],
      ),
    );
  }
}

class ExamOptionCard extends StatelessWidget {
  final ExamQuestionOption opt;
  final bool isSelected;
  final VoidCallback onTap;

  const ExamOptionCard({
    super.key,
    required this.opt,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return m.Material(
      type: m.MaterialType.transparency,
      child: m.InkWell(
        onTap: onTap,
        borderRadius: AppRadius.borderMd,
        child: Container(
          padding: AppEdgeInsets.h16v12,
          decoration: BoxDecoration(
            borderRadius: AppRadius.borderMd,
            border: Border.all(
              color: isSelected
                  ? theme.colorScheme.primary
                  : theme.colorScheme.border,
              width: isSelected ? 2 : 1,
            ),
            color: isSelected
                ? theme.colorScheme.primary.withValues(alpha: 0.08)
                : theme.colorScheme.card,
          ),
          child: Row(
            children: [
              Container(
                width: AppDimensions.optionCircleSize,
                height: AppDimensions.optionCircleSize,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isSelected
                      ? theme.colorScheme.primary
                      : theme.colorScheme.muted,
                ),
                child: Text(
                  opt.id,
                  style: theme.typography.small.copyWith(
                    fontWeight: FontWeight.bold,
                    color: isSelected
                        ? theme.colorScheme.primaryForeground
                        : theme.colorScheme.foreground,
                  ),
                ),
              ),
              AppGaps.h12,
              Expanded(
                child: Text(
                  opt.text,
                  style: theme.typography.base.copyWith(
                    color: theme.colorScheme.foreground,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ExamQuestionPromptCard extends StatelessWidget {
  final ExamQuestionModel question;
  final bool isFlagged;
  final VoidCallback onToggleBookmark;

  const ExamQuestionPromptCard({
    super.key,
    required this.question,
    required this.isFlagged,
    required this.onToggleBookmark,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;

    return Card(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm,
                      vertical: AppSpacing.xxs,
                    ),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primary.withValues(alpha: 0.1),
                      borderRadius: AppRadius.borderSm,
                    ),
                    child: Text(
                      l10n.questionNumberPrefix(question.questionNumber),
                      style: theme.typography.xSmall.copyWith(
                        fontWeight: FontWeight.bold,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ),
                  if (question.points > 0) ...[
                    AppGaps.h8,
                    Text(
                      l10n.examScorePoints(question.points),
                      style: theme.typography.xSmall.copyWith(
                        color: theme.colorScheme.mutedForeground,
                      ),
                    ),
                  ],
                ],
              ),
              m.Material(
                type: m.MaterialType.transparency,
                child: m.InkWell(
                  onTap: onToggleBookmark,
                  borderRadius: AppRadius.borderFull,
                  child: AnimatedContainer(
                    duration: AppDurations.short,
                    height: AppDimensions.filterChipHeight,
                    alignment: Alignment.center,
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.smPlus,
                    ),
                    decoration: BoxDecoration(
                      color: isFlagged
                          ? AppColors.warning.withValues(alpha: 0.15)
                          : theme.colorScheme.muted.withValues(alpha: 0.35),
                      borderRadius: AppRadius.borderFull,
                      border: Border.all(
                        color: isFlagged
                            ? AppColors.warning.withValues(alpha: 0.6)
                            : theme.colorScheme.border.withValues(alpha: 0.5),
                        width: 1,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          isFlagged
                              ? RadixIcons.bookmarkFilled
                              : RadixIcons.bookmark,
                          size: AppIconSize.xs,
                          color: isFlagged
                              ? AppColors.warning
                              : theme.colorScheme.mutedForeground,
                        ),
                        AppGaps.h4,
                        Text(
                          isFlagged
                              ? l10n.bookmarkedQuestion
                              : l10n.bookmarkQuestion,
                          style: theme.typography.xSmall.copyWith(
                            fontWeight: isFlagged
                                ? FontWeight.w700
                                : FontWeight.w600,
                            color: isFlagged
                                ? AppColors.warning
                                : theme.colorScheme.foreground,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          if (question.imageUrl != null && question.imageUrl!.isNotEmpty) ...[
            AppGaps.v8,
            ExamMediaImage(imageUrl: question.imageUrl!),
          ],
          AppGaps.v8,
          ExamRichText(
            content: question.questionText,
            style: theme.typography.base.copyWith(
              fontWeight: FontWeight.w600,
              height: AppTypography.lineHeightNormal,
            ),
          ),
        ],
      ),
    );
  }
}
