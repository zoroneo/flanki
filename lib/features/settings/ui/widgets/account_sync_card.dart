import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/adaptive_modal.dart';
import '../../../../core/widgets/flanki_hairline_card.dart';
import '../../../sync/providers/auth_notifier.dart';
import '../../../sync/providers/supabase_auth_notifier.dart';
import '../../../sync/providers/sync_state_notifier.dart';
import '../../../sync/ui/anki_web_auth_sheet.dart';
import '../../../sync/ui/supabase_auth_sheet.dart';
import '../../../sync/ui/widgets/sync_diagnostics_sheet.dart';
import 'cloud_backup_card.dart';

/// Unified Stitch hairline-grouped Sync, AnkiWeb, and Cloud Backup card.
class AccountSyncCard extends ConsumerWidget {
  final ValueNotifier<bool>? isSyncing;
  final Future<void> Function()? onSync;

  const AccountSyncCard({super.key, this.isSyncing, this.onSync});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cloudAuth = ref.watch(supabaseAuthNotifierProvider);
    final cloudAuthNotifier = ref.read(supabaseAuthNotifierProvider.notifier);
    final syncState = ref.watch(syncStateNotifierProvider);
    final syncNotifier = ref.read(syncStateNotifierProvider.notifier);
    final ankiAuthState = ref.watch(authNotifierProvider);
    final ankiAuthNotifier = ref.read(authNotifierProvider.notifier);

    final theme = Theme.of(context);
    final colors = context.colors;
    final l10n = context.l10n;

    return FlankiHairlineCard(
      padding: AppEdgeInsets.zero,
      clipAntiAlias: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildCloudRow(
            context,
            theme,
            colors,
            l10n,
            cloudAuth,
            cloudAuthNotifier,
            syncState,
            syncNotifier,
          ),
          const Divider(height: AppDimensions.hairline),
          _buildAnkiWebRow(
            context,
            theme,
            colors,
            l10n,
            ankiAuthState,
            ankiAuthNotifier,
          ),
          const Divider(height: AppDimensions.hairline),
          _buildCloudBackupRow(context, theme, l10n),
        ],
      ),
    );
  }

  Widget _buildCloudRow(
    BuildContext context,
    ThemeData theme,
    AppColorsExtension colors,
    AppLocalizations l10n,
    SupabaseAuthState cloudAuth,
    SupabaseAuthNotifier cloudAuthNotifier,
    SyncUiState syncState,
    SyncStateNotifier syncNotifier,
  ) {
    final isOnlineAndAuthed = cloudAuth.isAuthenticated && !syncState.isOffline;

    final rowContent = Padding(
      padding: AppEdgeInsets.all16,
      child: Row(
        children: [
          Container(
            width: AppDimensions.iconBadgeSize,
            height: AppDimensions.iconBadgeSize,
            decoration: BoxDecoration(
              color: isOnlineAndAuthed
                  ? colors.ratingEasySoft
                  : colors.surfaceSubtle,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Icon(
                cloudAuth.isAuthenticated && !syncState.isOffline
                    ? LucideIcons.cloud
                    : LucideIcons.cloudOff,
                color: isOnlineAndAuthed
                    ? colors.ratingEasyInk
                    : theme.colorScheme.mutedForeground,
                size: AppIconSize.md,
              ),
            ),
          ),
          AppGaps.h12,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  cloudAuth.isAuthenticated
                      ? (cloudAuth.email ?? '')
                      : l10n.cloudNotConnected,
                  style: context.textStyles.smallSemiBold,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                AppGaps.v2,
                Text(
                  _getCloudSubtitle(l10n, cloudAuth, syncState),
                  style: context.textStyles.xSmallMuted,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          AppGaps.h8,
          if (cloudAuth.isAuthenticated)
            _CompactActionPillButton(
              label: syncState.isSyncing ? l10n.syncing : l10n.sync,
              isLoading: syncState.isSyncing,
              onTap: syncState.isSyncing ? null : () => syncNotifier.syncNow(),
            )
          else
            PrimaryButton(
              size: ButtonSize.small,
              onPressed: () => SupabaseAuthSheet.show(context),
              child: Text(l10n.signInCloud, maxLines: 1, softWrap: false),
            ),
        ],
      ),
    );

    if (!cloudAuth.isAuthenticated) return rowContent;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => _showCloudAccountModal(
          context,
          theme,
          colors,
          l10n,
          cloudAuth.email ?? '',
          cloudAuthNotifier,
        ),
        child: rowContent,
      ),
    );
  }

  Widget _buildAnkiWebRow(
    BuildContext context,
    ThemeData theme,
    AppColorsExtension colors,
    AppLocalizations l10n,
    dynamic ankiAuthState,
    dynamic ankiAuthNotifier,
  ) {
    final isLinked = ankiAuthState.isAuthenticated == true;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          if (isLinked) {
            ankiAuthNotifier.logout();
          } else {
            AnkiWebAuthSheet.show(context);
          }
        },
        child: Padding(
          padding: AppEdgeInsets.h16v12,
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.ankiWebLegacy,
                      style: context.textStyles.small.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    AppGaps.v2,
                    Text(
                      isLinked
                          ? '${l10n.linkedBadge} · ${l10n.logout}'
                          : l10n.connectAnkiWebSubtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.textStyles.xSmall.copyWith(
                        color: isLinked
                            ? colors.ratingEasyInk
                            : theme.colorScheme.mutedForeground,
                        fontWeight: isLinked
                            ? FontWeight.w500
                            : FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ),
              AppGaps.h8,
              Icon(
                LucideIcons.chevronRight,
                size: AppIconSize.smPlus,
                color: theme.colorScheme.mutedForeground,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCloudBackupRow(
    BuildContext context,
    ThemeData theme,
    AppLocalizations l10n,
  ) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => _showCloudBackupModal(context, l10n),
        child: Padding(
          padding: AppEdgeInsets.h16v12,
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.cloudBackupTitle,
                      style: context.textStyles.small.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    AppGaps.v2,
                    Text(
                      l10n.cloudBackupSubtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.textStyles.xSmallMuted,
                    ),
                  ],
                ),
              ),
              AppGaps.h8,
              Icon(
                LucideIcons.chevronRight,
                size: AppIconSize.smPlus,
                color: theme.colorScheme.mutedForeground,
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _getCloudSubtitle(
    AppLocalizations l10n,
    SupabaseAuthState cloudAuth,
    SyncUiState syncState,
  ) {
    if (!cloudAuth.isAuthenticated) {
      return l10n.loginToSyncHint;
    }
    if (syncState.isSyncing) {
      return l10n.syncing;
    }
    if (syncState.isOffline) {
      return l10n.syncNoInternet;
    }
    final lastSyncedAt = syncState.lastSyncedAt;
    if (lastSyncedAt != null) {
      final timeStr =
          '${lastSyncedAt.hour.toString().padLeft(2, '0')}:${lastSyncedAt.minute.toString().padLeft(2, '0')}';
      return syncState.pendingCount > 0
          ? '${l10n.syncedAt(timeStr)} · ${l10n.pendingChanges(syncState.pendingCount)}'
          : l10n.syncedAt(timeStr);
    }
    return l10n.readyToSync;
  }

  void _showCloudAccountModal(
    BuildContext context,
    ThemeData theme,
    AppColorsExtension colors,
    AppLocalizations l10n,
    String email,
    SupabaseAuthNotifier cloudAuthNotifier,
  ) {
    AdaptiveModal.show<void>(
      context: context,
      useRootNavigator: true,
      builder: (modalContext, isDesktop) {
        return AdaptiveModalFrame(
          isDesktop: isDesktop,
          header: Padding(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.md,
              isDesktop ? AppSpacing.md : AppSpacing.xs,
              AppSpacing.md,
              AppSpacing.smPlus,
            ),
            child: Text(
              email,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.typography.base.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          padding: AppEdgeInsets.h16v12,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              OutlineButton(
                alignment: Alignment.center,
                onPressed: () {
                  Navigator.of(modalContext).pop();
                  SyncDiagnosticsSheet.show(context);
                },
                leading: const Icon(LucideIcons.activity, size: AppIconSize.sm),
                child: Text(l10n.readyToSync),
              ),
              AppGaps.v8,
              OutlineButton(
                alignment: Alignment.center,
                onPressed: () async {
                  Navigator.of(modalContext).pop();
                  await cloudAuthNotifier.signOut();
                },
                leading: Icon(
                  LucideIcons.logOut,
                  size: AppIconSize.sm,
                  color: colors.error,
                ),
                child: Text(l10n.logout, style: TextStyle(color: colors.error)),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showCloudBackupModal(BuildContext context, AppLocalizations l10n) {
    AdaptiveModal.show<void>(
      context: context,
      useRootNavigator: true,
      builder: (modalContext, isDesktop) {
        return AdaptiveModalFrame(
          isDesktop: isDesktop,
          padding: EdgeInsets.all(isDesktop ? AppSpacing.xl : AppSpacing.md),
          child: const CloudBackupCard(),
        );
      },
    );
  }
}

class _CompactActionPillButton extends StatelessWidget {
  final String label;
  final bool isLoading;
  final VoidCallback? onTap;

  const _CompactActionPillButton({
    required this.label,
    required this.isLoading,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.colors;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: MouseRegion(
        cursor: onTap != null
            ? SystemMouseCursors.click
            : SystemMouseCursors.basic,
        child: Container(
          constraints: const BoxConstraints(
            minHeight: AppDimensions.searchToolbarHeight - 2,
          ),
          padding: AppEdgeInsets.h12v8,
          decoration: BoxDecoration(
            color: colors.surfaceSubtle,
            borderRadius: AppRadius.borderMd,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (isLoading) ...[
                const SizedBox(
                  width: AppIconSize.xsPlus,
                  height: AppIconSize.xsPlus,
                  child: CircularProgressIndicator(
                    strokeWidth: AppDimensions.spinnerStrokeWidth,
                  ),
                ),
                AppGaps.h4,
              ],
              Text(
                label,
                maxLines: 1,
                softWrap: false,
                style: context.textStyles.nav.copyWith(
                  fontWeight: FontWeight.w600,
                  color: theme.colorScheme.foreground,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
