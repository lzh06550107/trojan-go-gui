import 'package:flutter/material.dart';
import 'package:tray_manager/tray_manager.dart';
import 'package:window_manager/window_manager.dart';

class TrayService with TrayListener {
  static final TrayService _instance = TrayService._internal();
  factory TrayService() => _instance;
  TrayService._internal();

  VoidCallback? onShowWindow;
  VoidCallback? onConnect;
  VoidCallback? onDisconnect;
  bool get isConnected => false;

  Future<void> init() async {
    await trayManager.setIcon('assets/icons/tray.png');
    await trayManager.setToolTip('Trojan-go GUI');
    await _updateMenu();
    trayManager.addListener(this);
  }

  Future<void> _updateMenu() async {
    final menu = Menu(
      items: [
        MenuItem(key: 'show', label: '显示主窗口'),
        MenuItem.separator(),
        MenuItem(key: 'connect', label: '连接'),
        MenuItem(key: 'disconnect', label: '断开连接'),
        MenuItem.separator(),
        MenuItem(key: 'quit', label: '退出'),
      ],
    );
    await trayManager.setContextMenu(menu);
  }

  Future<void> updateConnectionStatus(bool connected) async {
    final iconPath = connected
        ? 'assets/icons/tray_connected.png'
        : 'assets/icons/tray.png';
    await trayManager.setIcon(iconPath);
  }

  @override
  void onTrayMenuItemClick(MenuItem menuItem) {
    switch (menuItem.key) {
      case 'show':
        onShowWindow?.call();
        break;
      case 'connect':
        onConnect?.call();
        break;
      case 'disconnect':
        onDisconnect?.call();
        break;
      case 'quit':
        _quit();
        break;
    }
  }

  @override
  void onTrayIconRightMouseDown() {
    trayManager.popUpContextMenu();
  }

  @override
  void onTrayIconMouseDown() {
    onShowWindow?.call();
  }

  Future<void> _quit() async {
    await trayManager.destroy();
    await windowManager.destroy();
  }

  void dispose() {
    trayManager.removeListener(this);
  }
}
