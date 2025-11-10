import 'package:shared_preferences/shared_preferences.dart';

/// 本地存储服务
class StorageService {
  static const String _recentFilesKey = 'recent_files';
  static const int _maxRecentFiles = 5;

  /// 保存最近打开的文件路径
  Future<void> saveRecentFile(String filePath) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      List<String> recentFiles = await getRecentFiles();

      // 如果文件已存在，先移除
      recentFiles.remove(filePath);

      // 添加到列表开头
      recentFiles.insert(0, filePath);

      // 保持最多5个文件
      if (recentFiles.length > _maxRecentFiles) {
        recentFiles = recentFiles.sublist(0, _maxRecentFiles);
      }

      await prefs.setStringList(_recentFilesKey, recentFiles);
    } catch (e) {
      throw Exception('保存最近文件失败: $e');
    }
  }

  /// 获取最近打开的文件列表
  /// 返回最近5个文件路径
  Future<List<String>> getRecentFiles() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getStringList(_recentFilesKey) ?? [];
    } catch (e) {
      throw Exception('获取最近文件失败: $e');
    }
  }

  /// 清除最近文件记录
  Future<void> clearRecentFiles() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_recentFilesKey);
    } catch (e) {
      throw Exception('清除最近文件失败: $e');
    }
  }
}
