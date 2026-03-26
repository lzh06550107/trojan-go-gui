class LogEntry {
  final DateTime timestamp;
  final LogLevel level;
  final String message;
  final String? source;

  const LogEntry({
    required this.timestamp,
    required this.level,
    required this.message,
    this.source,
  });

  factory LogEntry.fromJson(Map<String, dynamic> json) {
    return LogEntry(
      timestamp: DateTime.parse(json['timestamp'] as String),
      level: LogLevel.values.firstWhere(
        (l) => l.name == json['level'],
        orElse: () => LogLevel.info,
      ),
      message: json['message'] as String? ?? '',
      source: json['source'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'timestamp': timestamp.toIso8601String(),
      'level': level.name,
      'message': message,
      'source': source,
    };
  }

  String get formattedMessage {
    final time =
        '${timestamp.hour.toString().padLeft(2, '0')}:${timestamp.minute.toString().padLeft(2, '0')}:${timestamp.second.toString().padLeft(2, '0')}';
    return '[$time] [${level.name.toUpperCase()}] $message';
  }
}

enum LogLevel { debug, info, warning, error, fatal }

class LogService {
  static final LogService _instance = LogService._internal();
  factory LogService() => _instance;
  LogService._internal();

  final List<LogEntry> _logs = [];
  final int _maxLogs = 1000;

  List<LogEntry> get logs => List.unmodifiable(_logs);

  void add(LogLevel level, String message, {String? source}) {
    final entry = LogEntry(
      timestamp: DateTime.now(),
      level: level,
      message: message,
      source: source,
    );
    _logs.add(entry);
    if (_logs.length > _maxLogs) {
      _logs.removeAt(0);
    }
  }

  void debug(String message, {String? source}) {
    add(LogLevel.debug, message, source: source);
  }

  void info(String message, {String? source}) {
    add(LogLevel.info, message, source: source);
  }

  void warning(String message, {String? source}) {
    add(LogLevel.warning, message, source: source);
  }

  void error(String message, {String? source}) {
    add(LogLevel.error, message, source: source);
  }

  void fatal(String message, {String? source}) {
    add(LogLevel.fatal, message, source: source);
  }

  void clear() {
    _logs.clear();
  }

  List<LogEntry> filter({LogLevel? minLevel, String? keyword}) {
    return _logs.where((entry) {
      if (minLevel != null && entry.level.index < minLevel.index) {
        return false;
      }
      if (keyword != null &&
          keyword.isNotEmpty &&
          !entry.message.toLowerCase().contains(keyword.toLowerCase())) {
        return false;
      }
      return true;
    }).toList();
  }
}
