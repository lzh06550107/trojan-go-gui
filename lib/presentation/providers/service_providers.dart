import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/services/log_service.dart';
import '../../data/services/tray_service.dart';
import '../../data/services/trojan_go_service.dart';

final trojanGoServiceProvider = Provider<TrojanGoService>((ref) {
  final service = TrojanGoService();
  ref.onDispose(service.dispose);
  return service;
});

final logServiceProvider = Provider<LogService>((ref) {
  return LogService();
});

final trayServiceProvider = Provider<TrayService>((ref) {
  return TrayService();
});
