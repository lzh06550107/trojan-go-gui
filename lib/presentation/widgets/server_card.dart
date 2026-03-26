import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/connection_info.dart';
import '../../data/models/server_config.dart';
import '../../data/services/latency_service.dart';
import '../providers/connection_providers.dart';

class ServerCard extends ConsumerStatefulWidget {
  final ServerConfig config;
  final VoidCallback? onTap;
  final VoidCallback? onConnect;
  final VoidCallback? onDisconnect;

  const ServerCard({
    super.key,
    required this.config,
    this.onTap,
    this.onConnect,
    this.onDisconnect,
  });

  @override
  ConsumerState<ServerCard> createState() => _ServerCardState();
}

class _ServerCardState extends ConsumerState<ServerCard> {
  LatencyResult? _latency;
  bool _isTesting = false;

  Future<void> _testLatency() async {
    setState(() => _isTesting = true);
    final result = await LatencyService.testServer(widget.config);
    if (mounted) {
      setState(() {
        _latency = result;
        _isTesting = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final connection = ref.watch(connectionProvider);
    final isConnected = connection.status == ConnectionStatus.connected;
    final isConnecting = connection.status == ConnectionStatus.connecting;

    Color statusColor;
    IconData statusIcon;
    String statusText;

    if (isConnected) {
      statusColor = Colors.green;
      statusIcon = Icons.check_circle;
      statusText = 'Connected';
    } else if (isConnecting) {
      statusColor = Colors.orange;
      statusIcon = Icons.sync;
      statusText = 'Connecting...';
    } else if (connection.status == ConnectionStatus.error) {
      statusColor = Colors.red;
      statusIcon = Icons.error;
      statusText = 'Error';
    } else {
      statusColor = Colors.grey;
      statusIcon = Icons.radio_button_unchecked;
      statusText = 'Disconnected';
    }

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: InkWell(
        onTap: widget.onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Icon(statusIcon, color: statusColor, size: 24),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            widget.config.name,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ),
                        _buildLatencyChip(context),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${widget.config.serverAddress}:${widget.config.serverPort}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      statusText,
                      style: TextStyle(fontSize: 12, color: statusColor),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                children: [
                  if (_isTesting)
                    const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  else
                    IconButton(
                      icon: const Icon(Icons.speed),
                      iconSize: 20,
                      onPressed: _testLatency,
                      tooltip: 'Test latency',
                    ),
                  if (isConnecting)
                    const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  else if (isConnected)
                    IconButton(
                      icon: const Icon(Icons.stop_circle_outlined),
                      color: Colors.red,
                      onPressed: widget.onDisconnect,
                    )
                  else
                    IconButton(
                      icon: const Icon(Icons.play_circle_outline),
                      color: Colors.green,
                      onPressed: widget.onConnect,
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLatencyChip(BuildContext context) {
    if (_latency == null) return const SizedBox.shrink();

    final isSuccess = _latency!.isSuccess;
    final color = isSuccess
        ? (_latency!.latency!.inMilliseconds < 200
              ? Colors.green
              : _latency!.latency!.inMilliseconds < 500
              ? Colors.orange
              : Colors.red)
        : Colors.red;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withAlpha(25),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withAlpha(76)),
      ),
      child: Text(
        _latency!.displayText,
        style: TextStyle(
          fontSize: 11,
          color: color,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}
