import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/supabase_config.dart';
import '../../../core/database/data_change_bus.dart';
import '../../../core/database/database_service.dart';
import '../../../core/sync/supabase_sync_engine.dart';
import '../../../core/sync/sync_replicator.dart';
import '../models/sync_ui_state.dart';
import 'supabase_auth_notifier.dart';

export '../models/sync_ui_state.dart';

final syncEngineProvider = Provider<SupabaseSyncEngine>((ref) {
  return SupabaseSyncEngine();
});

final syncReplicatorProvider = Provider<SyncReplicator>((ref) {
  final engine = ref.read(syncEngineProvider);
  final replicator = SyncReplicator(engine: engine);
  ref.onDispose(() {
    replicator.dispose();
  });
  return replicator;
});

final syncStateNotifierProvider =
    NotifierProvider<SyncStateNotifier, SyncUiState>(SyncStateNotifier.new);

class SyncStateNotifier extends Notifier<SyncUiState> {
  late final SyncReplicator _replicator;

  @override
  SyncUiState build() {
    _replicator = ref.read(syncReplicatorProvider);

    _replicator.onStatusChanged = (status, result) {
      final now = status == SyncStatus.synced
          ? DateTime.now()
          : state.lastSyncedAt;
      state = state.copyWith(
        status: status,
        lastSyncedAt: now,
        errorMessage: result?.error,
        mediaUploadedCount:
            result?.mediaUploadedCount ?? state.mediaUploadedCount,
        mediaDownloadedCount:
            result?.mediaDownloadedCount ?? state.mediaDownloadedCount,
      );
      refreshPendingCount();
    };

    // When remote deltas (decks/cards/reviews) are pulled and applied, auto-refresh UI
    _replicator.onRemoteDeltasApplied = () {
      DataChangeBus.instance.notifyAll();
    };

    // Listen to Supabase auth state to automatically connect/disconnect Realtime channel
    ref.listen<SupabaseAuthState>(supabaseAuthNotifierProvider, (
      previous,
      next,
    ) {
      if (next.isAuthenticated && next.user != null) {
        final userChanged =
            previous?.user?.id != next.user!.id ||
            !(previous?.isAuthenticated ?? false);
        if (userChanged) {
          unawaited(_onUserAuthenticated(next.user!.id));
        }
      } else {
        _replicator.stopRealtime();
      }
    });

    final currentAuth = ref.read(supabaseAuthNotifierProvider);
    if (SupabaseConfig.isConfigured) {
      _replicator.start(userId: currentAuth.user?.id);
    }
    if (currentAuth.isAuthenticated && currentAuth.user != null) {
      unawaited(_onUserAuthenticated(currentAuth.user!.id));
    }

    refreshPendingCount();

    return const SyncUiState();
  }

  Future<void> _onUserAuthenticated(String userId) async {
    try {
      await DatabaseService.instance.ensureActiveUser(userId);
    } catch (_) {
      // DatabaseService may be uninitialized in isolated widget tests.
    }
    _replicator.startRealtime(userId);
    if (SupabaseConfig.isConfigured) {
      await _replicator.syncNow();
    }
  }

  Future<void> refreshPendingCount() async {
    try {
      final count = await DatabaseService.instance.getPendingOutboxCount();
      state = state.copyWith(pendingCount: count);
    } catch (_) {}
  }

  Future<SyncResult> syncNow() async {
    return _replicator.syncNow();
  }
}
