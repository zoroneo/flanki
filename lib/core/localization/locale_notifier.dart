import 'package:flutter/widgets.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../config/app_config.dart';

export '../extensions/l10n_extension.dart';

part 'locale_notifier.g.dart';

enum AppLanguage {
  english('en', 'English'),
  vietnamese('vi', 'Tiếng Việt');

  final String code;
  final String displayName;
  const AppLanguage(this.code, this.displayName);

  Locale get locale => Locale(code);

  static AppLanguage? fromCode(String? code) {
    if (code == null) return null;
    for (final lang in AppLanguage.values) {
      if (lang.code == code) return lang;
    }
    return null;
  }
}

@Riverpod(keepAlive: true, name: 'localeNotifierProvider')
class LocaleNotifier extends _$LocaleNotifier {
  final _storage = const FlutterSecureStorage();

  @override
  Locale? build() {
    _loadSavedLocale();
    return null; // Defaults to system locale until loaded
  }

  Future<void> _loadSavedLocale() async {
    try {
      final savedCode = await _storage.read(key: AppConfig.storageKeyUserLocale);
      if (savedCode != null && savedCode.isNotEmpty) {
        state = Locale(savedCode);
      }
    } catch (_) {
      // Keep null (system locale) on read error
    }
  }

  Future<void> setLocale(Locale? locale) async {
    state = locale;
    try {
      if (locale == null) {
        await _storage.delete(key: AppConfig.storageKeyUserLocale);
      } else {
        await _storage.write(
          key: AppConfig.storageKeyUserLocale,
          value: locale.languageCode,
        );
      }
    } catch (_) {}
  }
}
