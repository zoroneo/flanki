import 'package:material_ui/material_ui.dart' as m;
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/flanki_hairline_card.dart';
import '../../providers/exam_session_notifier.dart';

/// Scrollable, section-grouped question palette for jumping across up to 200+
/// exam questions on both mobile modals and desktop sidebars.
class ExamQuestionPalette extends StatefulWidget {
  final ExamSessionState state;
  final ValueChanged<int> onSelectQuestion;
  final bool compact;

  const ExamQuestionPalette({
    super.key,
    required this.state,
    required this.onSelectQuestion,
    this.compact = false,
  });

  @override
  State<ExamQuestionPalette> createState() => _ExamQuestionPaletteState();
}

class _ExamQuestionPaletteState extends State<ExamQuestionPalette> {
  final GlobalKey _currentCellKey = GlobalKey();

  @override
  void didUpdateWidget(covariant ExamQuestionPalette oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.state.currentIndex != widget.state.currentIndex) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final ctx = _currentCellKey.currentContext;
        if (ctx != null && mounted) {
          Scrollable.ensureVisible(
            ctx,
            alignment: 0.5,
            duration: AppDurations.short,
            curve: Curves.easeInOut,
          );
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.colors;
    final l10n = context.l10n;
    final state = widget.state;
    final groups = _buildSectionGroups(state);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.xs,
          children: [
            _LegendDot(
              color: theme.colorScheme.primary,
              label: l10n.examPaletteLegendCurrent,
              theme: theme,
            ),
            _LegendDot(
              color: colors.brandSoft,
              label: l10n.examPaletteLegendAnswered,
              theme: theme,
            ),
            _LegendDot(
              color: colors.ratingHardSoft,
              label: l10n.examPaletteLegendFlagged,
              theme: theme,
            ),
          ],
        ),
        AppGaps.v12,
        Flexible(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final group in groups) ...[
                  _buildGroupHeader(theme, state, group),
                  AppGaps.v8,
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.sm,
                    children: [
                      for (final idx in group.indices)
                        _PaletteCell(
                          key: state.currentIndex == idx
                              ? _currentCellKey
                              : null,
                          index: idx,
                          isCurrent: state.currentIndex == idx,
                          isAnswered: state.selectedAnswers.containsKey(
                            state.questions[idx].id,
                          ),
                          isFlagged: state.flaggedQuestionIds.contains(
                            state.questions[idx].id,
                          ),
                          size: widget.compact
                              ? AppDimensions.iconBadgeSize
                              : AppDimensions.touchTargetMin,
                          theme: theme,
                          onTap: () => widget.onSelectQuestion(idx),
                        ),
                    ],
                  ),
                  AppGaps.v16,
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildGroupHeader(
    ThemeData theme,
    ExamSessionState state,
    _SectionGroup group,
  ) {
    final answered = group.indices
        .where((i) => state.selectedAnswers.containsKey(state.questions[i].id))
        .length;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            group.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.typography.xSmall.copyWith(
              fontWeight: FontWeight.w700,
              color: theme.colorScheme.mutedForeground,
            ),
          ),
        ),
        AppGaps.h8,
        Text(
          '$answered/${group.indices.length}',
          style: theme.typography.xSmall.copyWith(
            fontFamily: 'JetBrainsMono',
            fontWeight: FontWeight.w600,
            color: theme.colorScheme.mutedForeground,
          ),
        ),
      ],
    );
  }

  List<_SectionGroup> _buildSectionGroups(ExamSessionState state) {
    if (state.sections.isEmpty) {
      return [
        _SectionGroup(
          title: '',
          indices: List.generate(state.questions.length, (i) => i),
        ),
      ];
    }

    final indexBySection = <String, List<int>>{};
    for (var i = 0; i < state.questions.length; i++) {
      indexBySection.putIfAbsent(state.questions[i].sectionId, () => []).add(i);
    }

    final groups = <_SectionGroup>[];
    final seenIds = <String>{};
    for (final sec in state.sections) {
      final list = indexBySection[sec.id];
      if (list != null && list.isNotEmpty) {
        groups.add(_SectionGroup(title: sec.title, indices: list));
        seenIds.add(sec.id);
      }
    }

    final orphan = <int>[];
    for (final entry in indexBySection.entries) {
      if (!seenIds.contains(entry.key)) {
        orphan.addAll(entry.value);
      }
    }
    if (orphan.isNotEmpty) {
      groups.add(_SectionGroup(title: 'Other', indices: orphan));
    }
    return groups;
  }
}

/// Persistent right-hand question palette card for wide desktop viewports.
class ExamDesktopPaletteSidebar extends ConsumerWidget {
  final ExamSessionNotifier notifier;

  const ExamDesktopPaletteSidebar({super.key, required this.notifier});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final state = ref.watch(examSessionProvider);

    return FlankiHairlineCard(
      padding: AppEdgeInsets.all20,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                l10n.questionListTitle,
                style: theme.typography.small.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                l10n.examAnsweredProgress(
                  state.answeredCount,
                  state.questions.length,
                ),
                style: theme.typography.xSmall.copyWith(
                  fontFamily: 'JetBrainsMono',
                  color: theme.colorScheme.mutedForeground,
                ),
              ),
            ],
          ),
          AppGaps.v12,
          Expanded(
            child: ExamQuestionPalette(
              state: state,
              compact: true,
              onSelectQuestion: notifier.jumpTo,
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionGroup {
  final String title;
  final List<int> indices;

  const _SectionGroup({required this.title, required this.indices});
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;
  final ThemeData theme;

  const _LegendDot({
    required this.color,
    required this.label,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: AppDimensions.legendColorDotSize,
          height: AppDimensions.legendColorDotSize,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        AppGaps.h4,
        Text(
          label,
          style: theme.typography.xSmall.copyWith(
            color: theme.colorScheme.mutedForeground,
          ),
        ),
      ],
    );
  }
}

class _PaletteCell extends StatelessWidget {
  final int index;
  final bool isCurrent;
  final bool isAnswered;
  final bool isFlagged;
  final double size;
  final ThemeData theme;
  final VoidCallback onTap;

  const _PaletteCell({
    super.key,
    required this.index,
    required this.isCurrent,
    required this.isAnswered,
    required this.isFlagged,
    required this.size,
    required this.theme,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    Color bg = colors.surfaceSubtle;
    Color fg = theme.colorScheme.mutedForeground;
    if (isCurrent) {
      bg = theme.colorScheme.primary;
      fg = theme.colorScheme.primaryForeground;
    } else if (isFlagged) {
      bg = colors.ratingHardSoft;
      fg = colors.ratingHardInk;
    } else if (isAnswered) {
      bg = colors.brandSoft;
      fg = theme.colorScheme.foreground;
    }

    return m.Material(
      type: m.MaterialType.transparency,
      child: m.InkWell(
        onTap: onTap,
        borderRadius: AppRadius.borderMd,
        child: Container(
          width: size,
          height: size,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: bg,
            borderRadius: AppRadius.borderMd,
            border: isCurrent
                ? Border.all(
                    color: theme.colorScheme.primary,
                    width: AppDimensions.borderSelected,
                  )
                : null,
          ),
          child: Text(
            '${index + 1}',
            style: theme.typography.xSmall.copyWith(
              fontFamily: 'JetBrainsMono',
              color: fg,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }
}
