import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:path/path.dart' as path;

/// 文件信息类
class FileInfo {
  final String name;
  final int sizeInBytes;

  FileInfo({
    required this.name,
    required this.sizeInBytes,
  });

  /// 获取格式化的文件大小
  String get formattedSize {
    if (sizeInBytes < 1024) {
      return '$sizeInBytes B';
    } else if (sizeInBytes < 1024 * 1024) {
      return '${(sizeInBytes / 1024).toStringAsFixed(2)} KB';
    } else if (sizeInBytes < 1024 * 1024 * 1024) {
      return '${(sizeInBytes / (1024 * 1024)).toStringAsFixed(2)} MB';
    } else {
      return '${(sizeInBytes / (1024 * 1024 * 1024)).toStringAsFixed(2)} GB';
    }
  }
}

/// 文件操作服务
class FileService {
  /// 选择日志文件
  /// 返回选中的文件，如果用户取消则返回null
  Future<File?> pickLogFile() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['log', 'xlog', 'txt'],
        dialogTitle: '选择日志文件',
      );

      if (result != null && result.files.single.path != null) {
        final file = File(result.files.single.path!);
        
        // 验证文件是否存在
        if (!await file.exists()) {
          throw Exception('文件不存在，请选择有效的文件');
        }
        
        return file;
      }

      return null;
    } catch (e) {
      if (e.toString().contains('文件不存在')) {
        rethrow;
      }
      throw Exception('文件选择失败，请重试');
    }
  }

  /// 读取文件内容
  /// 返回文件的文本内容
  Future<String> readFileContent(File file) async {
    try {
      if (!await file.exists()) {
        throw Exception('文件不存在，请检查文件路径');
      }

      // 检查文件大小
      final fileSize = await file.length();
      if (fileSize == 0) {
        throw Exception('文件为空，没有日志内容');
      }

      // 检查文件是否可读
      final content = await file.readAsString();
      return content;
    } catch (e) {
      if (e.toString().contains('文件不存在') || e.toString().contains('文件为空')) {
        rethrow;
      }
      // 处理权限错误
      if (e.toString().contains('Permission denied') || 
          e.toString().contains('Access is denied')) {
        throw Exception('文件读取失败，请检查文件权限');
      }
      throw Exception('文件读取失败，请确保文件格式正确');
    }
  }

  /// 保存日志文件
  /// 返回保存的文件路径，如果用户取消则返回null
  Future<String?> saveLogFile(String content, String defaultName) async {
    try {
      if (content.isEmpty) {
        throw Exception('没有内容可以导出');
      }

      final result = await FilePicker.platform.saveFile(
        dialogTitle: '保存日志文件',
        fileName: defaultName,
        type: FileType.custom,
        allowedExtensions: ['log'],
      );

      if (result != null) {
        final file = File(result);
        
        // 尝试写入文件
        await file.writeAsString(content);
        
        // 验证文件是否成功写入
        if (!await file.exists()) {
          throw Exception('文件保存失败，请检查存储空间');
        }
        
        return result;
      }

      return null;
    } catch (e) {
      if (e.toString().contains('没有内容可以导出') || 
          e.toString().contains('文件保存失败')) {
        rethrow;
      }
      // 处理权限错误
      if (e.toString().contains('Permission denied') || 
          e.toString().contains('Access is denied')) {
        throw Exception('导出失败，请检查存储权限');
      }
      throw Exception('导出失败，请重试');
    }
  }

  /// 获取文件信息
  FileInfo getFileInfo(File file) {
    final fileName = path.basename(file.path);
    final fileSize = file.lengthSync();

    return FileInfo(
      name: fileName,
      sizeInBytes: fileSize,
    );
  }
}
