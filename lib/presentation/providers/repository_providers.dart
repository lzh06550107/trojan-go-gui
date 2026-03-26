import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../data/repositories/server_repository.dart';
import '../../data/repositories/settings_repository.dart';

final sharedPreferencesProvider = FutureProvider<SharedPreferences>((
  ref,
) async {
  return SharedPreferences.getInstance();
});

final serverRepositoryProvider = Provider<ServerRepository>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider).valueOrNull;
  if (prefs == null) throw Exception('SharedPreferences not initialized');
  return ServerRepository(prefs);
});

final settingsRepositoryProvider = Provider<SettingsRepository>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider).valueOrNull;
  if (prefs == null) throw Exception('SharedPreferences not initialized');
  return SettingsRepository(prefs);
});
