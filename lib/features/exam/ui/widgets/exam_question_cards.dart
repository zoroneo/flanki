import 'package:material_ui/material_ui.dart' as m;
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/flanki_hairline_card.dart';
import '../../../../core/widgets/flanki_status_pill.dart';
import '../../models/exam_models.dart';
import 'exam_media_widgets.dart';

class ExamPassageCard extends HookWidget {
  final String passage;

  const ExamPassageCard({super.key, required this.passage});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.colors;
    final l10n = context.l10n;
    final isCollapsible = passage.length > 260;
    final isExpanded = useState(true);

    return FlankiHairlineCard(
      padding: AppEdgeInsets.zero,
      clipAntiAlias: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            color: colors.surfaceSubtle,
            padding: AppEdgeInsets.h16v12,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  l10n.readingPassage,
                  style: context.textStyles.xSmallSemiBold,
                ),
                if (isCollapsible)
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => isExpanded.value = !isExpanded.value,
                    child: MouseRegion(
                      cursor: SystemMouseCursors.click,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            isExpanded.value
                                ? l10n.examHidePassage
                                : l10n.examShowPassage,
                            style: context.textStyles.xSmallSemiBold.copyWith(
                              color: theme.colorScheme.mutedForeground,
                            ),
                          ),
                          AppGaps.h4,
                          Icon(
                            isExpanded.value
                                ? LucideIcons.chevronUp
                                : LucideIcons.chevronDown,
                            size: AppIconSize.xs,
                            color: theme.colorScheme.mutedForeground,
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Divider(
            height: AppDimensions.hairline,
            thickness: AppDimensions.hairline,
            color: colors.borderHairline,
          ),
          if (isExpanded.value)
            Padding(
              padding: AppEdgeInsets.all16,
              child: ExamRichText(
                content: passage,
                style: context.textStyles.small.copyWith(
                  height: AppTypography.lineHeightBody,
                ),
              ),
            ),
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
    final colors = context.colors;

    return m.Material(
      type: m.MaterialType.transparency,
      child: m.InkWell(
        onTap: onTap,
        borderRadius: AppRadius.borderLg,
        child: Container(
          constraints: const BoxConstraints(minHeight: 52),
          padding: AppEdgeInsets.h16v12,
          decoration: BoxDecoration(
            borderRadius: AppRadius.borderLg,
            border: Border.all(
              color: isSelected
                  ? theme.colorScheme.primary
                  : colors.borderHairline,
              width: isSelected
                  ? AppDimensions.borderSelected
                  : AppDimensions.hairline,
            ),
            color: isSelected ? colors.brandSoft : theme.colorScheme.card,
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
                      : colors.surfaceSubtle,
                ),
                child: Text(
                  opt.id,
                  style: context.textStyles.navBold.copyWith(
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
                  style: context.textStyles.medium.copyWith(
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                    color: theme.colorScheme.foreground,
                  ),
                ),
              ),
              if (isSelected) ...[
                AppGaps.h8,
                Icon(
                  LucideIcons.circleCheck,
                  size: AppIconSize.md,
                  color: theme.colorScheme.primary,
                ),
              ],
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
    final colors = context.colors;
    final l10n = context.l10n;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Expanded(
              child: Row(
                children: [
                  FlankiStatusPill(
                    label: l10n.questionNumberPrefix(question.questionNumber),
                    tone: FlankiPillTone.neutral,
                    padding: AppEdgeInsets.h8v4,
                    fontSize: AppTypography.sub,
                  ),
                  if (question.points > 0) ...[
                    AppGaps.h8,
                    Text(
                      l10n.examScorePoints(question.points),
                      style: context.textStyles.xSmallMuted,
                    ),
                  ],
                ],
              ),
            ),
            AppGaps.h8,
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onToggleBookmark,
              child: MouseRegion(
                cursor: SystemMouseCursors.click,
                child: Container(
                  constraints: const BoxConstraints(
                    minHeight: AppDimensions.touchTargetMin,
                  ),
                  padding: AppEdgeInsets.h12,
                  decoration: BoxDecoration(
                    color: isFlagged
                        ? colors.cramAmberBg
                        : colors.surfaceSubtle,
                    borderRadius: AppRadius.borderMd,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        LucideIcons.bookmark,
                        size: AppIconSize.sm,
                        color: isFlagged
                            ? colors.ratingHardInk
                            : theme.colorScheme.mutedForeground,
                      ),
                      AppGaps.h6,
                      Text(
                        isFlagged
                            ? l10n.bookmarkedQuestion
                            : l10n.bookmarkQuestion,
                        style: context.textStyles.xSmallSemiBold.copyWith(
                          color: isFlagged
                              ? colors.ratingHardInk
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
          AppGaps.v12,
          ExamMediaImage(imageUrl: question.imageUrl!),
        ],
        AppGaps.v12,
        ExamRichText(
          content: question.questionText,
          style: context.textStyles.largeSemiBold.copyWith(
            height: AppTypography.lineHeightNormal,
          ),
        ),
      ],
    );
  }
}
