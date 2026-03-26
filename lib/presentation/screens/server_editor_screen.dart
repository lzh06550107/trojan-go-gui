import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/server_config.dart';
import '../providers/server_providers.dart';

class ServerEditorScreen extends ConsumerStatefulWidget {
  final ServerConfig? config;

  const ServerEditorScreen({super.key, this.config});

  @override
  ConsumerState<ServerEditorScreen> createState() => _ServerEditorScreenState();
}

class _ServerEditorScreenState extends ConsumerState<ServerEditorScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _addressController;
  late final TextEditingController _portController;
  late final TextEditingController _passwordController;
  late final TextEditingController _localPortController;
  late final TextEditingController _wsPathController;
  String _transportType = 'ws';
  bool _obscurePassword = true;

  bool get isEditing => widget.config != null;

  @override
  void initState() {
    super.initState();
    final config = widget.config;
    _nameController = TextEditingController(text: config?.name ?? '');
    _addressController = TextEditingController(
      text: config?.serverAddress ?? '',
    );
    _portController = TextEditingController(
      text: config?.serverPort.toString() ?? '443',
    );
    _passwordController = TextEditingController(text: config?.password ?? '');
    _localPortController = TextEditingController(
      text: config?.localPort.toString() ?? '1080',
    );
    _wsPathController = TextEditingController(text: config?.wsPath ?? '/ws');
    _transportType = config?.transportType ?? 'ws';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _addressController.dispose();
    _portController.dispose();
    _passwordController.dispose();
    _localPortController.dispose();
    _wsPathController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Server' : 'Add Server'),
        actions: [
          TextButton.icon(
            onPressed: _save,
            icon: const Icon(Icons.save),
            label: const Text('Save'),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Name',
                hintText: 'My Server',
                border: OutlineInputBorder(),
              ),
              validator: (v) =>
                  v == null || v.isEmpty ? 'Name is required' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _addressController,
              decoration: const InputDecoration(
                labelText: 'Server Address',
                hintText: 'example.com',
                border: OutlineInputBorder(),
              ),
              validator: (v) =>
                  v == null || v.isEmpty ? 'Address is required' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _portController,
              decoration: const InputDecoration(
                labelText: 'Server Port',
                hintText: '443',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
              validator: (v) {
                if (v == null || v.isEmpty) return 'Port is required';
                final port = int.tryParse(v);
                if (port == null || port < 1 || port > 65535) {
                  return 'Invalid port';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _passwordController,
              obscureText: _obscurePassword,
              decoration: InputDecoration(
                labelText: 'Password',
                border: const OutlineInputBorder(),
                suffixIcon: IconButton(
                  icon: Icon(
                    _obscurePassword ? Icons.visibility_off : Icons.visibility,
                  ),
                  onPressed: () =>
                      setState(() => _obscurePassword = !_obscurePassword),
                ),
              ),
              validator: (v) =>
                  v == null || v.isEmpty ? 'Password is required' : null,
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              initialValue: _transportType,
              decoration: const InputDecoration(
                labelText: 'Transport',
                border: OutlineInputBorder(),
              ),
              items: const [
                DropdownMenuItem(value: 'ws', child: Text('WebSocket')),
                DropdownMenuItem(value: 'tcp', child: Text('TCP')),
              ],
              onChanged: (v) => setState(() => _transportType = v ?? 'ws'),
            ),
            if (_transportType == 'ws') ...[
              const SizedBox(height: 16),
              TextFormField(
                controller: _wsPathController,
                decoration: const InputDecoration(
                  labelText: 'WebSocket Path',
                  hintText: '/ws',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
            const SizedBox(height: 16),
            TextFormField(
              controller: _localPortController,
              decoration: const InputDecoration(
                labelText: 'Local Port (SOCKS5)',
                hintText: '1080',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
              validator: (v) {
                if (v == null || v.isEmpty) return 'Port is required';
                final port = int.tryParse(v);
                if (port == null || port < 1 || port > 65535) {
                  return 'Invalid port';
                }
                return null;
              },
            ),
          ],
        ),
      ),
    );
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;

    final config = (widget.config ?? ServerConfig.empty()).copyWith(
      name: _nameController.text.trim(),
      serverAddress: _addressController.text.trim(),
      serverPort: int.parse(_portController.text),
      password: _passwordController.text,
      transportType: _transportType,
      wsPath: _wsPathController.text.trim(),
      localPort: int.parse(_localPortController.text),
    );

    final notifier = ref.read(serverListProvider.notifier);
    if (isEditing) {
      notifier.update(config);
    } else {
      notifier.add(config);
    }

    Navigator.of(context).pop();
  }
}
