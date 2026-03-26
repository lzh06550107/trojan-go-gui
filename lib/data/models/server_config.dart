class ServerConfig {
  final String id;
  final String name;
  final String serverAddress;
  final int serverPort;
  final String password;
  final String transportType;
  final String wsPath;
  final int localPort;
  final bool enabled;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const ServerConfig({
    required this.id,
    required this.name,
    required this.serverAddress,
    required this.serverPort,
    required this.password,
    this.transportType = 'ws',
    this.wsPath = '',
    this.localPort = 1080,
    this.enabled = true,
    this.createdAt,
    this.updatedAt,
  });

  factory ServerConfig.empty() => const ServerConfig(
    id: '',
    name: '',
    serverAddress: '',
    serverPort: 443,
    password: '',
  );

  ServerConfig copyWith({
    String? id,
    String? name,
    String? serverAddress,
    int? serverPort,
    String? password,
    String? transportType,
    String? wsPath,
    int? localPort,
    bool? enabled,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return ServerConfig(
      id: id ?? this.id,
      name: name ?? this.name,
      serverAddress: serverAddress ?? this.serverAddress,
      serverPort: serverPort ?? this.serverPort,
      password: password ?? this.password,
      transportType: transportType ?? this.transportType,
      wsPath: wsPath ?? this.wsPath,
      localPort: localPort ?? this.localPort,
      enabled: enabled ?? this.enabled,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  factory ServerConfig.fromJson(Map<String, dynamic> json) {
    return ServerConfig(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      serverAddress: json['server_address'] as String? ?? '',
      serverPort: json['server_port'] as int? ?? 443,
      password: json['password'] as String? ?? '',
      transportType: json['transport_type'] as String? ?? 'ws',
      wsPath: json['ws_path'] as String? ?? '',
      localPort: json['local_port'] as int? ?? 1080,
      enabled: json['enabled'] as bool? ?? true,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'server_address': serverAddress,
      'server_port': serverPort,
      'password': password,
      'transport_type': transportType,
      'ws_path': wsPath,
      'local_port': localPort,
      'enabled': enabled,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ServerConfig &&
        other.id == id &&
        other.name == name &&
        other.serverAddress == serverAddress &&
        other.serverPort == serverPort &&
        other.password == password &&
        other.transportType == transportType &&
        other.wsPath == wsPath &&
        other.localPort == localPort &&
        other.enabled == enabled;
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    serverAddress,
    serverPort,
    password,
    transportType,
    wsPath,
    localPort,
    enabled,
  );

  @override
  String toString() {
    return 'ServerConfig(id: $id, name: $name, address: $serverAddress:$serverPort)';
  }
}
