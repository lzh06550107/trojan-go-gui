import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../data/models/connection_info.dart';
import '../../data/models/server_config.dart';
import '../../data/services/latency_service.dart';
import '../providers/connection_providers.dart';
import '../providers/server_providers.dart';
import '../widgets/server_card.dart';
import 'log_viewer_screen.dart';
import 'server_editor_screen.dart';
import 'subscription_import_screen.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final servers = ref.watch(serverListProvider);
    final connection = ref.watch(connectionProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Trojan-go GUI'),
        actions: [
          IconButton(
            icon: const Icon(Icons.article_outlined),
            onPressed: () => Navigator.of(
              context,
            ).push(MaterialPageRoute(builder: (_) => const LogViewerScreen())),
          ),
          PopupMenuButton<String>(
            onSelected: (v) => _handleMenuAction(context, ref, v),
            itemBuilder: (_) => [
              const PopupMenuItem(value: 'import', child: Text('Import JSON')),
              const PopupMenuItem(
                value: 'subscription',
                child: Text('Import subscription'),
              ),
              const PopupMenuItem(
                value: 'export',
                child: Text('Export servers'),
              ),
              const PopupMenuItem(
                value: 'test_all',
                child: Text('Test all latency'),
              ),
            ],
          ),
          if (connection.status == ConnectionStatus.connected)
            IconButton(
              icon: const Icon(Icons.link_off),
              onPressed: () =>
                  ref.read(connectionProvider.notifier).disconnect(),
            ),
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => context.go('/settings'),
          ),
        ],
      ),
      body: servers.isEmpty
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.dns_outlined,
                    size: 64,
                    color: Theme.of(context).colorScheme.outline,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No servers configured',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Tap + to add a server',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: servers.length,
              itemBuilder: (context, index) {
                final config = servers[index];
                return ServerCard(
                  config: config,
                  onTap: () => _openEditor(context, config),
                  onConnect: () =>
                      ref.read(connectionProvider.notifier).connect(config.id),
                  onDisconnect: () =>
                      ref.read(connectionProvider.notifier).disconnect(),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openEditor(context),
        child: const Icon(Icons.add),
      ),
    );
  }

  void _openEditor(BuildContext context, [ServerConfig? config]) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => ServerEditorScreen(config: config)),
    );
  }

  void _handleMenuAction(BuildContext context, WidgetRef ref, String action) {
    switch (action) {
      case 'import':
        _importServers(context, ref);
        break;
      case 'subscription':
        Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const SubscriptionImportScreen()),
        );
        break;
      case 'export':
        _exportServers(context, ref);
        break;
      case 'test_all':
        _testAllLatency(context, ref);
        break;
    }
  }

  Future<void> _importServers(BuildContext context, WidgetRef ref) async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['json'],
    );
    if (result == null || result.files.single.path == null) return;

    try {
      final file = File(result.files.single.path!);
      final content = await file.readAsString();
      final data = jsonDecode(content);

      if (data is List) {
        final notifier = ref.read(serverListProvider.notifier);
        for (final item in data) {
          if (item is Map<String, dynamic>) {
            await notifier.add(ServerConfig.fromJson(item));
          }
        }
        if (context.mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('Servers imported')));
        }
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Import failed: $e')));
      }
    }
  }

  Future<void> _exportServers(BuildContext context, WidgetRef ref) async {
    final servers = ref.read(serverListProvider);
    if (servers.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('No servers to export')));
      return;
    }

    final data = servers.map((s) => s.toJson()).toList();
    final content = jsonEncode(data);

    final result = await FilePicker.platform.saveFile(
      dialogTitle: 'Export servers',
      fileName: 'trojan_go_servers.json',
      type: FileType.custom,
      allowedExtensions: ['json'],
    );

    if (result != null) {
      try {
        await File(result).writeAsString(content);
        if (context.mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('Servers exported')));
        }
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('Export failed: $e')));
        }
      }
    }
  }

  Future<void> _testAllLatency(BuildContext context, WidgetRef ref) async {
    final servers = ref.read(serverListProvider);
    if (servers.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('No servers to test')));
      return;
    }

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Testing latency...')));

    final results = await LatencyService.testAll(servers);

    if (context.mounted) {
      final successCount = results.values.where((r) => r.isSuccess).length;
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Tested $successCount/${servers.length} servers'),
        ),
      );
    }
  }
}
