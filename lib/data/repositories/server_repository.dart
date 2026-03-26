import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/server_config.dart';

class ServerRepository {
  static const _key = 'server_configs';

  final SharedPreferences _prefs;

  ServerRepository(this._prefs);

  List<ServerConfig> getAll() {
    final json = _prefs.getString(_key);
    if (json == null || json.isEmpty) return [];
    final list = jsonDecode(json) as List<dynamic>;
    return list
        .map((e) => ServerConfig.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  ServerConfig? getById(String id) {
    return getAll().where((c) => c.id == id).firstOrNull;
  }

  Future<void> save(ServerConfig config) async {
    final configs = getAll();
    final index = configs.indexWhere((c) => c.id == config.id);
    final updated = config.copyWith(updatedAt: DateTime.now());
    if (index >= 0) {
      configs[index] = updated;
    } else {
      configs.add(updated.copyWith(createdAt: DateTime.now()));
    }
    await _prefs.setString(
      _key,
      jsonEncode(configs.map((c) => c.toJson()).toList()),
    );
  }

  Future<void> delete(String id) async {
    final configs = getAll();
    configs.removeWhere((c) => c.id == id);
    await _prefs.setString(
      _key,
      jsonEncode(configs.map((c) => c.toJson()).toList()),
    );
  }
}
