import 'log_level.dart';

/// 日志条目模型
class LogEntry {
  /// 时间戳
  final String timestamp;
  
  /// 日志级别
  final LogLevel level;
  
  /// 标签
  final String tag;
  
  /// 消息内容
  final String message;
  
  /// 原始行内容
  final String rawLine;
  
  /// 行号
  final int lineNumber;

  LogEntry({
    required this.timestamp,
    required this.level,
    required this.tag,
    required this.message,
    required this.rawLine,
    required this.lineNumber,
  });

  /// 从原始日志行解析创建LogEntry
  factory LogEntry.fromRawLine(String line, int lineNumber) {
    // 保存原始行
    final rawLine = line;
    
    // 提取时间戳 (格式: YYYY-MM-DD HH:MM:SS.mmm 或类似格式)
    String timestamp = '';
    final timestampRegex = RegExp(
      r'(\d{4}-\d{2}-\d{2}\s+\d{2}:\d{2}:\d{2}[.,]\d{3}|\d{4}-\d{2}-\d{2}\s+\d{2}:\d{2}:\d{2})'
    );
    final timestampMatch = timestampRegex.firstMatch(line);
    if (timestampMatch != null) {
      timestamp = timestampMatch.group(0) ?? '';
    }
    
    // 检测日志级别
    LogLevel level = LogLevel.unknown;
    if (line.contains('DEBUG') || line.contains('D/') || line.contains('/D ')) {
      level = LogLevel.debug;
    } else if (line.contains('INFO') || line.contains('I/') || line.contains('/I ')) {
      level = LogLevel.info;
    } else if (line.contains('WARN') || line.contains('W/') || line.contains('/W ')) {
      level = LogLevel.warn;
    } else if (line.contains('ERROR') || line.contains('E/') || line.contains('/E ')) {
      level = LogLevel.error;
    }
    
    // 提取标签 (通常在日志级别之后，冒号之前)
    String tag = '';
    final tagRegex = RegExp(r'[DIWEF]/(\w+)|/([DIWEF])\s+(\w+)|(\w+):');
    final tagMatch = tagRegex.firstMatch(line);
    if (tagMatch != null) {
      tag = tagMatch.group(1) ?? tagMatch.group(3) ?? tagMatch.group(4) ?? '';
    }
    
    // 提取消息内容 (移除时间戳、级别、标签后的剩余部分)
    String message = line;
    if (timestamp.isNotEmpty) {
      message = message.replaceFirst(timestamp, '').trim();
    }
    // 移除日志级别标记
    message = message.replaceAll(RegExp(r'[DIWEF]/\w+:?'), '').trim();
    message = message.replaceAll(RegExp(r'(DEBUG|INFO|WARN|ERROR):?'), '').trim();
    // 移除标签
    if (tag.isNotEmpty) {
      message = message.replaceFirst(RegExp('$tag:?'), '').trim();
    }
    
    return LogEntry(
      timestamp: timestamp,
      level: level,
      tag: tag,
      message: message.isNotEmpty ? message : line,
      rawLine: rawLine,
      lineNumber: lineNumber,
    );
  }

  /// 复制并修改部分字段
  LogEntry copyWith({
    String? timestamp,
    LogLevel? level,
    String? tag,
    String? message,
    String? rawLine,
    int? lineNumber,
  }) {
    return LogEntry(
      timestamp: timestamp ?? this.timestamp,
      level: level ?? this.level,
      tag: tag ?? this.tag,
      message: message ?? this.message,
      rawLine: rawLine ?? this.rawLine,
      lineNumber: lineNumber ?? this.lineNumber,
    );
  }

  @override
  String toString() {
    return 'LogEntry(lineNumber: $lineNumber, timestamp: $timestamp, level: $level, tag: $tag, message: $message)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is LogEntry &&
        other.timestamp == timestamp &&
        other.level == level &&
        other.tag == tag &&
        other.message == message &&
        other.rawLine == rawLine &&
        other.lineNumber == lineNumber;
  }

  @override
  int get hashCode {
    return Object.hash(
      timestamp,
      level,
      tag,
      message,
      rawLine,
      lineNumber,
    );
  }
}
