import 'dart:io';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/log_entry.dart';
import '../models/log_level.dart';
import '../services/file_service.dart';
import '../services/log_parser.dart';
import '../services/storage_service.dart';

/// 日志查看器视图模型
class LogViewerViewModel extends ChangeNotifier {
  // 依赖注入
  final FileService _fileService;
  final LogParser _logParser;
  final StorageService _storageService;

  // 状态变量
  File? _currentFile;
  List<LogEntry> _allLogs = [];
  List<LogEntry> _filteredLogs = [];
  Set<int> _selectedIndices = {};
  bool _isLoading = false;
  String? _errorMessage;
  double _loadingProgress = 0.0;

  // 过滤条件变量
  LogLevel? _filterLevel;
  String? _filterTag;
  String _searchKeyword = '';
  bool _caseSensitive = false;

  // 搜索防抖定时器
  Timer? _searchDebounce;

  LogViewerViewModel({
    required FileService fileService,
    required LogParser logParser,
    required StorageService storageService,
  })  : _fileService = fileService,
        _logParser = logParser,
        _storageService = storageService;

  // Getters
  File? get currentFile => _currentFile;
  List<LogEntry> get allLogs => _allLogs;
  List<LogEntry> get filteredLogs => _filteredLogs;
  Set<int> get selectedIndices => _selectedIndices;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  double get loadingProgress => _loadingProgress;
  LogLevel? get filterLevel => _filterLevel;
  String? get filterTag => _filterTag;
  String get searchKeyword => _searchKeyword;
  bool get caseSensitive => _caseSensitive;

  /// 是否处于选择模式
  bool get isSelectionMode => _selectedIndices.isNotEmpty;

  /// 选中的日志数量
  int get selectedCount => _selectedIndices.length;

  @override
  void dispose() {
    _searchDebounce?.cancel();
    super.dispose();
  }

  /// 加载日志文件
  Future<void> loadLogFile(File file) async {
    _isLoading = true;
    _errorMessage = null;
    _loadingProgress = 0.0;
    notifyListeners();

    try {
      // 读取文件内容
      final content = await _fileService.readFileContent(file);

      // 检查文件是否为空（双重检查）
      if (content.isEmpty) {
        _errorMessage = '文件为空，没有日志内容';
        _isLoading = false;
        _loadingProgress = 0.0;
        notifyListeners();
        return;
      }

      // 解析日志内容，带进度回调
      _allLogs = _logParser.parseLogContent(content, onProgress: (progress) {
        _loadingProgress = progress;
        notifyListeners();
      });

      // 检查解析结果
      if (_allLogs.isEmpty) {
        _errorMessage = '文件解析失败，未找到有效的日志内容';
        _isLoading = false;
        _loadingProgress = 0.0;
        notifyListeners();
        return;
      }

      _currentFile = file;

      // 保存到最近文件列表
      try {
        await _storageService.saveRecentFile(file.path);
      } catch (e) {
        // 保存最近文件失败不影响主流程，只记录错误
        print('保存最近文件失败: $e');
      }

      // 清除之前的选择和过滤
      _selectedIndices.clear();
      _filterLevel = null;
      _filterTag = null;
      _searchKeyword = '';

      // 应用过滤（初始时显示所有日志）
      applyFilters();

      _isLoading = false;
      _loadingProgress = 0.0;
      notifyListeners();
    } catch (e) {
      // 提取错误消息
      String errorMsg = e.toString();
      if (errorMsg.startsWith('Exception: ')) {
        errorMsg = errorMsg.substring(11);
      }
      _errorMessage = errorMsg;
      _isLoading = false;
      _loadingProgress = 0.0;
      _allLogs = [];
      _filteredLogs = [];
      notifyListeners();
    }
  }

  /// 应用过滤条件
  void applyFilters() {
    _filteredLogs = _allLogs.where((log) {
      // 日志级别过滤
      if (_filterLevel != null && log.level != _filterLevel) {
        return false;
      }

      // 标签过滤
      if (_filterTag != null && _filterTag!.isNotEmpty) {
        if (_caseSensitive) {
          if (!log.tag.contains(_filterTag!)) {
            return false;
          }
        } else {
          if (!log.tag.toLowerCase().contains(_filterTag!.toLowerCase())) {
            return false;
          }
        }
      }

      // 搜索关键词过滤
      if (_searchKeyword.isNotEmpty) {
        final searchIn = '${log.message} ${log.tag}';
        if (_caseSensitive) {
          if (!searchIn.contains(_searchKeyword)) {
            return false;
          }
        } else {
          if (!searchIn.toLowerCase().contains(_searchKeyword.toLowerCase())) {
            return false;
          }
        }
      }

      return true;
    }).toList();

    notifyListeners();
  }

  /// 设置日志级别过滤
  void setLogLevelFilter(LogLevel? level) {
    _filterLevel = level;
    applyFilters();
  }

  /// 设置标签过滤
  void setTagFilter(String? tag) {
    _filterTag = tag;
    applyFilters();
  }

  /// 设置搜索关键词（带防抖）
  void setSearchKeyword(String keyword) {
    _searchKeyword = keyword;

    // 取消之前的定时器
    _searchDebounce?.cancel();

    // 设置新的防抖定时器（延迟300ms）
    _searchDebounce = Timer(const Duration(milliseconds: 300), () {
      applyFilters();
    });
  }

  /// 设置大小写敏感
  void setCaseSensitive(bool sensitive) {
    _caseSensitive = sensitive;
    applyFilters();
  }

  /// 清除所有过滤条件
  void clearFilters() {
    _filterLevel = null;
    _filterTag = null;
    _searchKeyword = '';
    applyFilters();
  }

  /// 切换单条日志的选中状态
  void toggleSelection(int index) {
    if (_selectedIndices.contains(index)) {
      _selectedIndices.remove(index);
    } else {
      _selectedIndices.add(index);
    }
    notifyListeners();
  }

  /// 全选
  void selectAll() {
    _selectedIndices = Set.from(
      List.generate(_filteredLogs.length, (index) => index),
    );
    notifyListeners();
  }

  /// 清除选择
  void clearSelection() {
    _selectedIndices.clear();
    notifyListeners();
  }

  /// 复制选中的日志到剪贴板
  Future<void> copySelectedLogs() async {
    if (_selectedIndices.isEmpty) {
      _errorMessage = '请先选择要复制的日志';
      notifyListeners();
      return;
    }

    try {
      // 获取选中的日志
      final selectedLogs = _selectedIndices
          .map((index) => _filteredLogs[index])
          .toList()
        ..sort((a, b) => a.lineNumber.compareTo(b.lineNumber));

      if (selectedLogs.isEmpty) {
        _errorMessage = '没有可复制的日志内容';
        notifyListeners();
        return;
      }

      // 拼接日志内容
      final content = selectedLogs.map((log) => log.rawLine).join('\n');

      if (content.isEmpty) {
        _errorMessage = '日志内容为空，无法复制';
        notifyListeners();
        return;
      }

      // 复制到剪贴板
      await Clipboard.setData(ClipboardData(text: content));

      _errorMessage = null;
      notifyListeners();
    } catch (e) {
      _errorMessage = '复制失败，请重试';
      notifyListeners();
    }
  }

  /// 导出选中的日志
  Future<String?> exportSelectedLogs() async {
    if (_selectedIndices.isEmpty) {
      _errorMessage = '请先选择要导出的日志';
      notifyListeners();
      return null;
    }

    try {
      // 获取选中的日志
      final selectedLogs = _selectedIndices
          .map((index) => _filteredLogs[index])
          .toList()
        ..sort((a, b) => a.lineNumber.compareTo(b.lineNumber));

      if (selectedLogs.isEmpty) {
        _errorMessage = '没有可导出的日志内容';
        notifyListeners();
        return null;
      }

      // 拼接日志内容
      final content = selectedLogs.map((log) => log.rawLine).join('\n');

      if (content.isEmpty) {
        _errorMessage = '日志内容为空，无法导出';
        notifyListeners();
        return null;
      }

      // 生成默认文件名
      final timestamp = DateTime.now().toString().replaceAll(':', '-').split('.')[0];
      final defaultName = 'log_export_$timestamp.log';

      // 保存文件
      final savedPath = await _fileService.saveLogFile(content, defaultName);

      if (savedPath != null) {
        _errorMessage = null;
        notifyListeners();
        return savedPath;
      }

      return null;
    } catch (e) {
      // 提取错误消息
      String errorMsg = e.toString();
      if (errorMsg.startsWith('Exception: ')) {
        errorMsg = errorMsg.substring(11);
      }
      _errorMessage = errorMsg;
      notifyListeners();
      return null;
    }
  }
}
