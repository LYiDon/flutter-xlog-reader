import '../models/log_entry.dart';
import '../models/log_level.dart';

/// 日志解析服务
class LogParser {
  /// 每批处理的行数
  static const int _batchSize = 1000;

  /// 解析日志文件内容，返回日志条目列表
  /// 对于大文件（超过10000行），采用分批解析
  List<LogEntry> parseLogContent(String content, {Function(double)? onProgress}) {
    if (content.isEmpty) {
      return [];
    }

    final lines = content.split('\n');
    final List<LogEntry> entries = [];

    // 如果行数较少，直接解析
    if (lines.length <= 10000) {
      for (int i = 0; i < lines.length; i++) {
        final line = lines[i].trim();
        if (line.isEmpty) {
          continue; // 跳过空行
        }

        final entry = parseLine(line, i + 1);
        entries.add(entry);
      }
      onProgress?.call(1.0);
      return entries;
    }

    // 大文件分批解析
    return _parseLargeFile(lines, onProgress);
  }

  /// 分批解析大文件
  List<LogEntry> _parseLargeFile(List<String> lines, Function(double)? onProgress) {
    final List<LogEntry> entries = [];
    final totalLines = lines.length;
    int processedLines = 0;

    for (int batchStart = 0; batchStart < totalLines; batchStart += _batchSize) {
      final batchEnd = (batchStart + _batchSize < totalLines) 
          ? batchStart + _batchSize 
          : totalLines;

      // 处理当前批次
      for (int i = batchStart; i < batchEnd; i++) {
        final line = lines[i].trim();
        if (line.isEmpty) {
          continue; // 跳过空行
        }

        final entry = parseLine(line, i + 1);
        entries.add(entry);
      }

      processedLines = batchEnd;
      
      // 更新进度
      if (onProgress != null) {
        final progress = processedLines / totalLines;
        onProgress(progress);
      }
    }

    return entries;
  }

  /// 解析单行日志，提取时间戳、级别、标签、消息
  LogEntry parseLine(String line, int lineNumber) {
    final rawLine = line;

    // 提取时间戳
    final timestamp = extractTimestamp(line) ?? '';

    // 检测日志级别
    final level = detectLogLevel(line);

    // 提取标签
    final tag = extractTag(line) ?? '';

    // 提取消息内容
    String message = _extractMessage(line, timestamp, level, tag);

    return LogEntry(
      timestamp: timestamp,
      level: level,
      tag: tag,
      message: message.isNotEmpty ? message : line,
      rawLine: rawLine,
      lineNumber: lineNumber,
    );
  }

  /// 通过关键字识别日志级别
  LogLevel detectLogLevel(String line) {
    final upperLine = line.toUpperCase();

    // 检查常见的日志级别格式
    if (upperLine.contains('DEBUG') || 
        upperLine.contains(' D/') || 
        upperLine.contains('/D ') ||
        upperLine.contains('[D]')) {
      return LogLevel.debug;
    } else if (upperLine.contains('INFO') || 
               upperLine.contains(' I/') || 
               upperLine.contains('/I ') ||
               upperLine.contains('[I]')) {
      return LogLevel.info;
    } else if (upperLine.contains('WARN') || 
               upperLine.contains(' W/') || 
               upperLine.contains('/W ') ||
               upperLine.contains('[W]')) {
      return LogLevel.warn;
    } else if (upperLine.contains('ERROR') || 
               upperLine.contains(' E/') || 
               upperLine.contains('/E ') ||
               upperLine.contains('[E]')) {
      return LogLevel.error;
    }

    return LogLevel.unknown;
  }

  /// 提取时间戳
  /// 支持格式: YYYY-MM-DD HH:MM:SS.mmm 或 YYYY-MM-DD HH:MM:SS
  String? extractTimestamp(String line) {
    // 匹配常见的时间戳格式
    final timestampRegex = RegExp(
      r'(\d{4}-\d{2}-\d{2}\s+\d{2}:\d{2}:\d{2}[.,]\d{3}|\d{4}-\d{2}-\d{2}\s+\d{2}:\d{2}:\d{2})'
    );
    
    final match = timestampRegex.firstMatch(line);
    if (match != null) {
      return match.group(0);
    }

    return null;
  }

  /// 提取标签
  /// 支持格式: D/TagName, TagName:, [TagName]
  String? extractTag(String line) {
    // 尝试匹配 D/TagName 格式
    final androidStyleRegex = RegExp(r'[DIWEF]/(\w+)');
    var match = androidStyleRegex.firstMatch(line);
    if (match != null) {
      return match.group(1);
    }

    // 尝试匹配 TagName: 格式 (在时间戳和日志级别之后)
    final colonStyleRegex = RegExp(r'(?:DEBUG|INFO|WARN|ERROR)\s+(\w+):', caseSensitive: false);
    match = colonStyleRegex.firstMatch(line);
    if (match != null) {
      return match.group(1);
    }

    // 尝试匹配 [TagName] 格式
    final bracketStyleRegex = RegExp(r'\[(\w+)\]');
    match = bracketStyleRegex.firstMatch(line);
    if (match != null) {
      return match.group(1);
    }

    return null;
  }

  /// 提取消息内容（内部辅助方法）
  String _extractMessage(String line, String timestamp, LogLevel level, String tag) {
    String message = line;

    // 移除时间戳
    if (timestamp.isNotEmpty) {
      message = message.replaceFirst(timestamp, '').trim();
    }

    // 移除日志级别标记
    message = message.replaceAll(RegExp(r'[DIWEF]/\w+:?'), '').trim();
    message = message.replaceAll(RegExp(r'(DEBUG|INFO|WARN|ERROR):?', caseSensitive: false), '').trim();
    message = message.replaceAll(RegExp(r'\[[DIWEF]\]'), '').trim();

    // 移除标签
    if (tag.isNotEmpty) {
      message = message.replaceFirst(RegExp('$tag:?'), '').trim();
      message = message.replaceFirst(RegExp(r'\[$tag\]'), '').trim();
    }

    return message;
  }
}
