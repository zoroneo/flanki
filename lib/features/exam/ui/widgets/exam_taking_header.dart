import 'package:shadcn_flutter/shadcn_flutter.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/flanki_desktop_header.dart';
import '../../../../core/widgets/flanki_status_pill.dart';
import 'exam_taking_dialogs.dart';
import 'exam_time_progress_bar.dart';
import 'exam_timer_badge.dart';

/// Top bar (desktop workspace or mobile AppBar) + progress bar for [ExamTakingScreen].
class ExamTakingHeader extends StatelessWidget {
  final bool isDesktop;
  final bool isDrill;
  final bool isPaused;
  final bool isUntimed;
  final VoidCallback? onTogglePause;
  final String headerSubtitle;
  final bool isFlagged;
  final VoidCallback onToggleFlag;
  final VoidCallback onSubmit;

  const ExamTakingHeader({
    super.key,
    required this.isDesktop,
    required this.isDrill,
    this.isPaused = false,
    this.isUntimed = false,
    this.onTogglePause,
    required this.headerSubtitle,
    required this.isFlagged,
    required this.onToggleFlag,
    required this.onSubmit,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.colors;
    final l10n = context.l10n;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (isDesktop)
          FlankiDesktopHeader(
            maxWidth: AppDimensions.wideCatalogMaxWidth,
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
                            LucideIcons.x,
                            size: AppIconSize.md,
                          ),
                          onPressed: () =>
                              ExamTakingDialogs.showConfirmExit(context),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                l10n.grammarExitConfirm,
                                maxLines: 1,
                                softWrap: false,
                              ),
                              AppGaps.h6,
                              const ExamKbdCap(label: 'Esc'),
                            ],
                          ),
                        ),
                      ),
                      if (headerSubtitle.isNotEmpty) ...[
                        AppGaps.h12,
                        Flexible(
                          child: Text(
                            headerSubtitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.textStyles.xSmallMuted,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                AppGaps.h12,
                if (isDrill)
                  FlankiStatusPill(label: l10n.wrongNotebook)
                else if (isUntimed)
                  FlankiStatusPill(label: l10n.examModeUntimed)
                else
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const ExamTimerBadge(),
                      if (onTogglePause != null) ...[
                        AppGaps.h6,
                        IconButton.ghost(
                          size: ButtonSize.small,
                          icon: Icon(
                            isPaused ? LucideIcons.play : LucideIcons.pause,
                            size: AppIconSize.sm,
                          ),
                          onPressed: onTogglePause,
                        ),
                      ],
                    ],
                  ),
                AppGaps.h12,
                Expanded(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      MouseRegion(
                        cursor: SystemMouseCursors.click,
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: onToggleFlag,
                          child: Container(
                            height: AppDimensions.buttonHeightStandard,
                            padding: AppEdgeInsets.h12,
                            decoration: BoxDecoration(
                              color: isFlagged
                                  ? colors.ratingHardSoft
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
                                const ExamKbdCap(label: 'F'),
                              ],
                            ),
                          ),
                        ),
                      ),
                      AppGaps.h8,
                      SizedBox(
                        height: AppDimensions.buttonHeightStandard,
                        child: OutlineButton(
                          size: ButtonSize.small,
                          alignment: Alignment.center,
                          onPressed: onSubmit,
                          child: Text(
                            l10n.submitExam,
                            style: const TextStyle(
                              fontSize: AppTypography.nav,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          )
        else
          AppBar(
            child: SizedBox(
              height: AppDimensions.touchTargetMin,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        minWidth: AppDimensions.touchTargetMin,
                        minHeight: AppDimensions.touchTargetMin,
                      ),
                      child: IconButton.ghost(
                        icon: const Icon(LucideIcons.x, size: AppIconSize.md),
                        onPressed: () =>
                            ExamTakingDialogs.showConfirmExit(context),
                      ),
                    ),
                  ),
                  Align(
                    alignment: Alignment.center,
                    child: isDrill
                        ? FlankiStatusPill(label: l10n.wrongNotebook)
                        : const ExamTimerBadge(),
                  ),
                  Align(
                    alignment: Alignment.centerRight,
                    child: OutlineButton(
                      size: ButtonSize.small,
                      onPressed: onSubmit,
                      child: Text(
                        l10n.submitExam,
                        style: const TextStyle(
                          fontSize: AppTypography.nav,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        const ExamTimeProgressBar(),
      ],
    );
  }
}

/// Compact keyboard shortcut cap pill for desktop exam shortcuts.
class ExamKbdCap extends StatelessWidget {
  final String label;

  const ExamKbdCap({super.key, required this.label});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.colors;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: colors.surfaceSubtle,
        borderRadius: AppRadius.borderSm,
      ),
      child: Text(
        label,
        style: theme.typography.xSmall.copyWith(
          fontFamily: AppTypography.fontFamilyMono,
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: theme.colorScheme.foreground,
        ),
      ),
    );
  }
}
