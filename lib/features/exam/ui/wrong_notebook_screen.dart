import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart';

import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/flanki_desktop_header.dart';
import '../../../core/widgets/flanki_status_pill.dart';
import '../../../router/app_router.dart';
import '../models/exam_models.dart';
import '../providers/wrong_notebook_notifier.dart';
import 'widgets/wrong_notebook_body.dart';

/// Displays recorded exam mistakes with status filtering, answer contrast,
/// explanations, and quick unmastered drill launch.
class WrongNotebookScreen extends HookConsumerWidget {
  const WrongNotebookScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
            : AppSpacing.pageTablet;

        return CallbackShortcuts(
          bindings: {
            const SingleActivator(LogicalKeyboardKey.escape): () =>
                _handleBack(context),
          },
          child: Focus(
            autofocus: true,
            child: Scaffold(
              headers: [
                if (isDesktop)
                  FlankiDesktopHeader(
                    maxWidth: AppDimensions.wideContentMaxWidth,
                    child: Row(
                      children: [
                        Expanded(
                          child: Row(
                            children: [
                              SizedBox(
                                height: AppDimensions.buttonHeightStandard,
                                child: GhostButton(
                                  size: ButtonSize.small,
                                  alignment: Alignment.center,
                                  leading: const Icon(
                                    LucideIcons.arrowLeft,
                                    size: AppIconSize.md,
                                  ),
                                  onPressed: () => _handleBack(context),
                                  child: Text(l10n.navExams),
                                ),
                              ),
                              AppGaps.h8,
                              Text('/', style: context.textStyles.smallMuted),
                              AppGaps.h8,
                              Flexible(
                                child: Text(
                                  l10n.wrongNotebook,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: context.textStyles.bodySemiBold
                                      .copyWith(fontWeight: FontWeight.w700),
                                ),
                              ),
                              AppGaps.h8,
                              FlankiStatusPill(
                                label: l10n.grammarQuestionsCountPill(
                                  state.totalCount,
                                ),
                                tone: FlankiPillTone.neutral,
                                borderRadius: AppRadius.borderMd,
                                padding: AppEdgeInsets.h8v4,
                                fontSize: AppTypography.xSmall,
                              ),
                            ],
                          ),
                        ),
                        AppGaps.h16,
                        SizedBox(
                          height: AppDimensions.buttonHeightStandard,
                          child: PrimaryButton(
                            alignment: Alignment.center,
                            onPressed: drillQuestions.isEmpty
                                ? null
                                : startDrill,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  LucideIcons.play,
                                  size: AppIconSize.xsPlus,
                                ),
                                AppGaps.h6,
                                Text(
                                  l10n.wrongDrillStartCta(
                                    drillQuestions.length,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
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
                      leading: [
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
                      title: Text(
                        l10n.wrongNotebook,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.textStyles.largeBold.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      trailing: [
                        FlankiStatusPill(
                          label: l10n.grammarQuestionsCountPill(
                            state.totalCount,
                          ),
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
                    ? WrongNotebookDesktopBody(
                        state: state,
                        filteredItems: filteredItems,
                        notifier: notifier,
                      )
                    : WrongNotebookMobileBody(
                        state: state,
                        filteredItems: filteredItems,
                        drillCount: drillQuestions.length,
                        onStartDrill: drillQuestions.isEmpty
                            ? null
                            : startDrill,
                        notifier: notifier,
                        hPadding: hPadding,
                      ),
              ),
            ),
          ),
        );
      },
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
