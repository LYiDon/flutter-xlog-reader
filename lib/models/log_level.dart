import 'package:flutter/material.dart';

/// 日志级别枚举
enum LogLevel {
  debug,   // 调试
  info,    // 信息
  warn,    // 警告
  error,   // 错误
  unknown  // 未知
}

/// 日志级别到颜色的映射
const Map<LogLevel, Color> levelColors = {
  LogLevel.debug: Colors.grey,
  LogLevel.info: Colors.blue,
  LogLevel.warn: Colors.orange,
  LogLevel.error: Colors.red,
  LogLevel.unknown: Colors.black,
};

/// 日志级别的中文显示名称
const Map<LogLevel, String> levelDisplayNames = {
  LogLevel.debug: '调试',
  LogLevel.info: '信息',
  LogLevel.warn: '警告',
  LogLevel.error: '错误',
  LogLevel.unknown: '未知',
};

/// LogLevel扩展方法
extension LogLevelExtension on LogLevel {
  /// 获取日志级别的颜色
  Color get color => levelColors[this] ?? Colors.black;
  
  /// 获取日志级别的中文显示名称
  String get displayName => levelDisplayNames[this] ?? '未知';
}
