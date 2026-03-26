import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../models/server_config.dart';

class TrojanGoService {
  Process? _process;

  Future<String> get configDir async {
    final appDir = await getApplicationSupportDirectory();
    final dir = Directory(p.join(appDir.path, 'trojan-go-gui'));
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir.path;
  }

  Future<File> _writeConfigFile(ServerConfig config) async {
    final dir = await configDir;
    final file = File(p.join(dir, '${config.id}.json'));
    final configJson = _buildTrojanGoConfig(config);
    await file.writeAsString(jsonEncode(configJson));
    return file;
  }

  Map<String, dynamic> _buildTrojanGoConfig(ServerConfig config) {
    final websocketSettings = config.transportType == 'ws'
        ? {
            'enabled': true,
            'path': config.wsPath.isNotEmpty ? config.wsPath : '/ws',
          }
        : null;

    return {
      'run_type': 'client',
      'local_addr': '127.0.0.1',
      'local_port': config.localPort,
      'remote_addr': config.serverAddress,
      'remote_port': config.serverPort,
      'password': [config.password],
      'log_level': 1,
      if (websocketSettings != null) 'websocket': websocketSettings,
    };
  }

  Future<bool> start(ServerConfig config) async {
    if (_process != null) {
      await stop();
    }
    final configFile = await _writeConfigFile(config);
    final executable = await _findTrojanGoBinary();
    if (executable == null) {
      return false;
    }
    try {
      _process = await Process.start(executable, ['-config', configFile.path]);
      unawaited(_process!.exitCode.then((_) => _process = null));
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> stop() async {
    if (_process != null) {
      _process!.kill(ProcessSignal.sigterm);
      _process = null;
    }
  }

  bool get isRunning => _process != null;

  Future<String?> _findTrojanGoBinary() async {
    final candidates = [
      '/usr/bin/trojan-go',
      '/usr/local/bin/trojan-go',
      'trojan-go',
    ];
    for (final path in candidates) {
      if (await File(path).exists() || path == 'trojan-go') {
        return path;
      }
    }
    return null;
  }

  void dispose() {
    stop();
  }
}

void unawaited(Future<void> future) {}
