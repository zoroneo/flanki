import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/flanki_hairline_card.dart';
import '../../../../core/widgets/flanki_status_pill.dart';
import '../../../../router/app_router.dart';
import '../../data/grammar_repository.dart';
import '../../models/grammar_models.dart';
import 'grammar_example_audio_button.dart';

/// Step-by-step beginner micro-lesson cards displayed above full unit theory.
class GrammarMicroLessonList extends ConsumerWidget {
  final GrammarUnit unit;
  final bool isMobile;

  const GrammarMicroLessonList({
    super.key,
    required this.unit,
    this.isMobile = true,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lessons = unit.microLessons;
    if (lessons.isEmpty) return const SizedBox.shrink();

    final repo = ref.watch(grammarRepositoryProvider);
    ref.watch(grammarProgressChangesProvider);
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final hPad = isMobile ? AppEdgeInsets.h16 : AppEdgeInsets.zero;

    final completedFlags = [
      for (final lesson in lessons)
        repo.isMicroLessonCompleted(unit.unitId, lesson),
    ];
    final firstIncompleteIdx = completedFlags.indexWhere((done) => !done);
    final activeIdx = firstIncompleteIdx >= 0 ? firstIncompleteIdx : 0;

    return Padding(
      padding: hPad,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.grammarMicroLessonsTitle,
                  style: TextStyle(
                    fontSize: isMobile ? AppTypography.small : AppTypography.base,
                    fontWeight: FontWeight.w700,
                    color: theme.colorScheme.foreground,
                  ),
                ),
              ),
              Text(
                '${completedFlags.where((d) => d).length}/${lessons.length}',
                style: context.textStyles.xSmallSemiBold.copyWith(
                  color: theme.colorScheme.mutedForeground,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
          AppGaps.v10,
          for (var i = 0; i < lessons.length; i++) ...[
            _MicroLessonStepCard(
              unitId: unit.unitId,
              lesson: lessons[i],
              stepIndex: i,
              totalSteps: lessons.length,
              isCompleted: completedFlags[i],
              initiallyExpanded: i == activeIdx,
              isActive: i == activeIdx && !completedFlags[i],
              isMobile: isMobile,
            ),
            if (i < lessons.length - 1) AppGaps.v10,
          ],
        ],
      ),
    );
  }
}

class _MicroLessonStepCard extends HookWidget {
  final String unitId;
  final GrammarMicroLesson lesson;
  final int stepIndex;
  final int totalSteps;
  final bool isCompleted;
  final bool initiallyExpanded;
  final bool isActive;
  final bool isMobile;

  const _MicroLessonStepCard({
    required this.unitId,
    required this.lesson,
    required this.stepIndex,
    required this.totalSteps,
    required this.isCompleted,
    required this.initiallyExpanded,
    required this.isActive,
    required this.isMobile,
  });

  @override
  Widget build(BuildContext context) {
    final expanded = useState(initiallyExpanded);
    final theme = Theme.of(context);
    final colors = context.colors;
    final l10n = context.l10n;
    final count = lesson.exerciseIds.length;

    void launchQuickCheck() {
      context.push(AppRoutes.grammarPractice(unitId, lessonId: lesson.id));
    }

    return FlankiHairlineCard(
      padding: isMobile ? AppEdgeInsets.all12 : AppEdgeInsets.all16,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => expanded.value = !expanded.value,
            child: Row(
              children: [
                FlankiStatusPill(
                  label: l10n.grammarMicroLessonStepLabel(
                    stepIndex + 1,
                    totalSteps,
                  ),
                  tone: isActive
                      ? FlankiPillTone.brandSoft
                      : FlankiPillTone.neutral,
                  padding: AppEdgeInsets.h8v4,
                  fontSize: AppTypography.sub,
                ),
                if (isCompleted) ...[
                  AppGaps.h6,
                  FlankiStatusPill(
                    label: l10n.grammarMicroLessonDoneBadge,
                    tone: FlankiPillTone.success,
                    icon: LucideIcons.circleCheck,
                    padding: AppEdgeInsets.h8v4,
                    fontSize: AppTypography.sub,
                  ),
                ],
                const Spacer(),
                Icon(
                  expanded.value
                      ? LucideIcons.chevronUp
                      : LucideIcons.chevronDown,
                  size: AppIconSize.sm,
                  color: theme.colorScheme.mutedForeground,
                ),
              ],
            ),
          ),
          AppGaps.v8,
          Text(
            lesson.title,
            style: context.textStyles.smallSemiBold.copyWith(
              color: theme.colorScheme.foreground,
              height: AppTypography.lineHeightTight,
            ),
          ),
          if (expanded.value) ...[
            if (lesson.summary.trim().isNotEmpty) ...[
              AppGaps.v6,
              Text(
                lesson.summary.trim(),
                style: context.textStyles.xSmall.copyWith(
                  color: theme.colorScheme.foreground,
                  height: AppTypography.lineHeightBody,
                ),
              ),
            ],
            if (lesson.example.trim().isNotEmpty) ...[
              AppGaps.v10,
              Container(
                padding: AppEdgeInsets.h12v8,
                decoration: BoxDecoration(
                  color: colors.surfaceSubtle,
                  borderRadius: AppRadius.borderMd,
                  border: Border.all(
                    color: colors.borderHairline,
                    width: AppDimensions.hairline,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            lesson.example.trim(),
                            style: context.textStyles.xSmallSemiBold.copyWith(
                              color: theme.colorScheme.foreground,
                              height: 1.4,
                            ),
                          ),
                        ),
                        if (lesson.exampleAudioUrl != null &&
                            lesson.exampleAudioUrl!.isNotEmpty) ...[
                          AppGaps.h4,
                          GrammarExampleAudioButton(
                            audioUrl: lesson.exampleAudioUrl!,
                          ),
                        ],
                      ],
                    ),
                    if (lesson.exampleBreakdown.trim().isNotEmpty) ...[
                      AppGaps.v4,
                      Text(
                        '${l10n.grammarMicroLessonBreakdownLabel}: ${lesson.exampleBreakdown.trim()}',
                        style: context.textStyles.xSmallMuted.copyWith(
                          height: 1.4,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
            if (lesson.tip.trim().isNotEmpty) ...[
              AppGaps.v8,
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    LucideIcons.lightbulb,
                    size: AppIconSize.xs,
                    color: colors.ratingEasyInk,
                  ),
                  AppGaps.h6,
                  Expanded(
                    child: Text(
                      '${l10n.grammarMicroLessonTipLabel}: ${lesson.tip.trim()}',
                      style: context.textStyles.xSmallMuted.copyWith(
                        height: 1.35,
                      ),
                    ),
                  ),
                ],
              ),
            ],
            AppGaps.v12,
            if (isActive)
              SizedBox(
                height: AppDimensions.buttonHeightStandard,
                child: PrimaryButton(
                  size: ButtonSize.small,
                  alignment: Alignment.center,
                  onPressed: count > 0 ? launchQuickCheck : null,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(l10n.grammarMicroLessonQuickCheckCta(count)),
                      AppGaps.h6,
                      const Icon(LucideIcons.arrowRight, size: AppIconSize.sm),
                    ],
                  ),
                ),
              )
            else
              SizedBox(
                height: AppDimensions.buttonHeightStandard,
                child: OutlineButton(
                  size: ButtonSize.small,
                  alignment: Alignment.center,
                  onPressed: count > 0 ? launchQuickCheck : null,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(l10n.grammarMicroLessonQuickCheckCta(count)),
                      AppGaps.h6,
                      const Icon(LucideIcons.arrowRight, size: AppIconSize.sm),
                    ],
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }
}
