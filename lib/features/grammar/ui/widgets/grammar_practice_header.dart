import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/flanki_desktop_header.dart';
import '../../../../core/widgets/flanki_status_pill.dart';
import '../../../../router/app_router.dart';
import '../../data/grammar_service.dart';
import '../../models/grammar_models.dart';
import '../../providers/grammar_session_notifier.dart';
import 'grammar_cheatsheet_modal.dart';
import 'grammar_exit_dialog.dart';

/// Top bar (desktop workspace or mobile AppBar) for [GrammarPracticeScreen].
class GrammarPracticeHeader extends ConsumerWidget {
  final bool isMobile;
  final String headerTitle;
  final bool isGhostChallenge;
  final int currentIndex;
  final int totalQuestions;

  const GrammarPracticeHeader({
    super.key,
    required this.isMobile,
    required this.headerTitle,
    required this.isGhostChallenge,
    required this.currentIndex,
    required this.totalQuestions,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final allUnits = ref.watch(grammarUnitsProvider).value;
    final currentUnit = ref.watch(
      grammarSessionNotifierProvider.select((s) => s.unit),
    );
    final cheatsheetUnits = (allUnits != null && allUnits.isNotEmpty)
        ? allUnits
        : (currentUnit != null ? [currentUnit] : const <GrammarUnit>[]);

    if (!isMobile) {
      final colors = context.colors;
      final counterText = totalQuestions > 0
          ? '${(currentIndex + 1).toString().padLeft(2, '0')} / ${totalQuestions.toString().padLeft(2, '0')}'
          : '00 / 00';

      return FlankiDesktopHeader(
        maxWidth: 1120.0,
        child: Row(
          children: [
            SizedBox(
              height: AppDimensions.buttonHeightStandard,
              child: GhostButton(
                size: ButtonSize.small,
                alignment: Alignment.center,
                leading: const Icon(LucideIcons.x, size: AppIconSize.md),
                onPressed: () => GrammarExitDialog.show(context),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      l10n.grammarExitConfirm,
                      maxLines: 1,
                      softWrap: false,
                    ),
                    AppGaps.h6,
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: colors.surfaceSubtle,
                        borderRadius: AppRadius.borderSm,
                      ),
                      child: Text(
                        'Esc',
                        style: theme.typography.xSmall.copyWith(
                          fontFamily: AppTypography.fontFamilyMono,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: theme.colorScheme.foreground,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: Center(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(
                      child: Text(
                        headerTitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.textStyles.smallSemiBold,
                      ),
                    ),
                    AppGaps.h10,
                    FlankiStatusPill(
                      label: counterText,
                      tone: FlankiPillTone.neutral,
                      foregroundColor: theme.colorScheme.mutedForeground,
                      padding: AppEdgeInsets.h8v2,
                      fontSize: AppTypography.xSmall,
                    ),
                  ],
                ),
              ),
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (cheatsheetUnits.isNotEmpty)
                  SizedBox(
                    height: AppDimensions.buttonHeightStandard,
                    child: OutlineButton(
                      size: ButtonSize.small,
                      alignment: Alignment.center,
                      leading: const Icon(
                        LucideIcons.bookMarked,
                        size: AppIconSize.sm,
                      ),
                      onPressed: () => GrammarCheatsheetModal.show(
                        context,
                        units: cheatsheetUnits,
                        initialUnitId: currentUnit?.unitId,
                      ),
                      child: Text(
                        l10n.grammarCheatsheetButton,
                        maxLines: 1,
                        softWrap: false,
                      ),
                    ),
                  ),
                if (!isGhostChallenge && currentUnit != null) ...[
                  AppGaps.h8,
                  SizedBox(
                    height: AppDimensions.buttonHeightStandard,
                    child: GhostButton(
                      size: ButtonSize.small,
                      alignment: Alignment.center,
                      leading: const Icon(
                        LucideIcons.fileText,
                        size: AppIconSize.sm,
                      ),
                      onPressed: () => context.push(
                        AppRoutes.grammarTheory(currentUnit.unitId),
                      ),
                      child: Text(
                        l10n.grammarTheoryButton,
                        maxLines: 1,
                        softWrap: false,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      );
    }

    return AppBar(
      leading: [
        IconButton.ghost(
          density: ButtonDensity.icon,
          icon: const Icon(LucideIcons.x, size: AppIconSize.md),
          onPressed: () => GrammarExitDialog.show(context),
        ),
      ],
      title: Text(
        headerTitle,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(
          fontSize: AppTypography.base,
          fontWeight: FontWeight.w600,
        ),
      ),
      trailing: [
        if (cheatsheetUnits.isNotEmpty)
          IconButton.ghost(
            density: ButtonDensity.icon,
            icon: const Icon(LucideIcons.bookMarked, size: AppIconSize.md),
            onPressed: () => GrammarCheatsheetModal.show(
              context,
              units: cheatsheetUnits,
              initialUnitId: currentUnit?.unitId,
            ),
          ),
      ],
    );
  }
}
