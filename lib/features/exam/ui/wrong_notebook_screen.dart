import 'package:animated_emoji/animated_emoji.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart';

import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/flanki_animated_emoji.dart';
import '../../../core/widgets/flanki_filter_chip.dart';
import '../../../core/widgets/flanki_hairline_card.dart';
import '../../../core/widgets/flanki_status_pill.dart';
import '../../../router/app_router.dart';
import '../models/exam_models.dart';
import '../providers/wrong_notebook_notifier.dart';
import 'widgets/wrong_notebook_card.dart';
import 'widgets/wrong_notebook_sidebar.dart';

/// Displays recorded exam mistakes with status filtering, answer contrast,
/// explanations, and quick unmastered drill launch.
class WrongNotebookScreen extends HookConsumerWidget {
  const WrongNotebookScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colors = context.colors;
    final l10n = context.l10n;
    final state = ref.watch(wrongNotebookProvider);
    final notifier = ref.read(wrongNotebookProvider.notifier);

    final filteredItems = state.filteredItems;
    final drillQuestions = _collectDrillQuestions(state.unmasteredItems);

    void startDrill() {
      if (drillQuestions.isEmpty) return;
      context.push(
        AppRoutes.examTaking('wrong_notebook_drill'),
        extra: drillQuestions,
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final isDesktop = width >= 950;
        final hPadding = width < 600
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
                leading: [
                  if (isDesktop)
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => _handleBack(context),
                      child: MouseRegion(
                        cursor: SystemMouseCursors.click,
                        child: Padding(
                          padding: AppEdgeInsets.h8v4,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                LucideIcons.arrowLeft,
                                size: AppIconSize.sm,
                                color: theme.colorScheme.mutedForeground,
                              ),
                              AppGaps.h6,
                              Text(
                                l10n.navExams,
                                style: context.textStyles.nav.copyWith(
                                  color: theme.colorScheme.mutedForeground,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    )
                  else
                    ConstrainedBox(
                      constraints: const BoxConstraints(
                        minWidth: AppDimensions.touchTargetMin,
                        minHeight: AppDimensions.touchTargetMin,
                      ),
                      child: IconButton.ghost(
                        icon: const Icon(
                          LucideIcons.arrowLeft,
                          size: AppIconSize.md,
                        ),
                        onPressed: () => _handleBack(context),
                      ),
                    ),
                ],
                title: Row(
                  children: [
                    if (isDesktop) ...[
                      Text(
                        '/',
                        style: context.textStyles.smallMuted,
                      ),
                      AppGaps.h8,
                    ],
                    Flexible(
                      child: Text(
                        l10n.wrongNotebook,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style:
                            (isDesktop
                                    ? context.textStyles.bodySemiBold
                                    : context.textStyles.largeBold)
                                .copyWith(fontWeight: FontWeight.w700),
                      ),
                    ),
                    if (isDesktop) ...[
                      AppGaps.h8,
                      FlankiStatusPill(
                        label: l10n.grammarQuestionsCountPill(state.totalCount),
                        tone: FlankiPillTone.neutral,
                        borderRadius: AppRadius.borderMd,
                        padding: AppEdgeInsets.h8v4,
                        fontSize: AppTypography.xSmall,
                      ),
                    ],
                  ],
                ),
                trailing: [
                  if (isDesktop)
                    PrimaryButton(
                      onPressed: drillQuestions.isEmpty ? null : startDrill,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            LucideIcons.play,
                            size: AppIconSize.xsPlus,
                          ),
                          AppGaps.h6,
                          Text(
                            l10n.wrongDrillStartCta(drillQuestions.length),
                          ),
                        ],
                      ),
                    )
                  else
                    FlankiStatusPill(
                      label: l10n.grammarQuestionsCountPill(state.totalCount),
                      tone: FlankiPillTone.neutral,
                      borderRadius: AppRadius.borderMd,
                      padding: AppEdgeInsets.h8v4,
                      fontSize: AppTypography.xSmall,
                    ),
                ],
              ),
            ),
          ],
          child: SafeArea(
            top: false,
            child: state.isLoading && state.allItems.isEmpty
                ? const Center(child: CircularProgressIndicator())
                : isDesktop
                ? _buildDesktopBody(
                    context: context,
                    state: state,
                    filteredItems: filteredItems,
                    notifier: notifier,
                    hPadding: hPadding,
                  )
                : _buildMobileBody(
                    context: context,
                    state: state,
                    filteredItems: filteredItems,
                    drillCount: drillQuestions.length,
                    onStartDrill: drillQuestions.isEmpty ? null : startDrill,
                    notifier: notifier,
                    hPadding: hPadding,
                  ),
          ),
        );
      },
    );
  }

  Widget _buildMobileBody({
    required BuildContext context,
    required WrongNotebookState state,
    required List<WrongNotebookItem> filteredItems,
    required int drillCount,
    required VoidCallback? onStartDrill,
    required WrongNotebookNotifier notifier,
    required double hPadding,
  }) {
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
                child: _ErrorBanner(
                  message: localizedErr,
                  onRetry: notifier.loadNotebook,
                ),
              ),
            Expanded(
              child: filteredItems.isEmpty
                  ? _buildEmptyState(context, hasAnyItems: state.allItems.isNotEmpty)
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
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDesktopBody({
    required BuildContext context,
    required WrongNotebookState state,
    required List<WrongNotebookItem> filteredItems,
    required WrongNotebookNotifier notifier,
    required double hPadding,
  }) {
    final l10n = context.l10n;
    final localizedErr = state.getLocalizedError(l10n);

    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: AppDimensions.wideContentMaxWidth,
        ),
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            hPadding,
            AppSpacing.xl,
            hPadding,
            AppSpacing.xl,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 4,
                child: WrongNotebookSidebar(
                  state: state,
                  onSelectFilter: notifier.filterStatus,
                ),
              ),
              AppGaps.h24,
              Expanded(
                flex: 8,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (localizedErr != null) ...[
                      _ErrorBanner(
                        message: localizedErr,
                        onRetry: notifier.loadNotebook,
                      ),
                      AppGaps.v12,
                    ],
                    Expanded(
                      child: filteredItems.isEmpty
                          ? _buildEmptyState(
                              context,
                              hasAnyItems: state.allItems.isNotEmpty,
                            )
                          : ListView.separated(
                              padding: const EdgeInsets.only(
                                bottom: AppSpacing.xl,
                              ),
                              itemCount: filteredItems.length,
                              separatorBuilder: (_, _) => AppGaps.v16,
                              itemBuilder: (context, index) {
                                final item = filteredItems[index];
                                return WrongNotebookCard(
                                  item: item,
                                  onMarkStatus: (status) => notifier.markStatus(
                                    item.wrong.id,
                                    status,
                                  ),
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

  Widget _buildEmptyState(BuildContext context, {required bool hasAnyItems}) {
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

  List<ExamQuestionModel> _collectDrillQuestions(
    List<WrongNotebookItem> unmasteredItems,
  ) {
    final seenIds = <String>{};
    final result = <ExamQuestionModel>[];
    for (final item in unmasteredItems) {
      final q = item.question;
      if (q != null && seenIds.add(q.id)) {
        result.add(q);
      }
    }
    return result;
  }

  void _handleBack(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.exams);
    }
  }
}

class _ErrorBanner extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorBanner({required this.message, required this.onRetry});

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
