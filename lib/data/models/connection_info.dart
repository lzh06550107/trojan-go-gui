enum ConnectionStatus { disconnected, connecting, connected, error }

class ConnectionInfo {
  final ConnectionStatus status;
  final DateTime? connectedAt;
  final String? errorMessage;
  final int bytesUp;
  final int bytesDown;

  const ConnectionInfo({
    required this.status,
    this.connectedAt,
    this.errorMessage,
    this.bytesUp = 0,
    this.bytesDown = 0,
  });

  ConnectionInfo copyWith({
    ConnectionStatus? status,
    DateTime? connectedAt,
    String? errorMessage,
    int? bytesUp,
    int? bytesDown,
  }) {
    return ConnectionInfo(
      status: status ?? this.status,
      connectedAt: connectedAt ?? this.connectedAt,
      errorMessage: errorMessage ?? this.errorMessage,
      bytesUp: bytesUp ?? this.bytesUp,
      bytesDown: bytesDown ?? this.bytesDown,
    );
  }

  factory ConnectionInfo.disconnected() =>
      const ConnectionInfo(status: ConnectionStatus.disconnected);
}
