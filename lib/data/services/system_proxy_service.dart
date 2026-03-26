import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../models/proxy_config.dart';

class SystemProxyService {
  static ProxyConfig _currentConfig = const ProxyConfig();

  static ProxyConfig get currentConfig => _currentConfig;

  static Future<void> setProxy(ProxyConfig config) async {
    await clearProxy();

    switch (config.mode) {
      case ProxyMode.direct:
        break;
      case ProxyMode.global:
        await _setGlobalProxy(config);
        break;
      case ProxyMode.pac:
        await _setPacProxy(config);
        break;
    }

    _currentConfig = config;
  }

  static Future<void> clearProxy() async {
    if (Platform.isLinux) {
      await _clearLinuxProxy();
    } else if (Platform.isWindows) {
      await _clearWindowsProxy();
    } else if (Platform.isMacOS) {
      await _clearMacOsProxy();
    }
  }

  // Linux: Use gsettings for GNOME or set environment
  static Future<void> _setGlobalProxy(ProxyConfig config) async {
    if (Platform.isLinux) {
      await _setLinuxGlobalProxy(config);
    } else if (Platform.isWindows) {
      await _setWindowsGlobalProxy(config);
    } else if (Platform.isMacOS) {
      await _setMacOsGlobalProxy(config);
    }
  }

  static Future<void> _setPacProxy(ProxyConfig config) async {
    if (config.pacUrl == null) return;

    if (Platform.isLinux) {
      await _setLinuxPacProxy(config);
    } else if (Platform.isWindows) {
      await _setWindowsPacProxy(config);
    } else if (Platform.isMacOS) {
      await _setMacOsPacProxy(config);
    }
  }

  // Linux implementations
  static Future<void> _setLinuxGlobalProxy(ProxyConfig config) async {
    try {
      await Process.run('gsettings', [
        'set',
        'org.gnome.system.proxy',
        'mode',
        "'manual'",
      ]);
      await Process.run('gsettings', [
        'set',
        'org.gnome.system.proxy.socks',
        'host',
        "'127.0.0.1'",
      ]);
      await Process.run('gsettings', [
        'set',
        'org.gnome.system.proxy.socks',
        'port',
        '${config.socksPort}',
      ]);
    } catch (_) {
      // gsettings not available, fall back to environment
    }
  }

  static Future<void> _setLinuxPacProxy(ProxyConfig config) async {
    if (config.pacUrl == null) return;

    try {
      await Process.run('gsettings', [
        'set',
        'org.gnome.system.proxy',
        'mode',
        "'auto'",
      ]);
      await Process.run('gsettings', [
        'set',
        'org.gnome.system.proxy',
        'autoconfig-url',
        "'${config.pacUrl}'",
      ]);
    } catch (_) {}
  }

  static Future<void> _clearLinuxProxy() async {
    try {
      await Process.run('gsettings', [
        'set',
        'org.gnome.system.proxy',
        'mode',
        "'none'",
      ]);
    } catch (_) {}
  }

  // Windows implementations
  static Future<void> _setWindowsGlobalProxy(ProxyConfig config) async {
    final proxyServer = 'socks=127.0.0.1:${config.socksPort}';

    await Process.run('reg', [
      'add',
      'HKCU\\Software\\Microsoft\\Windows\\CurrentVersion\\Internet Settings',
      '/v',
      'ProxyEnable',
      '/t',
      'REG_DWORD',
      '/d',
      '1',
      '/f',
    ]);
    await Process.run('reg', [
      'add',
      'HKCU\\Software\\Microsoft\\Windows\\CurrentVersion\\Internet Settings',
      '/v',
      'ProxyServer',
      '/t',
      'REG_SZ',
      '/d',
      proxyServer,
      '/f',
    ]);
  }

  static Future<void> _setWindowsPacProxy(ProxyConfig config) async {
    if (config.pacUrl == null) return;

    await Process.run('reg', [
      'add',
      'HKCU\\Software\\Microsoft\\Windows\\CurrentVersion\\Internet Settings',
      '/v',
      'ProxyEnable',
      '/t',
      'REG_DWORD',
      '/d',
      '0',
      '/f',
    ]);
    await Process.run('reg', [
      'add',
      'HKCU\\Software\\Microsoft\\Windows\\CurrentVersion\\Internet Settings',
      '/v',
      'AutoConfigURL',
      '/t',
      'REG_SZ',
      '/d',
      config.pacUrl!,
      '/f',
    ]);
  }

  static Future<void> _clearWindowsProxy() async {
    await Process.run('reg', [
      'add',
      'HKCU\\Software\\Microsoft\\Windows\\CurrentVersion\\Internet Settings',
      '/v',
      'ProxyEnable',
      '/t',
      'REG_DWORD',
      '/d',
      '0',
      '/f',
    ]);
    await Process.run('reg', [
      'delete',
      'HKCU\\Software\\Microsoft\\Windows\\CurrentVersion\\Internet Settings',
      '/v',
      'ProxyServer',
      '/f',
    ], runInShell: true).catchError((_) => ProcessResult(0, 0, '', ''));
    await Process.run('reg', [
      'delete',
      'HKCU\\Software\\Microsoft\\Windows\\CurrentVersion\\Internet Settings',
      '/v',
      'AutoConfigURL',
      '/f',
    ], runInShell: true).catchError((_) => ProcessResult(0, 0, '', ''));
  }

  // macOS implementations
  static Future<String> _getMacOsNetworkService() async {
    final result = await Process.run('networksetup', [
      '-listallnetworkservices',
    ]);
    final lines = result.stdout.toString().split('\n');
    for (final line in lines) {
      if (line.contains('Wi-Fi') || line.contains('Ethernet')) {
        return line.trim();
      }
    }
    return 'Wi-Fi';
  }

  static Future<void> _setMacOsGlobalProxy(ProxyConfig config) async {
    final service = await _getMacOsNetworkService();

    await Process.run('networksetup', [
      '-setsocksfirewallproxy',
      service,
      '127.0.0.1',
      '${config.socksPort}',
    ]);
    await Process.run('networksetup', [
      '-setsocksfirewallproxystate',
      service,
      'on',
    ]);
  }

  static Future<void> _setMacOsPacProxy(ProxyConfig config) async {
    if (config.pacUrl == null) return;

    final service = await _getMacOsNetworkService();

    await Process.run('networksetup', [
      '-setautoproxyurl',
      service,
      config.pacUrl!,
    ]);
    await Process.run('networksetup', ['-setautoproxystate', service, 'on']);
  }

  static Future<void> _clearMacOsProxy() async {
    final service = await _getMacOsNetworkService();

    await Process.run('networksetup', [
      '-setsocksfirewallproxystate',
      service,
      'off',
    ]);
    await Process.run('networksetup', ['-setautoproxystate', service, 'off']);
  }

  // PAC file generation
  static Future<String> generatePacFile(int socksPort) async {
    final appDir = await getApplicationSupportDirectory();
    final pacDir = Directory(p.join(appDir.path, 'trojan-go-gui'));
    if (!await pacDir.exists()) {
      await pacDir.create(recursive: true);
    }

    final pacFile = File(p.join(pacDir.path, 'proxy.pac'));

    final pacContent =
        '''
function FindProxyForURL(url, host) {
  // Direct access for local addresses
  if (
    isInNet(host, "10.0.0.0", "255.0.0.0") ||
    isInNet(host, "172.16.0.0", "255.240.0.0") ||
    isInNet(host, "192.168.0.0", "255.255.0.0") ||
    isInNet(host, "127.0.0.0", "255.0.0.0") ||
    host == "localhost"
  ) {
    return "DIRECT";
  }

  // Proxy everything else
  return "SOCKS5 127.0.0.1:$socksPort; SOCKS 127.0.0.1:$socksPort; DIRECT";
}
''';

    await pacFile.writeAsString(pacContent);
    return 'file://${pacFile.path}';
  }
}
