import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:hotkey_manager/hotkey_manager.dart';
import 'package:launch_at_startup/launch_at_startup.dart';
import 'package:tray_manager/tray_manager.dart';
import 'package:window_manager/window_manager.dart';

import '../config/app_config.dart';

enum DesktopTrayAction {
  showWindow('show_window'),
  openStudy('open_study'),
  exitApp('exit_app');

  final String key;
  const DesktopTrayAction(this.key);

  static DesktopTrayAction? fromKey(String? key) {
    for (final action in DesktopTrayAction.values) {
      if (action.key == key) return action;
    }
    return null;
  }
}

class DesktopWindowService with WindowListener, TrayListener {
  DesktopWindowService._();
  static final DesktopWindowService instance = DesktopWindowService._();

  static bool get isDesktop =>
      !kIsWeb && (Platform.isWindows || Platform.isLinux || Platform.isMacOS);

  bool minimizeToTrayOnClose = true;
  bool globalHotkeyEnabled = true;
  HotKey? _reviewHotKey;
  LaunchAtLogin? _launchAtLogin;
  VoidCallback? _onOpenStudy;
  bool _isInitialized = false;

  Future<void> init({VoidCallback? onOpenStudy, String? localeCode}) async {
    if (!isDesktop || _isInitialized) return;
    _onOpenStudy = onOpenStudy;

    // 1. Window Manager
    try {
      await windowManager.ensureInitialized();
      windowManager.addListener(this);
      await windowManager.setPreventClose(true);
    } catch (e) {
      debugPrint('[DesktopWindowService] windowManager init error: $e');
    }

    // 2. Launch at Startup
    try {
      _launchAtLogin?.dispose();
      _launchAtLogin = LaunchAtLogin.createWithIdAndDisplayName(
        AppConfig.displayAppName,
        AppConfig.displayAppName,
      );
      _launchAtLogin?.setProgram(Platform.resolvedExecutable, const []);
    } catch (e) {
      debugPrint('[DesktopWindowService] launchAtStartup setup error: $e');
    }

    // 3. Tray Manager
    try {
      trayManager.addListener(this);
      final iconPath = Platform.isWindows
          ? AppConfig.desktopIconWindows
          : AppConfig.desktopIconDefault;
      await trayManager.setIcon(iconPath);
      await updateTrayMenu(localeCode: localeCode);
    } catch (e) {
      debugPrint('[DesktopWindowService] trayManager init error: $e');
    }

    // 4. Hotkey Manager
    try {
      await hotKeyManager.unregisterAll();
      _reviewHotKey = HotKey(
        key: PhysicalKeyboardKey.space,
        modifiers: [
          Platform.isMacOS ? HotKeyModifier.meta : HotKeyModifier.control,
          HotKeyModifier.alt,
        ],
        scope: HotKeyScope.system,
      );
      if (globalHotkeyEnabled) {
        await _registerReviewHotKey();
      }
    } catch (e) {
      debugPrint('[DesktopWindowService] hotkeyManager init error: $e');
    }

    _isInitialized = true;
  }

  /// Updates system tray menu localized labels dynamically.
  Future<void> updateTrayMenu({
    String? openLabel,
    String? studyLabel,
    String? exitLabel,
    String? localeCode,
  }) async {
    if (!isDesktop) return;
    try {
      final l10n = AppConfig.getL10n(localeCode);

      final open = openLabel ?? l10n.trayOpenFlanki;
      final study = studyLabel ?? l10n.trayStudyNow;
      final exit = exitLabel ?? l10n.trayExit;

      final menu = Menu(
        items: [
          MenuItem(key: DesktopTrayAction.showWindow.key, label: open),
          MenuItem(key: DesktopTrayAction.openStudy.key, label: study),
          MenuItem.separator(),
          MenuItem(key: DesktopTrayAction.exitApp.key, label: exit),
        ],
      );
      await trayManager.setContextMenu(menu);
    } catch (e) {
      debugPrint('[DesktopWindowService] trayManager update error: $e');
    }
  }

  Future<void> showAndFocus() async {
    if (!isDesktop) return;
    try {
      final isMinimized = await windowManager.isMinimized();
      if (isMinimized) {
        await windowManager.restore();
      }
      await windowManager.show();
      await windowManager.focus();
    } catch (e) {
      debugPrint('[DesktopWindowService] showAndFocus error: $e');
    }
  }

  @override
  void onWindowClose() async {
    if (minimizeToTrayOnClose) {
      await windowManager.hide();
    } else {
      await destroy();
      exit(0);
    }
  }

  @override
  void onTrayIconMouseDown() async {
    await showAndFocus();
  }

  @override
  void onTrayIconRightMouseDown() async {
    await trayManager.popUpContextMenu();
  }

  @override
  void onTrayMenuItemClick(MenuItem menuItem) async {
    final action = DesktopTrayAction.fromKey(menuItem.key);
    switch (action) {
      case DesktopTrayAction.showWindow:
        await showAndFocus();
        break;
      case DesktopTrayAction.openStudy:
        await showAndFocus();
        _onOpenStudy?.call();
        break;
      case DesktopTrayAction.exitApp:
        await destroy();
        exit(0);
      case null:
        break;
    }
  }

  Future<void> _registerReviewHotKey() async {
    if (!isDesktop || _reviewHotKey == null) return;
    try {
      await hotKeyManager.register(
        _reviewHotKey!,
        keyDownHandler: (hotKey) async {
          await showAndFocus();
          _onOpenStudy?.call();
        },
      );
    } catch (e) {
      debugPrint('[DesktopWindowService] register hotkey error: $e');
    }
  }

  Future<void> setGlobalHotkeyEnabled(bool enabled) async {
    if (!isDesktop) return;
    globalHotkeyEnabled = enabled;
    try {
      if (enabled) {
        await _registerReviewHotKey();
      } else if (_reviewHotKey != null) {
        await hotKeyManager.unregister(_reviewHotKey!);
      }
    } catch (e) {
      debugPrint('[DesktopWindowService] setGlobalHotkeyEnabled error: $e');
    }
  }

  Future<bool> isAutoStartEnabled() async {
    if (!isDesktop) return false;
    try {
      return _launchAtLogin?.isEnabled ?? false;
    } catch (_) {
      return false;
    }
  }

  Future<void> setAutoStart(bool enabled) async {
    if (!isDesktop) return;
    try {
      if (enabled) {
        _launchAtLogin?.enable();
      } else {
        _launchAtLogin?.disable();
      }
    } catch (_) {}
  }

  Future<void> destroy() async {
    try {
      if (isDesktop) {
        await hotKeyManager.unregisterAll();
      }
      _launchAtLogin?.dispose();
      _launchAtLogin = null;
      trayManager.removeListener(this);
      windowManager.removeListener(this);
      await trayManager.destroy();
      await windowManager.destroy();
    } catch (_) {}
  }
}
