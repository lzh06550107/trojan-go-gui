import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/connection_info.dart';
import '../../data/models/proxy_config.dart';
import '../../data/services/system_proxy_service.dart';
import 'proxy_providers.dart';
import 'repository_providers.dart';
import 'server_providers.dart';
import 'service_providers.dart';

final connectionProvider =
    StateNotifierProvider<ConnectionNotifier, ConnectionInfo>((ref) {
      return ConnectionNotifier(ref);
    });

class ConnectionNotifier extends StateNotifier<ConnectionInfo> {
  final Ref _ref;

  ConnectionNotifier(this._ref) : super(ConnectionInfo.disconnected());

  Future<void> connect(String serverId) async {
    final serverList = _ref.read(serverListProvider);
    final config = serverList.where((c) => c.id == serverId).firstOrNull;
    final logService = _ref.read(logServiceProvider);

    if (config == null) {
      logService.error('Server not found: $serverId');
      state = const ConnectionInfo(
        status: ConnectionStatus.error,
        errorMessage: 'Server not found',
      );
      return;
    }

    logService.info('Connecting to ${config.name}...');
    state = const ConnectionInfo(status: ConnectionStatus.connecting);

    final service = _ref.read(trojanGoServiceProvider);
    final success = await service.start(config);

    if (success) {
      logService.info('Connected to ${config.name}');

      final proxyConfig = _ref.read(proxyConfigProvider);
      if (proxyConfig.mode != ProxyMode.direct) {
        final updatedConfig = proxyConfig.copyWith(socksPort: config.localPort);
        await SystemProxyService.setProxy(updatedConfig);
        logService.info('System proxy set to ${updatedConfig.modeName} mode');
      }

      state = ConnectionInfo(
        status: ConnectionStatus.connected,
        connectedAt: DateTime.now(),
      );
      await _ref.read(settingsRepositoryProvider).setActiveServerId(serverId);
    } else {
      logService.error('Failed to start trojan-go for ${config.name}');
      state = const ConnectionInfo(
        status: ConnectionStatus.error,
        errorMessage: 'Failed to start trojan-go',
      );
    }
  }

  Future<void> disconnect() async {
    final logService = _ref.read(logServiceProvider);
    logService.info('Disconnecting...');

    final proxyConfig = _ref.read(proxyConfigProvider);
    if (proxyConfig.mode != ProxyMode.direct) {
      await SystemProxyService.clearProxy();
      logService.info('System proxy cleared');
    }

    final service = _ref.read(trojanGoServiceProvider);
    await service.stop();
    state = ConnectionInfo.disconnected();
    logService.info('Disconnected');
    await _ref.read(settingsRepositoryProvider).setActiveServerId(null);
  }
}
