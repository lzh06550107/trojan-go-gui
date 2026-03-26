import 'package:shared_preferences/shared_preferences.dart';

class SettingsRepository {
  static const _logLevelKey = 'log_level';
  static const _startWithSystemKey = 'start_with_system';
  static const _activeServerIdKey = 'active_server_id';

  final SharedPreferences _prefs;

  SettingsRepository(this._prefs);

  String get logLevel => _prefs.getString(_logLevelKey) ?? 'info';

  Future<void> setLogLevel(String level) async {
    await _prefs.setString(_logLevelKey, level);
  }

  bool get startWithSystem => _prefs.getBool(_startWithSystemKey) ?? false;

  Future<void> setStartWithSystem(bool value) async {
    await _prefs.setBool(_startWithSystemKey, value);
  }

  String? get activeServerId => _prefs.getString(_activeServerIdKey);

  Future<void> setActiveServerId(String? id) async {
    if (id == null) {
      await _prefs.remove(_activeServerIdKey);
    } else {
      await _prefs.setString(_activeServerIdKey, id);
    }
  }
}
