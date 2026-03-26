enum ProxyMode { direct, global, pac }

class ProxyConfig {
  final ProxyMode mode;
  final int socksPort;
  final int httpPort;
  final String? pacUrl;

  const ProxyConfig({
    this.mode = ProxyMode.direct,
    this.socksPort = 1080,
    this.httpPort = 8080,
    this.pacUrl,
  });

  ProxyConfig copyWith({
    ProxyMode? mode,
    int? socksPort,
    int? httpPort,
    String? pacUrl,
  }) {
    return ProxyConfig(
      mode: mode ?? this.mode,
      socksPort: socksPort ?? this.socksPort,
      httpPort: httpPort ?? this.httpPort,
      pacUrl: pacUrl ?? this.pacUrl,
    );
  }

  String get modeName {
    switch (mode) {
      case ProxyMode.direct:
        return 'Direct';
      case ProxyMode.global:
        return 'Global';
      case ProxyMode.pac:
        return 'PAC';
    }
  }
}
