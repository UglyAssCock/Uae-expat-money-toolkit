import 'package:material_ui/material_ui.dart';

import 'storage.dart';

/// Supported interface languages.
enum AppLanguage { en, ar }

/// Persistent application preferences. Changes notify listeners so the whole
/// app (theme, locale, text direction) rebuilds immediately.
class AppSettings extends ChangeNotifier {
  AppSettings(this._store) {
    _load();
  }

  final KeyValueStore _store;

  ThemeMode _themeMode = ThemeMode.system;
  AppLanguage _language = AppLanguage.en;
  bool _onboardingDone = false;
  bool _confirmExit = true;

  ThemeMode get themeMode => _themeMode;
  AppLanguage get language => _language;
  Locale get locale => Locale(_language.name);
  bool get isArabic => _language == AppLanguage.ar;
  bool get onboardingDone => _onboardingDone;
  bool get confirmExit => _confirmExit;

  void _load() {
    _themeMode = switch (_store.getString(StoreKeys.themeMode)) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
    _language = _store.getString(StoreKeys.locale) == 'ar'
        ? AppLanguage.ar
        : AppLanguage.en;
    _onboardingDone = _store.getBool(StoreKeys.onboardingDone) ?? false;
    _confirmExit = _store.getBool(StoreKeys.confirmExit) ?? true;
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    if (mode == _themeMode) return;
    _themeMode = mode;
    notifyListeners();
    await _store.setString(StoreKeys.themeMode, mode.name);
  }

  Future<void> setLanguage(AppLanguage language) async {
    if (language == _language) return;
    _language = language;
    notifyListeners();
    await _store.setString(StoreKeys.locale, language.name);
  }

  Future<void> completeOnboarding() async {
    _onboardingDone = true;
    notifyListeners();
    await _store.setBool(StoreKeys.onboardingDone, true);
  }

  /// Shows the tutorial again (used by "Replay tutorial").
  Future<void> replayOnboarding() async {
    _onboardingDone = false;
    notifyListeners();
    await _store.setBool(StoreKeys.onboardingDone, false);
  }

  Future<void> setConfirmExit(bool value) async {
    if (value == _confirmExit) return;
    _confirmExit = value;
    notifyListeners();
    await _store.setBool(StoreKeys.confirmExit, value);
  }

  /// Re-reads values after the underlying store was cleared.
  void reloadFromStore() {
    _load();
    notifyListeners();
  }
}
