import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart';

import 'package:flanki/core/theme/app_tokens.dart';
import 'package:flanki/features/sync/providers/auth_notifier.dart';
import 'package:flanki/features/sync/providers/supabase_auth_notifier.dart';
import 'package:flanki/features/sync/providers/sync_state_notifier.dart';
import 'package:flanki/features/sync/ui/supabase_auth_sheet.dart';

class SidebarSyncStatus extends ConsumerWidget {
  final AppLocalizations l10n;

  const SidebarSyncStatus({super.key, required this.l10n});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colors = context.colors;
    final cloudAuth = ref.watch(supabaseAuthNotifierProvider);
    final syncState = ref.watch(syncStateNotifierProvider);
    final ankiAuth = ref.watch(authNotifierProvider);

    final isCloudAuthed = cloudAuth.isAuthenticated;
    final isAnkiAuthed = ankiAuth.isAuthenticated;
    final isConnected =
        (isCloudAuthed && !syncState.isOffline) || isAnkiAuthed;

    final String title;
    if (syncState.isSyncing) {
      title = l10n.syncing;
    } else if (isCloudAuthed) {
      title = syncState.isOffline ? l10n.syncNoInternet : l10n.syncCompleted;
    } else if (isAnkiAuthed) {
      title = l10n.syncAnkiWeb;
    } else {
      title = l10n.accountAndSync;
    }

    final String subtitle;
    if (isCloudAuthed && syncState.pendingCount > 0) {
      subtitle = '${l10n.sync} (${syncState.pendingCount})';
    } else if (isCloudAuthed && syncState.lastSyncedAt != null) {
      final t = syncState.lastSyncedAt!;
      final hh = t.hour.toString().padLeft(2, '0');
      final mm = t.minute.toString().padLeft(2, '0');
      subtitle = l10n.syncedAt('$hh:$mm');
    } else if (isCloudAuthed || isAnkiAuthed) {
      subtitle = l10n.readyToSync;
    } else {
      subtitle = l10n.offlineMode;
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Divider(height: AppDimensions.hairline),
        Padding(
          padding: AppEdgeInsets.all12,
          child: Row(
            children: [
              Container(
                width: AppDimensions.statusDotSize,
                height: AppDimensions.statusDotSize,
                decoration: BoxDecoration(
                  color: isConnected
                      ? colors.success
                      : theme.colorScheme.mutedForeground,
                  shape: BoxShape.circle,
                ),
              ),
              AppGaps.h8,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.typography.xSmall.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.textStyles.captionMuted,
                    ),
                  ],
                ),
              ),
              AppGaps.h4,
              SizedBox(
                width: 36,
                height: 36,
                child: IconButton.ghost(
                  onPressed: syncState.isSyncing
                      ? null
                      : () {
                          if (isCloudAuthed) {
                            ref
                                .read(syncStateNotifierProvider.notifier)
                                .syncNow();
                          } else {
                            SupabaseAuthSheet.show(context);
                          }
                        },
                  icon: syncState.isSyncing
                      ? const SizedBox(
                          width: AppIconSize.sm,
                          height: AppIconSize.sm,
                          child: CircularProgressIndicator(
                            strokeWidth: AppDimensions.spinnerStrokeWidth,
                          ),
                        )
                      : const Icon(LucideIcons.refreshCw, size: 18),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
