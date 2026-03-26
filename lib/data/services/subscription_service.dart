import 'dart:convert';

import '../models/server_config.dart';
import 'package:uuid/uuid.dart';

class SubscriptionService {
  static List<ServerConfig> parseTrojanUri(String uri) {
    final configs = <ServerConfig>[];

    if (uri.startsWith('trojan://') || uri.startsWith('trojan-go://')) {
      final config = _parseSingleUri(uri);
      if (config != null) configs.add(config);
    } else if (uri.startsWith('vmess://')) {
      final config = _parseVmessUri(uri);
      if (config != null) configs.add(config);
    }

    return configs;
  }

  static List<ServerConfig> parseSubscription(String content) {
    final configs = <ServerConfig>[];

    try {
      final decoded = utf8.decode(base64Decode(content.trim()));
      final lines = decoded.split('\n');

      for (final line in lines) {
        final trimmed = line.trim();
        if (trimmed.isEmpty) continue;

        if (trimmed.startsWith('trojan://') ||
            trimmed.startsWith('trojan-go://')) {
          final config = _parseSingleUri(trimmed);
          if (config != null) configs.add(config);
        }
      }
    } catch (_) {
      final lines = content.split('\n');
      for (final line in lines) {
        final trimmed = line.trim();
        if (trimmed.isEmpty) continue;
        if (trimmed.startsWith('trojan://') ||
            trimmed.startsWith('trojan-go://')) {
          final config = _parseSingleUri(trimmed);
          if (config != null) configs.add(config);
        }
      }
    }

    return configs;
  }

  static ServerConfig? _parseSingleUri(String uri) {
    try {
      final parsed = Uri.parse(uri);
      final password = parsed.userInfo;
      final host = parsed.host;
      final port = parsed.port;
      final name = Uri.decodeComponent(
        parsed.fragment.isNotEmpty ? parsed.fragment : host,
      );
      final params = parsed.queryParameters;

      return ServerConfig(
        id: const Uuid().v4(),
        name: name,
        serverAddress: host,
        serverPort: port > 0 ? port : 443,
        password: password,
        transportType: params['type'] == 'ws' ? 'ws' : 'tcp',
        wsPath: params['path'] ?? '',
      );
    } catch (_) {
      return null;
    }
  }

  static ServerConfig? _parseVmessUri(String uri) {
    try {
      final base64Str = uri.substring('vmess://'.length).trim();
      final decoded = utf8.decode(base64Decode(base64Str));
      final json = jsonDecode(decoded) as Map<String, dynamic>;

      final host = json['add'] as String? ?? '';
      final port = int.tryParse(json['port']?.toString() ?? '') ?? 443;
      final name = json['ps'] as String? ?? host;

      return ServerConfig(
        id: const Uuid().v4(),
        name: name,
        serverAddress: host,
        serverPort: port,
        password: json['id'] as String? ?? '',
        transportType: 'tcp',
      );
    } catch (_) {
      return null;
    }
  }
}
