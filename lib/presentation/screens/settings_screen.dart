import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/proxy_config.dart';
import '../../data/services/autostart_service.dart';
import '../providers/proxy_providers.dart';
import '../providers/repository_providers.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  bool _startWithSystem = false;
  bool _autoStartEnabled = false;
  String _logLevel = 'info';
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final settings = ref.read(settingsRepositoryProvider);
    final autoStart = await AutoStartService.isEnabled();

    if (mounted) {
      setState(() {
        _startWithSystem = settings.startWithSystem;
        _logLevel = settings.logLevel;
        _autoStartEnabled = autoStart;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final proxyConfig = ref.watch(proxyConfigProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              children: [
                _buildProxySection(proxyConfig),
                const Divider(),
                _buildStartupSection(),
                const Divider(),
                _buildLogSection(),
                const Divider(),
                _buildAboutSection(),
              ],
            ),
    );
  }

  Widget _buildProxySection(ProxyConfig config) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Text(
            'System Proxy',
            style: Theme.of(context).textTheme.titleSmall,
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: SegmentedButton<ProxyMode>(
            segments: const [
              ButtonSegment(
                value: ProxyMode.direct,
                label: Text('Direct'),
                icon: Icon(Icons.link_off),
              ),
              ButtonSegment(
                value: ProxyMode.global,
                label: Text('Global'),
                icon: Icon(Icons.language),
              ),
              ButtonSegment(
                value: ProxyMode.pac,
                label: Text('PAC'),
                icon: Icon(Icons.rule),
              ),
            ],
            selected: {config.mode},
            onSelectionChanged: (selected) {
              if (selected.isNotEmpty) {
                _setProxyMode(selected.first);
              }
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: Text(
            _getProxyModeDescription(config),
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
        if (config.mode == ProxyMode.global || config.mode == ProxyMode.pac)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                const Text('SOCKS Port: '),
                SizedBox(
                  width: 80,
                  child: TextField(
                    controller: TextEditingController(
                      text: config.socksPort.toString(),
                    ),
                    keyboardType: TextInputType.number,
                    onSubmitted: (v) {
                      final port = int.tryParse(v);
                      if (port != null && port > 0 && port <= 65535) {
                        ref
                            .read(proxyConfigProvider.notifier)
                            .setSocksPort(port);
                      }
                    },
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildStartupSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Text('Startup', style: Theme.of(context).textTheme.titleSmall),
        ),
        SwitchListTile(
          title: const Text('Auto-start on boot'),
          subtitle: const Text('Launch app when system starts'),
          value: _autoStartEnabled,
          onChanged: _toggleAutoStart,
        ),
        SwitchListTile(
          title: const Text('Auto-connect'),
          subtitle: const Text('Connect to last server on start'),
          value: _startWithSystem,
          onChanged: (value) {
            setState(() => _startWithSystem = value);
            ref.read(settingsRepositoryProvider).setStartWithSystem(value);
          },
        ),
      ],
    );
  }

  Widget _buildLogSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Text('Logging', style: Theme.of(context).textTheme.titleSmall),
        ),
        ListTile(
          title: const Text('Log level'),
          subtitle: Text(_logLevel.toUpperCase()),
          trailing: const Icon(Icons.chevron_right),
          onTap: _showLogLevelPicker,
        ),
      ],
    );
  }

  Widget _buildAboutSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Text('About', style: Theme.of(context).textTheme.titleSmall),
        ),
        ListTile(
          title: const Text('About'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () {
            showAboutDialog(
              context: context,
              applicationName: 'Trojan-go GUI',
              applicationVersion: '1.0.0',
              applicationLegalese: 'A Flutter desktop GUI for trojan-go',
            );
          },
        ),
      ],
    );
  }

  Future<void> _setProxyMode(ProxyMode mode) async {
    try {
      await ref.read(proxyConfigProvider.notifier).setMode(mode);
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Proxy mode: ${mode.name}')));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Failed to set proxy: $e')));
      }
    }
  }

  String _getProxyModeDescription(ProxyConfig config) {
    switch (config.mode) {
      case ProxyMode.direct:
        return 'No system proxy. Apps use their own settings.';
      case ProxyMode.global:
        return 'All traffic routes through SOCKS5 127.0.0.1:${config.socksPort}';
      case ProxyMode.pac:
        return 'Auto-configured: local addresses bypass proxy, others use SOCKS5';
    }
  }

  Future<void> _toggleAutoStart(bool value) async {
    try {
      await AutoStartService.setEnabled(value);
      setState(() => _autoStartEnabled = value);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(value ? 'Auto-start enabled' : 'Auto-start disabled'),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Failed to set auto-start: $e')));
      }
    }
  }

  void _showLogLevelPicker() {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: ['debug', 'info', 'warn', 'error', 'fatal']
              .map(
                (level) => ListTile(
                  title: Text(level.toUpperCase()),
                  trailing: _logLevel == level ? const Icon(Icons.check) : null,
                  onTap: () {
                    setState(() => _logLevel = level);
                    ref.read(settingsRepositoryProvider).setLogLevel(level);
                    Navigator.pop(context);
                  },
                ),
              )
              .toList(),
        ),
      ),
    );
  }
}
