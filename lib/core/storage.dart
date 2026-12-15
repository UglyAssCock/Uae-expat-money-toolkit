import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Minimal key-value storage abstraction so business logic and tests do not
/// depend directly on a plugin.
abstract class KeyValueStore {
  String? getString(String key);
  bool? getBool(String key);
  Set<String> get keys;
  Future<void> setString(String key, String value);
  Future<void> setBool(String key, bool value);
  Future<void> remove(String key);
  Future<void> clear();

  Object? getJson(String key) {
    final raw = getString(key);
    if (raw == null || raw.isEmpty) return null;
    try {
      return jsonDecode(raw);
    } on FormatException {
      return null;
    }
  }

  Future<void> setJson(String key, Object? value) =>
      setString(key, jsonEncode(value));

  Future<void> removeWhere(bool Function(String key) test) async {
    for (final k in keys.where(test).toList()) {
      await remove(k);
    }
  }
}

class SharedPrefsStore extends KeyValueStore {
  SharedPrefsStore(this._prefs);
  final SharedPreferences _prefs;

  static Future<SharedPrefsStore> open() async =>
      SharedPrefsStore(await SharedPreferences.getInstance());

  @override
  String? getString(String key) => _prefs.getString(key);
  @override
  bool? getBool(String key) => _prefs.getBool(key);
  @override
  Set<String> get keys => _prefs.getKeys();
  @override
  Future<void> setString(String key, String value) =>
      _prefs.setString(key, value);
  @override
  Future<void> setBool(String key, bool value) => _prefs.setBool(key, value);
  @override
  Future<void> remove(String key) => _prefs.remove(key);
  @override
  Future<void> clear() => _prefs.clear();
}

/// In-memory implementation used by tests.
class MemoryStore extends KeyValueStore {
  final Map<String, Object> _data = {};

  @override
  String? getString(String key) => _data[key] as String?;
  @override
  bool? getBool(String key) => _data[key] as bool?;
  @override
  Set<String> get keys => _data.keys.toSet();
  @override
  Future<void> setString(String key, String value) async => _data[key] = value;
  @override
  Future<void> setBool(String key, bool value) async => _data[key] = value;
  @override
  Future<void> remove(String key) async => _data.remove(key);
  @override
  Future<void> clear() async => _data.clear();
}

/// Storage keys and prefixes, kept in one place so data-management actions
/// (clear saved results, reset planner, clear everything) stay consistent.
class StoreKeys {
  StoreKeys._();
  static const themeMode = 'settings.themeMode';
  static const locale = 'settings.locale';
  static const onboardingDone = 'settings.onboardingDone';
  static const confirmExit = 'settings.confirmExit';

  static const savedCalculations = 'data.savedCalculations';
  static const reminders = 'data.reminders';
  static const jobOffers = 'planner.jobOffers';

  /// Prefix for persisted planner / checklist form values.
  static const plannerPrefix = 'planner.';
  static const first30Prefix = 'planner.first30.';
}
