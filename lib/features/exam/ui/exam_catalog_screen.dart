import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart';

import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/flanki_filter_chip.dart';
import '../../../core/widgets/flanki_hairline_card.dart';
import '../../../core/widgets/flanki_status_pill.dart';
import '../../../router/app_router.dart';
import '../models/exam_models.dart';
import '../providers/exam_catalog_notifier.dart';
import 'widgets/exam_paper_card.dart';

/// Displays the Exam Hub with Wrong Notebook entry strip, search, category
/// chips, and adaptive-height exam cards.
class ExamCatalogScreen extends HookConsumerWidget {
  const ExamCatalogScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colors = context.colors;
    final l10n = context.l10n;
    final catalogState = ref.watch(examCatalogProvider);
    final notifier = ref.read(examCatalogProvider.notifier);

    final searchQuery = useState<String>('');

    final filteredPapers = catalogState.papers.where((p) {
      if (searchQuery.value.trim().isEmpty) return true;
      final q = searchQuery.value.toLowerCase();
      return p.title.toLowerCase().contains(q) ||
          p.description.toLowerCase().contains(q) ||
          p.level.toLowerCase().contains(q);
    }).toList();

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final isMobile = width < 600;
        final isDesktop = width >= 950;
        final hPadding = isMobile
            ? AppSpacing.pageMobile
            : (isDesktop ? AppSpacing.pageDesktop : AppSpacing.pageTablet);

        return Scaffold(
          headers: [
            Container(
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(
                    color: colors.borderHairline,
                    width: AppDimensions.hairline,
                  ),
                ),
              ),
              child: AppBar(
                title: Row(
                  children: [
                    Flexible(
                      child: Text(
                        l10n.examBank,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style:
                            (isMobile
                                    ? context.textStyles.largeBold
                                    : context.textStyles.h4)
                                .copyWith(fontWeight: FontWeight.w700),
                      ),
                    ),
                    AppGaps.h8,
                    FlankiStatusPill(
                      label: l10n.examCountPill(catalogState.papers.length),
                      tone: FlankiPillTone.neutral,
                      padding: AppEdgeInsets.h8v4,
                      fontSize: AppTypography.sub,
                    ),
                  ],
                ),
                trailing: [
                  Tooltip(
                    tooltip: (context) =>
                        TooltipContainer(child: Text(l10n.refreshTooltip)),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        minWidth: AppDimensions.touchTargetMin,
                        minHeight: AppDimensions.touchTargetMin,
                      ),
                      child: IconButton.ghost(
                        icon: const Icon(
                          LucideIcons.rotateCw,
                          size: AppIconSize.md,
                        ),
                        onPressed: () => notifier.refreshFromCloud(),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
              hPadding,
              AppSpacing.md,
              hPadding,
              AppDimensions.bottomNavClearance,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: isDesktop
                      ? AppDimensions.wideContentMaxWidth
                      : AppDimensions.deckGridMaxWidth,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _WrongNotebookStrip(
                      unresolvedCount: catalogState.unresolvedWrongCount,
                      onTap: () => context.push(AppRoutes.wrongNotebook),
                    ),
                    AppGaps.v16,
                    TextField(
                      features: const [
                        InputFeature.leading(
                          Icon(LucideIcons.search, size: AppIconSize.sm),
                        ),
                      ],
                      placeholder: Text(l10n.searchExamsPlaceholder),
                      onChanged: (val) => searchQuery.value = val,
                    ),
                    AppGaps.v12,
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          FlankiFilterChip(
                            label: l10n.wrongAllFilterLabel,
                            count: catalogState.papers.length,
                            isSelected: catalogState.selectedCategory == null,
                            onTap: () => notifier.filterCategory(null),
                          ),
                          AppGaps.h8,
                          for (final cat in ExamCategory.values) ...[
                            FlankiFilterChip(
                              label: cat.code,
                              isSelected: catalogState.selectedCategory == cat,
                              onTap: () => notifier.filterCategory(cat),
                            ),
                            if (cat != ExamCategory.values.last) AppGaps.h8,
                          ],
                        ],
                      ),
                    ),
                    AppGaps.v16,
                    if (catalogState.isLoading && catalogState.papers.isEmpty)
                      const Center(
                        child: Padding(
                          padding: AppEdgeInsets.all32,
                          child: CircularProgressIndicator(),
                        ),
                      )
                    else if (filteredPapers.isEmpty)
                      _buildEmptyState(theme, context)
                    else if (isMobile)
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (int i = 0; i < filteredPapers.length; i++) ...[
                            ExamPaperCard(
                              paper: filteredPapers[i],
                              notifier: notifier,
                              isFeatured:
                                  i == 0 && filteredPapers[i].isDownloaded,
                              latestScore:
                                  catalogState.latestScores[filteredPapers[i]
                                      .id],
                            ),
                            if (i < filteredPapers.length - 1) AppGaps.v12,
                          ],
                        ],
                      )
                    else
                      LayoutBuilder(
                        builder: (context, gridConstraints) {
                          final cols = gridConstraints.maxWidth >= 1060 ? 3 : 2;
                          final cardWidth =
                              (gridConstraints.maxWidth -
                                  AppSpacing.md * (cols - 1)) /
                              cols;
                          return Wrap(
                            spacing: AppSpacing.md,
                            runSpacing: AppSpacing.md,
                            children: [
                              for (
                                int i = 0;
                                i < filteredPapers.length;
                                i++
                              )
                                SizedBox(
                                  width: cardWidth,
                                  child: ExamPaperCard(
                                    paper: filteredPapers[i],
                                    notifier: notifier,
                                    isFeatured:
                                        i == 0 &&
                                        filteredPapers[i].isDownloaded,
                                    latestScore:
                                        catalogState
                                            .latestScores[filteredPapers[i].id],
                                  ),
                                ),
                            ],
                          );
                        },
                      ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildEmptyState(ThemeData theme, BuildContext context) {
    final l10n = context.l10n;
    return FlankiHairlineCard(
      padding: AppEdgeInsets.all32,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            LucideIcons.fileText,
            size: AppIconSize.xl,
            color: theme.colorScheme.mutedForeground,
          ),
          AppGaps.v12,
          Text(
            l10n.noExamsFoundTitle,
            textAlign: TextAlign.center,
            style: context.textStyles.bodySemiBold,
          ),
          AppGaps.v4,
          Text(
            l10n.noExamsFoundDesc,
            textAlign: TextAlign.center,
            style: context.textStyles.smallMuted,
          ),
        ],
      ),
    );
  }
}

class _WrongNotebookStrip extends StatelessWidget {
  final int unresolvedCount;
  final VoidCallback onTap;

  const _WrongNotebookStrip({
    required this.unresolvedCount,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;

    return Semantics(
      button: true,
      label: l10n.wrongNotebook,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          child: Container(
            padding: AppEdgeInsets.all16,
            decoration: BoxDecoration(
              color: colors.surfaceSubtle,
              borderRadius: AppRadius.borderLg,
            ),
            child: Row(
              children: [
                Container(
                  width: AppDimensions.iconBadgeSize,
                  height: AppDimensions.iconBadgeSize,
                  decoration: BoxDecoration(
                    color: colors.ratingAgainSoft,
                    borderRadius: AppRadius.borderMd,
                  ),
                  child: Icon(
                    LucideIcons.filePenLine,
                    size: AppIconSize.md,
                    color: colors.ratingAgainInk,
                  ),
                ),
                AppGaps.h12,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        l10n.wrongNotebook,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.textStyles.smallSemiBold,
                      ),
                      AppGaps.v2,
                      Text(
                        l10n.examWrongStripDesc(unresolvedCount),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.textStyles.xSmallMuted.copyWith(
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                ),
                AppGaps.h8,
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      l10n.examReviewAction,
                      style: context.textStyles.nav.copyWith(
                        color: colors.ratingAgainInk,
                      ),
                    ),
                    AppGaps.h2,
                    Icon(
                      LucideIcons.chevronRight,
                      size: AppIconSize.sm,
                      color: colors.ratingAgainInk,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
