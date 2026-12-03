import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart';

import '../../../../core/database/database_service.dart';
import '../../../../core/providers/shared_deck_provider.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/adaptive_modal.dart';
import '../../../../core/widgets/flanki_status_pill.dart';

/// Modal sheet allowing users to selectively enable or disable cloud sync per deck.
class SelectiveSyncSheet extends ConsumerWidget {
  final bool isDesktop;

  const SelectiveSyncSheet({super.key, this.isDesktop = false});

  static Future<void> show(BuildContext context) {
    return AdaptiveModal.show<void>(
      context: context,
      useRootNavigator: true,
      builder: (context, isDesktop) => SelectiveSyncSheet(isDesktop: isDesktop),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colors = context.colors;
    final decks = ref.watch(sharedDeckListProvider);

    return AdaptiveModalFrame(
      isDesktop: isDesktop,
      header: Container(
        padding: EdgeInsets.fromLTRB(
          isDesktop ? AppSpacing.xl : AppSpacing.md,
          isDesktop ? AppSpacing.lg : AppSpacing.xs,
          isDesktop ? AppSpacing.xl : AppSpacing.md,
          AppSpacing.smPlus,
        ),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: colors.borderHairline,
              width: AppDimensions.hairline,
            ),
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.selectiveSyncTitle,
                    style: TextStyle(
                      fontSize: AppTypography.large,
                      fontWeight: FontWeight.w700,
                      color: theme.colorScheme.foreground,
                    ),
                  ),
                  AppGaps.v4,
                  Text(
                    l10n.selectiveSyncSubtitle,
                    style: TextStyle(
                      fontSize: AppTypography.xSmall,
                      color: theme.colorScheme.mutedForeground,
                    ),
                  ),
                ],
              ),
            ),
            AppGaps.h8,
            ConstrainedBox(
              constraints: const BoxConstraints(
                minWidth: AppDimensions.touchTargetMin,
                minHeight: AppDimensions.touchTargetMin,
              ),
              child: IconButton.ghost(
                density: ButtonDensity.icon,
                icon: const Icon(LucideIcons.x, size: AppIconSize.md),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
          ],
        ),
      ),
      padding: EdgeInsets.fromLTRB(
        isDesktop ? AppSpacing.xl : AppSpacing.md,
        AppSpacing.smPlus,
        isDesktop ? AppSpacing.xl : AppSpacing.md,
        isDesktop ? AppSpacing.xl : AppSpacing.lg,
      ),
      child: decks.isEmpty
          ? Padding(
              padding: AppEdgeInsets.all24,
              child: Center(
                child: Text(
                  l10n.noDecksFound,
                  style: TextStyle(
                    fontSize: AppTypography.small,
                    color: theme.colorScheme.mutedForeground,
                  ),
                ),
              ),
            )
          : Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < decks.length; i++) ...[
                  if (i > 0) AppGaps.v8,
                  _SelectiveSyncRow(
                    title: decks[i].title,
                    isSyncEnabled: decks[i].isSyncEnabled,
                    activeLabel: l10n.deckSyncActive,
                    excludedLabel: l10n.deckExcludedFromSync,
                    onChanged: (val) => DatabaseService.instance.toggleDeckSync(
                      decks[i].id,
                      val,
                    ),
                  ),
                ],
              ],
            ),
    );
  }
}

class _SelectiveSyncRow extends StatelessWidget {
  final String title;
  final bool isSyncEnabled;
  final String activeLabel;
  final String excludedLabel;
  final ValueChanged<bool> onChanged;

  const _SelectiveSyncRow({
    required this.title,
    required this.isSyncEnabled,
    required this.activeLabel,
    required this.excludedLabel,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.colors;

    return Container(
      padding: AppEdgeInsets.h12v8,
      decoration: BoxDecoration(
        color: colors.surfaceSubtle,
        borderRadius: AppRadius.borderLg,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: AppTypography.small,
                    fontWeight: FontWeight.w600,
                    color: theme.colorScheme.foreground,
                  ),
                ),
                AppGaps.v4,
                FlankiStatusPill(
                  label: isSyncEnabled ? activeLabel : excludedLabel,
                  tone: isSyncEnabled
                      ? FlankiPillTone.success
                      : FlankiPillTone.neutral,
                  padding: AppEdgeInsets.h8v2,
                ),
              ],
            ),
          ),
          AppGaps.h8,
          Switch(value: isSyncEnabled, onChanged: onChanged),
        ],
      ),
    );
  }
}
