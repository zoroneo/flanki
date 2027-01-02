import 'package:animated_emoji/animated_emoji.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/flanki_animated_emoji.dart';
import '../../../../core/widgets/flanki_filter_chip.dart';
import '../../../../core/widgets/flanki_hairline_card.dart';
import '../../models/exam_models.dart';
import '../../providers/wrong_notebook_notifier.dart';
import 'save_wrong_to_flashcard_dialog.dart';
import 'wrong_notebook_card.dart';
import 'wrong_notebook_sidebar.dart';

/// Mobile filter-chip + CTA list body for [WrongNotebookScreen].
class WrongNotebookMobileBody extends StatelessWidget {
  final WrongNotebookState state;
  final List<WrongNotebookItem> filteredItems;
  final int drillCount;
  final VoidCallback? onStartDrill;
  final WrongNotebookNotifier notifier;
  final double hPadding;

  const WrongNotebookMobileBody({
    super.key,
    required this.state,
    required this.filteredItems,
    required this.drillCount,
    required this.onStartDrill,
    required this.notifier,
    required this.hPadding,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final localizedErr = state.getLocalizedError(l10n);

    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: AppDimensions.deckGridMaxWidth,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.fromLTRB(
                hPadding,
                AppSpacing.md,
                hPadding,
                AppSpacing.xs,
              ),
              child: Row(
                children: [
                  FlankiFilterChip(
                    label: l10n.wrongAllFilterLabel,
                    count: state.totalCount,
                    isSelected: state.filterStatus == null,
                    onTap: () => notifier.filterStatus(null),
                  ),
                  AppGaps.h6,
                  FlankiFilterChip(
                    label: l10n.wrongStatusNew,
                    count: state.newCount,
                    isSelected:
                        state.filterStatus == WrongQuestionStatus.newQuestion,
                    onTap: () =>
                        notifier.filterStatus(WrongQuestionStatus.newQuestion),
                  ),
                  AppGaps.h6,
                  FlankiFilterChip(
                    label: l10n.wrongStatusReviewing,
                    count: state.reviewingCount,
                    isSelected:
                        state.filterStatus == WrongQuestionStatus.reviewing,
                    onTap: () =>
                        notifier.filterStatus(WrongQuestionStatus.reviewing),
                  ),
                  AppGaps.h6,
                  FlankiFilterChip(
                    label: l10n.wrongStatusMastered,
                    count: state.masteredCount,
                    isSelected:
                        state.filterStatus == WrongQuestionStatus.mastered,
                    onTap: () =>
                        notifier.filterStatus(WrongQuestionStatus.mastered),
                  ),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(
                hPadding,
                AppSpacing.sm,
                hPadding,
                AppSpacing.smPlus,
              ),
              child: SizedBox(
                width: double.infinity,
                child: PrimaryButton(
                  onPressed: onStartDrill,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(LucideIcons.play, size: AppIconSize.sm),
                      AppGaps.h8,
                      Flexible(
                        child: Text(
                          l10n.wrongDrillStartCta(drillCount),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            if (localizedErr != null)
              Padding(
                padding: EdgeInsets.symmetric(horizontal: hPadding),
                child: _WrongNotebookErrorBanner(
                  message: localizedErr,
                  onRetry: notifier.loadNotebook,
                ),
              ),
            Expanded(
              child: filteredItems.isEmpty
                  ? _WrongNotebookEmptyState(
                      hasAnyItems: state.allItems.isNotEmpty,
                    )
                  : ListView.separated(
                      padding: EdgeInsets.fromLTRB(
                        hPadding,
                        AppSpacing.xs,
                        hPadding,
                        AppSpacing.xl,
                      ),
                      itemCount: filteredItems.length,
                      separatorBuilder: (_, _) => AppGaps.v12,
                      itemBuilder: (context, index) {
                        final item = filteredItems[index];
                        return WrongNotebookCard(
                          item: item,
                          onMarkStatus: (status) =>
                              notifier.markStatus(item.wrong.id, status),
                          onSaveToFlashcard: item.question != null
                              ? () => SaveWrongToFlashcardDialog.show(
                                  context,
                                  question: item.question!,
                                  examTitle: item.examTitle,
                                )
                              : null,
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Desktop 4/8 split workspace body for [WrongNotebookScreen].
class WrongNotebookDesktopBody extends HookWidget {
  final WrongNotebookState state;
  final List<WrongNotebookItem> filteredItems;
  final WrongNotebookNotifier notifier;

  const WrongNotebookDesktopBody({
    super.key,
    required this.state,
    required this.filteredItems,
    required this.notifier,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final localizedErr = state.getLocalizedError(l10n);
    final listScrollController = useScrollController();

    useEffect(() {
      if (listScrollController.hasClients) {
        listScrollController.jumpTo(0);
      }
      return null;
    }, [state.filterStatus]);

    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: AppDimensions.wideContentMaxWidth,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.xl,
            vertical: AppSpacing.xxl,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 4,
                child: SingleChildScrollView(
                  child: WrongNotebookSidebar(
                    state: state,
                    onSelectFilter: notifier.filterStatus,
                  ),
                ),
              ),
              AppGaps.h32,
              Expanded(
                flex: 8,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (localizedErr != null) ...[
                      _WrongNotebookErrorBanner(
                        message: localizedErr,
                        onRetry: notifier.loadNotebook,
                      ),
                      AppGaps.v12,
                    ],
                    Expanded(
                      child: filteredItems.isEmpty
                          ? _WrongNotebookEmptyState(
                              hasAnyItems: state.allItems.isNotEmpty,
                            )
                          : ListView.separated(
                              controller: listScrollController,
                              padding: const EdgeInsets.only(
                                bottom: AppSpacing.xl,
                              ),
                              itemCount: filteredItems.length,
                              separatorBuilder: (_, _) => AppGaps.v16,
                              itemBuilder: (context, index) {
                                final item = filteredItems[index];
                                return WrongNotebookCard(
                                  item: item,
                                  isDesktop: true,
                                  onMarkStatus: (status) => notifier.markStatus(
                                    item.wrong.id,
                                    status,
                                  ),
                                  onSaveToFlashcard: item.question != null
                                      ? () => SaveWrongToFlashcardDialog.show(
                                          context,
                                          question: item.question!,
                                          examTitle: item.examTitle,
                                        )
                                      : null,
                                );
                              },
                            ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WrongNotebookEmptyState extends StatelessWidget {
  final bool hasAnyItems;

  const _WrongNotebookEmptyState({required this.hasAnyItems});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: AppEdgeInsets.all32,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const FlankiAnimatedEmoji(
              emoji: AnimatedEmojis.sunglassesFace,
              size: 56.0,
            ),
            AppGaps.v12,
            Text(
              hasAnyItems ? l10n.examFilterEmpty : l10n.noWrongQuestionsTitle,
              textAlign: TextAlign.center,
              style: context.textStyles.bodySemiBold,
            ),
            if (!hasAnyItems) ...[
              AppGaps.v4,
              Text(
                l10n.noWrongQuestionsDesc,
                textAlign: TextAlign.center,
                style: context.textStyles.small.copyWith(
                  color: theme.colorScheme.mutedForeground,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _WrongNotebookErrorBanner extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _WrongNotebookErrorBanner({
    required this.message,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: FlankiHairlineCard(
        padding: AppEdgeInsets.h16v12,
        backgroundColor: colors.ratingAgainSoft,
        child: Row(
          children: [
            Expanded(
              child: Text(
                message,
                style: context.textStyles.xSmallSemiBold.copyWith(
                  color: colors.ratingAgainInk,
                ),
              ),
            ),
            AppGaps.h8,
            OutlineButton(
              size: ButtonSize.small,
              onPressed: onRetry,
              child: Text(l10n.refreshTooltip),
            ),
          ],
        ),
      ),
    );
  }
}
