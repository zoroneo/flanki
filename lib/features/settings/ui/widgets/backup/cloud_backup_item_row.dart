import 'package:shadcn_flutter/shadcn_flutter.dart';

import '../../../../../core/services/cloud_backup_service.dart';
import '../../../../../core/theme/app_tokens.dart';
import '../../../../../core/widgets/adaptive_modal.dart';
import '../../../../../core/widgets/flanki_hairline_card.dart';
import '../../../../sync/providers/cloud_backup_notifier.dart';

class CloudBackupItemRow extends StatelessWidget {
  final CloudBackupMetadata backup;
  final CloudBackupNotifier notifier;
  final CloudBackupState backupState;
  final AppLocalizations l10n;

  const CloudBackupItemRow({
    super.key,
    required this.backup,
    required this.notifier,
    required this.backupState,
    required this.l10n,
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
          Icon(
            LucideIcons.archive,
            size: AppIconSize.sm,
            color: theme.colorScheme.mutedForeground,
          ),
          AppGaps.h10,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  backup.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: AppTypography.small,
                    fontWeight: FontWeight.w600,
                    color: theme.colorScheme.foreground,
                  ),
                ),
                Text(
                  backup.formattedSize,
                  style: TextStyle(
                    fontSize: AppTypography.xSmall,
                    fontFamily: 'monospace',
                    color: theme.colorScheme.mutedForeground,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ),
          AppGaps.h8,
          GhostButton(
            size: ButtonSize.small,
            onPressed: () => _confirmRestore(context),
            child: Text(l10n.restoreBackup),
          ),
          ConstrainedBox(
            constraints: const BoxConstraints(
              minWidth: AppDimensions.touchTargetMin,
              minHeight: AppDimensions.touchTargetMin,
            ),
            child: IconButton.ghost(
              density: ButtonDensity.icon,
              icon: const Icon(LucideIcons.trash2, size: AppIconSize.sm),
              onPressed: () => notifier.deleteCloudBackup(backup.path),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmRestore(BuildContext context) async {
    final theme = Theme.of(context);
    final confirmed = await AdaptiveModal.show<bool>(
      context: context,
      useRootNavigator: true,
      desktopMaxWidth: 420,
      builder: (modalCtx, isDesktop) {
        return AdaptiveModalFrame(
          isDesktop: isDesktop,
          padding: EdgeInsets.all(isDesktop ? AppSpacing.xl : AppSpacing.md),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.restoreConfirmTitle,
                style: TextStyle(
                  fontSize: AppTypography.large,
                  fontWeight: FontWeight.w700,
                  color: theme.colorScheme.foreground,
                ),
              ),
              AppGaps.v8,
              Text(
                l10n.restoreConfirmMessage,
                style: TextStyle(
                  fontSize: AppTypography.small,
                  height: 1.45,
                  color: theme.colorScheme.mutedForeground,
                ),
              ),
              AppGaps.v20,
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Button.ghost(
                    onPressed: () => Navigator.of(modalCtx).pop(false),
                    child: Text(l10n.cancel),
                  ),
                  AppGaps.h8,
                  Button.primary(
                    onPressed: () => Navigator.of(modalCtx).pop(true),
                    child: Text(l10n.restoreBackup),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );

    if (confirmed == true && context.mounted) {
      final ok = await notifier.restoreFromCloud(backup.path);
      if (context.mounted) {
        final err = backupState.error ?? l10n.unknown;
        showToast(
          context: context,
          builder: (context, overlay) => FlankiHairlineCard(
            padding: AppEdgeInsets.h16v12,
            child: Basic(
              title: Text(ok ? l10n.restoreSuccess : l10n.restoreFailed(err)),
              leading: Icon(
                ok ? LucideIcons.check : LucideIcons.circleAlert,
                color: ok ? AppColors.success : AppColors.error,
              ),
            ),
          ),
        );
      }
    }
  }
}
