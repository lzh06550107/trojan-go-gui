import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/services/log_service.dart';
import '../providers/service_providers.dart';

class LogViewerScreen extends ConsumerStatefulWidget {
  const LogViewerScreen({super.key});

  @override
  ConsumerState<LogViewerScreen> createState() => _LogViewerScreenState();
}

class _LogViewerScreenState extends ConsumerState<LogViewerScreen> {
  final _searchController = TextEditingController();
  LogLevel _minLevel = LogLevel.debug;
  final _scrollController = ScrollController();

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final logService = ref.watch(logServiceProvider);
    final logs = logService.filter(
      minLevel: _minLevel,
      keyword: _searchController.text,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Logs'),
        actions: [
          IconButton(
            icon: const Icon(Icons.copy),
            onPressed: () => _copyLogs(logs),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline),
            onPressed: () {
              logService.clear();
              setState(() {});
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    decoration: const InputDecoration(
                      hintText: 'Search logs...',
                      prefixIcon: Icon(Icons.search),
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                const SizedBox(width: 8),
                DropdownButton<LogLevel>(
                  value: _minLevel,
                  items: LogLevel.values
                      .map(
                        (l) => DropdownMenuItem(
                          value: l,
                          child: Text(l.name.toUpperCase()),
                        ),
                      )
                      .toList(),
                  onChanged: (v) =>
                      setState(() => _minLevel = v ?? LogLevel.debug),
                ),
              ],
            ),
          ),
          Expanded(
            child: logs.isEmpty
                ? const Center(child: Text('No logs'))
                : ListView.builder(
                    controller: _scrollController,
                    itemCount: logs.length,
                    itemBuilder: (context, index) {
                      final entry = logs[index];
                      return _LogEntryTile(entry: entry);
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        mini: true,
        onPressed: () {
          _scrollController.animateTo(
            _scrollController.position.maxScrollExtent,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOut,
          );
        },
        child: const Icon(Icons.keyboard_arrow_down),
      ),
    );
  }

  void _copyLogs(List<LogEntry> logs) {
    final text = logs.map((e) => e.formattedMessage).join('\n');
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Logs copied to clipboard')));
  }
}

class _LogEntryTile extends StatelessWidget {
  final LogEntry entry;

  const _LogEntryTile({required this.entry});

  @override
  Widget build(BuildContext context) {
    final color = _getColor(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        border: Border(left: BorderSide(color: color, width: 3)),
      ),
      child: Text(
        entry.formattedMessage,
        style: TextStyle(fontFamily: 'monospace', fontSize: 12, color: color),
      ),
    );
  }

  Color _getColor(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    switch (entry.level) {
      case LogLevel.debug:
        return isDark ? Colors.grey : Colors.grey.shade700;
      case LogLevel.info:
        return isDark ? Colors.blue : Colors.blue.shade700;
      case LogLevel.warning:
        return isDark ? Colors.orange : Colors.orange.shade700;
      case LogLevel.error:
        return isDark ? Colors.red : Colors.red.shade700;
      case LogLevel.fatal:
        return Colors.red;
    }
  }
}
