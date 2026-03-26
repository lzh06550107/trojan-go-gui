import 'dart:io';

import 'package:path/path.dart' as p;

class AutoStartService {
  static Future<bool> isEnabled() async {
    if (Platform.isLinux) {
      return await _isLinuxEnabled();
    } else if (Platform.isWindows) {
      return await _isWindowsEnabled();
    } else if (Platform.isMacOS) {
      return await _isMacOsEnabled();
    }
    return false;
  }

  static Future<void> setEnabled(bool enabled) async {
    if (Platform.isLinux) {
      await _setLinuxEnabled(enabled);
    } else if (Platform.isWindows) {
      await _setWindowsEnabled(enabled);
    } else if (Platform.isMacOS) {
      await _setMacOsEnabled(enabled);
    }
  }

  // Linux: Create .desktop file in ~/.config/autostart/
  static Future<bool> _isLinuxEnabled() async {
    final home = Platform.environment['HOME'];
    if (home == null) return false;
    final file = File(
      p.join(home, '.config', 'autostart', 'trojan-go-gui.desktop'),
    );
    return file.exists();
  }

  static Future<void> _setLinuxEnabled(bool enabled) async {
    final home = Platform.environment['HOME'];
    if (home == null) return;

    final dir = Directory(p.join(home, '.config', 'autostart'));
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }

    final file = File(p.join(dir.path, 'trojan-go-gui.desktop'));

    if (enabled) {
      final execPath = Platform.resolvedExecutable;
      final content =
          '''[Desktop Entry]
Type=Application
Name=Trojan-go GUI
Comment=Trojan-go proxy management GUI
Exec=$execPath
Hidden=false
NoDisplay=false
X-GNOME-Autostart-enabled=true
''';
      await file.writeAsString(content);
    } else {
      if (await file.exists()) {
        await file.delete();
      }
    }
  }

  // Windows: Use registry or startup folder
  static Future<bool> _isWindowsEnabled() async {
    final result = await Process.run('reg', [
      'query',
      'HKCU\\Software\\Microsoft\\Windows\\CurrentVersion\\Run',
      '/v',
      'TrojanGoGui',
    ]);
    return result.exitCode == 0;
  }

  static Future<void> _setWindowsEnabled(bool enabled) async {
    final execPath = Platform.resolvedExecutable;

    if (enabled) {
      await Process.run('reg', [
        'add',
        'HKCU\\Software\\Microsoft\\Windows\\CurrentVersion\\Run',
        '/v',
        'TrojanGoGui',
        '/t',
        'REG_SZ',
        '/d',
        '"$execPath"',
        '/f',
      ]);
    } else {
      await Process.run('reg', [
        'delete',
        'HKCU\\Software\\Microsoft\\Windows\\CurrentVersion\\Run',
        '/v',
        'TrojanGoGui',
        '/f',
      ]);
    }
  }

  // macOS: Use LaunchAgent plist
  static Future<bool> _isMacOsEnabled() async {
    final home = Platform.environment['HOME'];
    if (home == null) return false;
    final file = File(
      p.join(home, 'Library', 'LaunchAgents', 'com.trojan-go-gui.plist'),
    );
    return file.exists();
  }

  static Future<void> _setMacOsEnabled(bool enabled) async {
    final home = Platform.environment['HOME'];
    if (home == null) return;

    final dir = Directory(p.join(home, 'Library', 'LaunchAgents'));
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }

    final file = File(p.join(dir.path, 'com.trojan-go-gui.plist'));

    if (enabled) {
      final execPath = Platform.resolvedExecutable;
      final content =
          '''<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>Label</key>
    <string>com.trojan-go-gui</string>
    <key>ProgramArguments</key>
    <array>
        <string>$execPath</string>
    </array>
    <key>RunAtLoad</key>
    <true/>
</dict>
</plist>
''';
      await file.writeAsString(content);
    } else {
      if (await file.exists()) {
        await file.delete();
      }
    }
  }
}
