import 'dart:async';
import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../database/data_change_bus.dart';
import '../database/database_service.dart';
import '../services/desktop_window_service.dart';
import '../models/settings_state.dart';
import 'app_config.dart';
import 'supabase_config.dart';

export '../models/settings_state.dart';

part 'settings_notifier.g.dart';

@Riverpod(keepAlive: true, name: 'studySettingsProvider')
class StudySettingsNotifier extends _$StudySettingsNotifier {
  final _storage = const FlutterSecureStorage();
  StreamSubscription<DataScope>? _dataChangeSub;

  @override
  StudySettings build() {
    _dataChangeSub?.cancel();
    _dataChangeSub = DataChangeBus.instance.stream.listen((scope) {
      if (scope == DataScope.settings || scope == DataScope.all) {
        unawaited(_applySyncedSettingsFromDb());
      }
    });
    ref.onDispose(() {
      _dataChangeSub?.cancel();
    });
    _loadPreferences();
    return const StudySettings();
  }

  Future<void> _enqueueSettingsSync(StudySettings settings) async {
    try {
      final hlcStr = DatabaseService.instance.advanceHlc().pack();
      final syncMap = <String, dynamic>{
        'fsrsEnabled': settings.fsrsEnabled,
        'desiredRetention': settings.desiredRetention,
        'newCardsPerDay': settings.newCardsPerDay,
        'maxReviewsPerDay': settings.maxReviewsPerDay,
        'reminderEnabled': settings.reminderEnabled,
        'reminderHour': settings.reminderHour,
        'reminderMinute': settings.reminderMinute,
        'streakSaverEnabled': settings.streakSaverEnabled,
        'fsrsCustomParameters': settings.fsrsCustomParameters,
      };
      await DatabaseService.instance.setSyncCursor(
        SupabaseConfig.metaKeyUserSettingsJson,
        jsonEncode(syncMap),
      );
      await DatabaseService.instance.setSyncCursor(
        SupabaseConfig.metaKeyUserSettingsHlc,
        hlcStr,
      );
      await DatabaseService.instance.enqueueOutbox(
        entityType: SupabaseConfig.entityUserSettings,
        entityId: 'default',
        operation: SupabaseConfig.opUpsert,
        payload: {'settings_json': syncMap},
        hlc: hlcStr,
      );
    } catch (_) {
      // Ignore when DatabaseService is uninitialized (e.g. isolated widget tests)
    }
  }

  Future<void> _applySyncedSettingsFromDb() async {
    try {
      final raw = await DatabaseService.instance.getSyncCursor(
        SupabaseConfig.metaKeyUserSettingsJson,
      );
      if (raw == null || raw.isEmpty) return;
      final map = jsonDecode(raw);
      if (map is! Map<String, dynamic>) return;

      final synced = StudySettings.fromJson({
        ...state.toJson(),
        ...map,
        'minimizeToTrayOnClose': state.minimizeToTrayOnClose,
        'launchAtStartup': state.launchAtStartup,
      });
      await _persistToSecureStorage(synced);
      if (ref.mounted) {
        state = synced;
      }
    } catch (_) {}
  }

  Future<void> _persistToSecureStorage(StudySettings settings) async {
    try {
      await _storage.write(
        key: AppConfig.storageKeyFsrsEnabled,
        value: settings.fsrsEnabled ? 'true' : 'false',
      );
      await _storage.write(
        key: AppConfig.storageKeyDesiredRetention,
        value: settings.desiredRetention.toStringAsFixed(2),
      );
      await _storage.write(
        key: AppConfig.storageKeyNewCardsPerDay,
        value: settings.newCardsPerDay.toString(),
      );
      await _storage.write(
        key: AppConfig.storageKeyMaxReviewsPerDay,
        value: settings.maxReviewsPerDay.toString(),
      );
      await _storage.write(
        key: AppConfig.storageKeyReminderEnabled,
        value: settings.reminderEnabled ? 'true' : 'false',
      );
      await _storage.write(
        key: AppConfig.storageKeyReminderHour,
        value: settings.reminderHour.toString(),
      );
      await _storage.write(
        key: AppConfig.storageKeyReminderMinute,
        value: settings.reminderMinute.toString(),
      );
      await _storage.write(
        key: AppConfig.storageKeyStreakSaverEnabled,
        value: settings.streakSaverEnabled ? 'true' : 'false',
      );
      await _storage.write(
        key: AppConfig.storageKeyMinimizeToTray,
        value: settings.minimizeToTrayOnClose ? 'true' : 'false',
      );
      await _storage.write(
        key: AppConfig.storageKeyLaunchAtStartup,
        value: settings.launchAtStartup ? 'true' : 'false',
      );
      if (settings.fsrsCustomParameters != null) {
        await _storage.write(
          key: AppConfig.storageKeyFsrsCustomWeights,
          value: jsonEncode(settings.fsrsCustomParameters),
        );
      } else {
        await _storage.delete(key: AppConfig.storageKeyFsrsCustomWeights);
      }
    } catch (_) {}
  }

  Future<void> _loadPreferences() async {
    try {
      final fsrsVal = await _storage.read(key: AppConfig.storageKeyFsrsEnabled);
      final retVal = await _storage.read(
        key: AppConfig.storageKeyDesiredRetention,
      );
      final newCardsVal = await _storage.read(
        key: AppConfig.storageKeyNewCardsPerDay,
      );
      final maxReviewsVal = await _storage.read(
        key: AppConfig.storageKeyMaxReviewsPerDay,
      );
      final remEnabledVal = await _storage.read(
        key: AppConfig.storageKeyReminderEnabled,
      );
      final remHourVal = await _storage.read(
        key: AppConfig.storageKeyReminderHour,
      );
      final remMinVal = await _storage.read(
        key: AppConfig.storageKeyReminderMinute,
      );
      final streakSaverVal = await _storage.read(
        key: AppConfig.storageKeyStreakSaverEnabled,
      );
      final minTrayVal = await _storage.read(
        key: AppConfig.storageKeyMinimizeToTray,
      );
      final launchStartupVal = await _storage.read(
        key: AppConfig.storageKeyLaunchAtStartup,
      );
      final hotkeyVal = await _storage.read(
        key: AppConfig.storageKeyGlobalHotkeyEnabled,
      );
      final weightsVal = await _storage.read(
        key: AppConfig.storageKeyFsrsCustomWeights,
      );

      List<double>? customWeights;
      if (weightsVal != null && weightsVal.isNotEmpty) {
        try {
          final decoded = jsonDecode(weightsVal) as List;
          customWeights = decoded.map((e) => (e as num).toDouble()).toList();
        } catch (_) {}
      }

      final minTray = minTrayVal != null ? minTrayVal == 'true' : true;
      final launchStartup = launchStartupVal != null
          ? launchStartupVal == 'true'
          : false;
      final globalHotkey = hotkeyVal != null ? hotkeyVal == 'true' : true;

      state = StudySettings(
        fsrsEnabled: fsrsVal != null ? fsrsVal == 'true' : true,
        desiredRetention: retVal != null
            ? (double.tryParse(retVal) ?? AppConfig.defaultDesiredRetention)
            : AppConfig.defaultDesiredRetention,
        newCardsPerDay: newCardsVal != null
            ? (int.tryParse(newCardsVal) ?? AppConfig.defaultNewCardsPerDay)
            : AppConfig.defaultNewCardsPerDay,
        maxReviewsPerDay: maxReviewsVal != null
            ? (int.tryParse(maxReviewsVal) ?? AppConfig.defaultReviewsPerDay)
            : AppConfig.defaultReviewsPerDay,
        reminderEnabled: remEnabledVal != null ? remEnabledVal == 'true' : true,
        reminderHour: remHourVal != null
            ? (int.tryParse(remHourVal) ?? AppConfig.defaultReminderHour)
            : AppConfig.defaultReminderHour,
        reminderMinute: remMinVal != null
            ? (int.tryParse(remMinVal) ?? AppConfig.defaultReminderMinute)
            : AppConfig.defaultReminderMinute,
        streakSaverEnabled: streakSaverVal != null
            ? streakSaverVal == 'true'
            : true,
        minimizeToTrayOnClose: minTray,
        launchAtStartup: launchStartup,
        fsrsCustomParameters: customWeights,
      );

      DesktopWindowService.instance.minimizeToTrayOnClose = minTray;
      await DesktopWindowService.instance.setAutoStart(launchStartup);
      await DesktopWindowService.instance.setGlobalHotkeyEnabled(globalHotkey);
    } catch (_) {}
  }

  Future<void> toggleFsrs(bool enabled) async {
    state = state.copyWith(fsrsEnabled: enabled);
    try {
      await _storage.write(
        key: AppConfig.storageKeyFsrsEnabled,
        value: enabled ? 'true' : 'false',
      );
    } catch (_) {}
    await _enqueueSettingsSync(state);
  }

  Future<void> setDesiredRetention(double retention) async {
    final clamped = retention.clamp(
      AppConfig.minDesiredRetention,
      AppConfig.maxDesiredRetention,
    );
    state = state.copyWith(desiredRetention: clamped);
    try {
      await _storage.write(
        key: AppConfig.storageKeyDesiredRetention,
        value: clamped.toStringAsFixed(2),
      );
    } catch (_) {}
    await _enqueueSettingsSync(state);
  }

  Future<void> setNewCardsPerDay(int count) async {
    final clamped = count.clamp(
      AppConfig.minNewCardsPerDay,
      AppConfig.maxNewCardsPerDay,
    );
    state = state.copyWith(newCardsPerDay: clamped);
    try {
      await _storage.write(
        key: AppConfig.storageKeyNewCardsPerDay,
        value: clamped.toString(),
      );
    } catch (_) {}
    await _enqueueSettingsSync(state);
  }

  Future<void> setMaxReviewsPerDay(int count) async {
    final clamped = count.clamp(
      AppConfig.minReviewsPerDay,
      AppConfig.maxReviewsPerDay,
    );
    state = state.copyWith(maxReviewsPerDay: clamped);
    try {
      await _storage.write(
        key: AppConfig.storageKeyMaxReviewsPerDay,
        value: clamped.toString(),
      );
    } catch (_) {}
    await _enqueueSettingsSync(state);
  }

  Future<void> toggleReminder(bool enabled) async {
    state = state.copyWith(reminderEnabled: enabled);
    try {
      await _storage.write(
        key: AppConfig.storageKeyReminderEnabled,
        value: enabled ? 'true' : 'false',
      );
    } catch (_) {}
    await _enqueueSettingsSync(state);
  }

  Future<void> setReminderTime(int hour, int minute) async {
    state = state.copyWith(reminderHour: hour, reminderMinute: minute);
    try {
      await _storage.write(
        key: AppConfig.storageKeyReminderHour,
        value: hour.toString(),
      );
      await _storage.write(
        key: AppConfig.storageKeyReminderMinute,
        value: minute.toString(),
      );
    } catch (_) {}
    await _enqueueSettingsSync(state);
  }

  Future<void> toggleStreakSaver(bool enabled) async {
    state = state.copyWith(streakSaverEnabled: enabled);
    try {
      await _storage.write(
        key: AppConfig.storageKeyStreakSaverEnabled,
        value: enabled ? 'true' : 'false',
      );
    } catch (_) {}
    await _enqueueSettingsSync(state);
  }

  Future<void> toggleMinimizeToTray(bool enabled) async {
    state = state.copyWith(minimizeToTrayOnClose: enabled);
    DesktopWindowService.instance.minimizeToTrayOnClose = enabled;
    try {
      await _storage.write(
        key: AppConfig.storageKeyMinimizeToTray,
        value: enabled ? 'true' : 'false',
      );
    } catch (_) {}
  }

  Future<void> toggleLaunchAtStartup(bool enabled) async {
    state = state.copyWith(launchAtStartup: enabled);
    await DesktopWindowService.instance.setAutoStart(enabled);
    try {
      await _storage.write(
        key: AppConfig.storageKeyLaunchAtStartup,
        value: enabled ? 'true' : 'false',
      );
    } catch (_) {}
  }

  Future<void> toggleGlobalHotkey(bool enabled) async {
    await DesktopWindowService.instance.setGlobalHotkeyEnabled(enabled);
    try {
      await _storage.write(
        key: AppConfig.storageKeyGlobalHotkeyEnabled,
        value: enabled ? 'true' : 'false',
      );
    } catch (_) {}
  }

  Future<void> updateSettings(StudySettings settings) async {
    state = settings;
    DesktopWindowService.instance.minimizeToTrayOnClose =
        settings.minimizeToTrayOnClose;
    await DesktopWindowService.instance.setAutoStart(settings.launchAtStartup);
    await _persistToSecureStorage(settings);
    await _enqueueSettingsSync(settings);
  }

  Future<void> saveFsrsCustomParameters(List<double> weights) async {
    state = state.copyWith(fsrsCustomParameters: weights);
    try {
      await _storage.write(
        key: AppConfig.storageKeyFsrsCustomWeights,
        value: jsonEncode(weights),
      );
    } catch (_) {}
    await _enqueueSettingsSync(state);
  }

  Future<void> resetFsrsParameters() async {
    state = state.copyWith(fsrsCustomParameters: null);
    try {
      await _storage.delete(key: AppConfig.storageKeyFsrsCustomWeights);
    } catch (_) {}
    await _enqueueSettingsSync(state);
  }
}

@Riverpod(keepAlive: true, name: 'fsrsEnabledProvider')
class FsrsEnabledNotifier extends _$FsrsEnabledNotifier {
  @override
  bool build() {
    return ref.watch(studySettingsProvider).fsrsEnabled;
  }

  Future<void> toggle(bool enabled) async {
    await ref.read(studySettingsProvider.notifier).toggleFsrs(enabled);
  }
}
