import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/proxy_config.dart';
import '../../data/services/system_proxy_service.dart';

final proxyConfigProvider =
    StateNotifierProvider<ProxyConfigNotifier, ProxyConfig>((ref) {
      return ProxyConfigNotifier();
    });

class ProxyConfigNotifier extends StateNotifier<ProxyConfig> {
  ProxyConfigNotifier() : super(SystemProxyService.currentConfig);

  Future<void> setMode(ProxyMode mode) async {
    final newConfig = state.copyWith(mode: mode);

    if (mode == ProxyMode.pac) {
      final pacUrl = await SystemProxyService.generatePacFile(state.socksPort);
      state = newConfig.copyWith(pacUrl: pacUrl);
    } else {
      state = newConfig;
    }

    await SystemProxyService.setProxy(state);
  }

  Future<void> setSocksPort(int port) async {
    state = state.copyWith(socksPort: port);
    if (state.mode != ProxyMode.direct) {
      await SystemProxyService.setProxy(state);
    }
  }

  Future<void> disable() async {
    await SystemProxyService.clearProxy();
    state = const ProxyConfig();
  }
}
