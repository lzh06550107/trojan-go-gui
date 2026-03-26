import 'dart:io';

import '../models/server_config.dart';

class LatencyResult {
  final Duration? latency;
  final String? error;
  final DateTime testedAt;

  bool get isSuccess => latency != null;

  const LatencyResult({this.latency, this.error, required this.testedAt});

  factory LatencyResult.success(Duration latency) {
    return LatencyResult(latency: latency, testedAt: DateTime.now());
  }

  factory LatencyResult.failure(String error) {
    return LatencyResult(error: error, testedAt: DateTime.now());
  }

  String get displayText {
    if (isSuccess) {
      return '${latency!.inMilliseconds}ms';
    }
    return error ?? 'Timeout';
  }
}

class LatencyService {
  static Future<LatencyResult> testServer(ServerConfig config) async {
    final stopwatch = Stopwatch()..start();
    try {
      final socket = await Socket.connect(
        config.serverAddress,
        config.serverPort,
      ).timeout(const Duration(seconds: 5));
      stopwatch.stop();
      await socket.close();
      return LatencyResult.success(stopwatch.elapsed);
    } catch (e) {
      stopwatch.stop();
      return LatencyResult.failure(e.toString());
    }
  }

  static Future<Map<String, LatencyResult>> testAll(
    List<ServerConfig> configs,
  ) async {
    final results = <String, LatencyResult>{};
    await Future.wait(
      configs.map((config) async {
        results[config.id] = await testServer(config);
      }),
    );
    return results;
  }
}
