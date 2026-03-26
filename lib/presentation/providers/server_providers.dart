import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../data/models/server_config.dart';
import 'repository_providers.dart';

final serverListProvider =
    StateNotifierProvider<ServerListNotifier, List<ServerConfig>>((ref) {
      return ServerListNotifier(ref);
    });

class ServerListNotifier extends StateNotifier<List<ServerConfig>> {
  final Ref _ref;

  ServerListNotifier(this._ref) : super([]) {
    _load();
  }

  void _load() {
    final repo = _ref.read(serverRepositoryProvider);
    state = repo.getAll();
  }

  Future<void> add(ServerConfig config) async {
    final id = const Uuid().v4();
    final newConfig = config.copyWith(id: id, createdAt: DateTime.now());
    await _ref.read(serverRepositoryProvider).save(newConfig);
    state = [...state, newConfig];
  }

  Future<void> update(ServerConfig config) async {
    await _ref.read(serverRepositoryProvider).save(config);
    state = [
      for (final c in state)
        if (c.id == config.id) config else c,
    ];
  }

  Future<void> delete(String id) async {
    await _ref.read(serverRepositoryProvider).delete(id);
    state = state.where((c) => c.id != id).toList();
  }

  ServerConfig? getById(String id) {
    return state.where((c) => c.id == id).firstOrNull;
  }
}
