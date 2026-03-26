import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/server_config.dart';
import '../../data/services/subscription_service.dart';
import '../providers/server_providers.dart';

class SubscriptionImportScreen extends ConsumerStatefulWidget {
  const SubscriptionImportScreen({super.key});

  @override
  ConsumerState<SubscriptionImportScreen> createState() =>
      _SubscriptionImportScreenState();
}

class _SubscriptionImportScreenState
    extends ConsumerState<SubscriptionImportScreen> {
  final _controller = TextEditingController();
  List<ServerConfig> _parsed = [];
  bool _isParsing = false;
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _parseInput() {
    setState(() {
      _isParsing = true;
      _error = null;
      _parsed = [];
    });

    try {
      final input = _controller.text.trim();
      if (input.isEmpty) return;

      List<ServerConfig> result;
      if (input.startsWith('http://') || input.startsWith('https://')) {
        result = []; // URL fetch not implemented yet
        _error =
            'URL fetching not supported. Please paste the content directly.';
      } else {
        result = SubscriptionService.parseSubscription(input);
        if (result.isEmpty && input.contains('trojan://')) {
          result = SubscriptionService.parseTrojanUri(input);
        }
      }

      setState(() {
        _parsed = result;
        _isParsing = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isParsing = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Import from Subscription'),
        actions: [
          if (_parsed.isNotEmpty)
            TextButton.icon(
              onPressed: _importAll,
              icon: const Icon(Icons.download),
              label: Text('Import (${_parsed.length})'),
            ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _controller,
              maxLines: 6,
              decoration: InputDecoration(
                hintText: 'Paste subscription URL or trojan:// URIs...',
                border: const OutlineInputBorder(),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.paste),
                  onPressed: _pasteFromClipboard,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                ElevatedButton.icon(
                  onPressed: _isParsing ? null : _parseInput,
                  icon: _isParsing
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.search),
                  label: Text(_isParsing ? 'Parsing...' : 'Parse'),
                ),
                const SizedBox(width: 8),
                TextButton(
                  onPressed: () {
                    _controller.clear();
                    setState(() {
                      _parsed = [];
                      _error = null;
                    });
                  },
                  child: const Text('Clear'),
                ),
              ],
            ),
            if (_error != null) ...[
              const SizedBox(height: 8),
              Text(
                _error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
            const SizedBox(height: 16),
            Text(
              'Parsed Servers (${_parsed.length})',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Expanded(
              child: _parsed.isEmpty
                  ? const Center(child: Text('No servers parsed'))
                  : ListView.builder(
                      itemCount: _parsed.length,
                      itemBuilder: (context, index) {
                        final config = _parsed[index];
                        return ListTile(
                          leading: const Icon(Icons.dns),
                          title: Text(config.name),
                          subtitle: Text(
                            '${config.serverAddress}:${config.serverPort}',
                          ),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete_outline),
                            onPressed: () {
                              setState(() => _parsed.removeAt(index));
                            },
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pasteFromClipboard() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    if (data?.text != null) {
      _controller.text = data!.text!;
    }
  }

  Future<void> _importAll() async {
    final notifier = ref.read(serverListProvider.notifier);
    for (final config in _parsed) {
      await notifier.add(config);
    }
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Imported ${_parsed.length} servers')),
      );
      Navigator.pop(context);
    }
  }
}
