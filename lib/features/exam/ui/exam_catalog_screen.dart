import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart';

import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/flanki_filter_chip.dart';
import '../../../core/widgets/flanki_hairline_card.dart';
import '../../../core/widgets/flanki_status_pill.dart';
import '../../../router/app_router.dart';
import '../../decks/ui/widgets/vocab_library_modal.dart';
import '../models/exam_models.dart';
import '../providers/exam_catalog_notifier.dart';
import 'widgets/exam_catalog_header.dart';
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
            if (!isMobile)
              ExamCatalogDesktopHeader(
                paperCount: catalogState.papers.length,
                searchQuery: searchQuery,
                onRefresh: () => notifier.refreshFromCloud(),
                onOpenAnalytics: () => context.go(AppRoutes.stats),
                onOpenDictation: () =>
                    VocabLibraryModal.show(context, initialBand: 'Dictation'),
              )
            else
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
                          style: context.textStyles.largeBold.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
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
                      tooltip: (context) => TooltipContainer(
                        child: Text(l10n.examDictationShortcutTooltip),
                      ),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          minWidth: AppDimensions.touchTargetMin,
                          minHeight: AppDimensions.touchTargetMin,
                        ),
                        child: IconButton.ghost(
                          icon: const Icon(
                            LucideIcons.headphones,
                            size: AppIconSize.md,
                          ),
                          onPressed: () => VocabLibraryModal.show(
                            context,
                            initialBand: 'Dictation',
                          ),
                        ),
                      ),
                    ),
                    Tooltip(
                      tooltip: (context) => TooltipContainer(
                        child: Text(l10n.examAnalyticsTooltip),
                      ),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          minWidth: AppDimensions.touchTargetMin,
                          minHeight: AppDimensions.touchTargetMin,
                        ),
                        child: IconButton.ghost(
                          icon: const Icon(
                            LucideIcons.trendingUp,
                            size: AppIconSize.md,
                          ),
                          onPressed: () => context.go(AppRoutes.stats),
                        ),
                      ),
                    ),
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
            padding: EdgeInsets.only(
              top: isMobile ? AppSpacing.md : AppSpacing.xl,
              bottom: isMobile ? AppDimensions.bottomNavClearance : AppSpacing.xxl,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: !isMobile
                      ? AppDimensions.wideCatalogMaxWidth
                      : AppDimensions.deckGridMaxWidth,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: hPadding),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (!isMobile)
                            ExamCatalogDesktopStatsStrip(
                              completedCount: catalogState.latestScores.length,
                              totalPapers: catalogState.papers.length,
                              unresolvedCount:
                                  catalogState.unresolvedWrongCount,
                              onOpenWrongNotebook: () =>
                                  context.push(AppRoutes.wrongNotebook),
                            )
                          else
                            ExamWrongNotebookStrip(
                              unresolvedCount:
                                  catalogState.unresolvedWrongCount,
                              onTap: () =>
                                  context.push(AppRoutes.wrongNotebook),
                            ),
                          if (isMobile) ...[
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
                          ] else
                            AppGaps.v20,
                        ],
                      ),
                    ),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      padding: EdgeInsets.symmetric(horizontal: hPadding),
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
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: hPadding),
                      child: catalogState.isLoading &&
                              catalogState.papers.isEmpty
                          ? const Center(
                              child: Padding(
                                padding: AppEdgeInsets.all32,
                                child: CircularProgressIndicator(),
                              ),
                            )
                          : filteredPapers.isEmpty
                          ? _buildEmptyState(theme, context)
                          : isMobile
                          ? Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                for (int i = 0; i < filteredPapers.length; i++) ...[
                                  ExamPaperCard(
                                    paper: filteredPapers[i],
                                    notifier: notifier,
                                    isDownloading: catalogState.downloadingIds
                                        .contains(filteredPapers[i].id),
                                    isFeatured:
                                        i == 0 && filteredPapers[i].isDownloaded,
                                    latestScore: catalogState
                                        .latestScores[filteredPapers[i].id],
                                  ),
                                  if (i < filteredPapers.length - 1)
                                    AppGaps.v12,
                                ],
                              ],
                            )
                          : LayoutBuilder(
                              builder: (context, gridConstraints) {
                                final cols = gridConstraints.maxWidth >= 900
                                    ? 3
                                    : 2;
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
                                          isDesktop: true,
                                          isDownloading: catalogState
                                              .downloadingIds
                                              .contains(filteredPapers[i].id),
                                          isFeatured:
                                              i == 0 &&
                                              filteredPapers[i].isDownloaded,
                                          latestScore: catalogState
                                              .latestScores[filteredPapers[i].id],
                                        ),
                                      ),
                                  ],
                                );
                              },
                            ),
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
