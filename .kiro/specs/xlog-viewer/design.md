# 设计文档

## 概述

xlog查看工具是一个基于Flutter的跨平台桌面应用，用于查看和分析xlog文本日志文件。应用采用Material Design设计风格，提供直观的用户界面和流畅的交互体验。

## 架构

### 整体架构

应用采用MVVM (Model-View-ViewModel) 架构模式，结合Provider进行状态管理：

```
lib/
├── main.dart                 # 应用入口
├── models/                   # 数据模型
│   ├── log_entry.dart       # 日志条目模型
│   └── log_level.dart       # 日志级别枚举
├── services/                 # 业务逻辑服务
│   ├── file_service.dart    # 文件操作服务
│   ├── log_parser.dart      # 日志解析服务
│   └── storage_service.dart # 本地存储服务
├── viewmodels/              # 视图模型
│   └── log_viewer_viewmodel.dart
├── views/                    # 界面视图
│   ├── home_page.dart       # 主页面
│   ├── widgets/             # 自定义组件
│   │   ├── log_list_item.dart      # 日志列表项
│   │   ├── log_filter_bar.dart     # 过滤栏
│   │   ├── log_search_bar.dart     # 搜索栏
│   │   └── log_detail_dialog.dart  # 日志详情对话框
└── utils/                    # 工具类
    ├── constants.dart        # 常量定义
    └── color_utils.dart      # 颜色工具
```

### 架构图

```mermaid
graph TB
    View[Views 视图层] --> ViewModel[ViewModels 视图模型层]
    ViewModel --> Service[Services 服务层]
    Service --> Model[Models 数据模型层]
    ViewModel --> Model
```

## 组件和接口

### 1. 数据模型 (Models)

#### LogEntry - 日志条目模型

```dart
class LogEntry {
  final String timestamp;      // 时间戳
  final LogLevel level;        // 日志级别
  final String tag;            // 标签
  final String message;        // 消息内容
  final String rawLine;        // 原始行内容
  final int lineNumber;        // 行号
  
  LogEntry({...});
  
  // 从原始日志行解析
  factory LogEntry.fromRawLine(String line, int lineNumber);
}
```

#### LogLevel - 日志级别枚举

```dart
enum LogLevel {
  debug,   // 调试
  info,    // 信息
  warn,    // 警告
  error,   // 错误
  unknown  // 未知
}
```

### 2. 服务层 (Services)

#### FileService - 文件操作服务

```dart
class FileService {
  // 选择文件
  Future<File?> pickLogFile();
  
  // 读取文件内容
  Future<String> readFileContent(File file);
  
  // 保存文件
  Future<String?> saveLogFile(String content, String defaultName);
  
  // 获取文件信息
  FileInfo getFileInfo(File file);
}
```

#### LogParser - 日志解析服务

```dart
class LogParser {
  // 解析日志文件内容
  List<LogEntry> parseLogContent(String content);
  
  // 解析单行日志
  LogEntry parseLine(String line, int lineNumber);
  
  // 识别日志级别
  LogLevel detectLogLevel(String line);
  
  // 提取时间戳
  String? extractTimestamp(String line);
  
  // 提取标签
  String? extractTag(String line);
}
```

#### StorageService - 本地存储服务

```dart
class StorageService {
  // 保存最近打开的文件路径
  Future<void> saveRecentFile(String path);
  
  // 获取最近打开的文件列表
  Future<List<String>> getRecentFiles();
  
  // 清除最近文件记录
  Future<void> clearRecentFiles();
}
```

### 3. 视图模型 (ViewModels)

#### LogViewerViewModel - 主视图模型

```dart
class LogViewerViewModel extends ChangeNotifier {
  // 状态
  File? currentFile;
  List<LogEntry> allLogs = [];
  List<LogEntry> filteredLogs = [];
  Set<int> selectedIndices = {};
  bool isLoading = false;
  String? errorMessage;
  
  // 过滤条件
  LogLevel? filterLevel;
  String? filterTag;
  String searchKeyword = '';
  bool caseSensitive = false;
  
  // 方法
  Future<void> loadLogFile(File file);
  void applyFilters();
  void setLogLevelFilter(LogLevel? level);
  void setTagFilter(String? tag);
  void setSearchKeyword(String keyword);
  void toggleSelection(int index);
  void selectAll();
  void clearSelection();
  Future<void> copySelectedLogs();
  Future<void> exportSelectedLogs();
}
```

### 4. 视图层 (Views)

#### HomePage - 主页面

主页面布局：
- 顶部：工具栏（打开文件、最近文件、导出片段、复制）
- 中部：过滤栏和搜索栏
- 主体：日志列表
- 底部：状态栏（显示文件信息、日志数量）

#### LogListItem - 日志列表项组件

显示单条日志的组件，包含：
- 复选框（选择模式下）
- 行号
- 时间戳
- 日志级别标签（带颜色）
- 标签
- 消息内容（支持高亮搜索关键词）

#### LogFilterBar - 过滤栏组件

提供过滤选项：
- 日志级别下拉选择器
- 标签输入框
- 清除过滤按钮

#### LogSearchBar - 搜索栏组件

提供搜索功能：
- 搜索输入框
- 大小写敏感开关
- 搜索结果计数显示

## 数据模型

### 日志条目数据结构

```dart
{
  "timestamp": "2024-01-15 10:30:45.123",
  "level": LogLevel.info,
  "tag": "NetworkManager",
  "message": "请求成功: GET /api/users",
  "rawLine": "2024-01-15 10:30:45.123 I/NetworkManager: 请求成功: GET /api/users",
  "lineNumber": 42
}
```

### 日志级别颜色映射

```dart
const Map<LogLevel, Color> levelColors = {
  LogLevel.debug: Colors.grey,
  LogLevel.info: Colors.blue,
  LogLevel.warn: Colors.orange,
  LogLevel.error: Colors.red,
  LogLevel.unknown: Colors.black,
};
```

## 错误处理

### 文件操作错误

1. **文件选择取消**: 用户取消选择时，不显示错误，保持当前状态
2. **文件读取失败**: 显示SnackBar提示"文件读取失败，请检查文件权限"
3. **文件格式错误**: 显示SnackBar提示"不支持的文件格式，请选择.log文件"
4. **文件过大**: 当文件超过100MB时，显示警告对话框询问是否继续

### 解析错误

1. **空文件**: 显示提示"文件为空，没有日志内容"
2. **解析失败**: 对于无法解析的行，创建unknown级别的LogEntry，保留原始内容

### 导出错误

1. **保存失败**: 显示SnackBar提示"导出失败，请检查存储权限"
2. **取消保存**: 用户取消保存时，不显示错误

## 测试策略

### 单元测试

重点测试以下模块：
- LogParser: 测试各种日志格式的解析准确性
- LogEntry: 测试数据模型的创建和序列化
- LogViewerViewModel: 测试过滤、搜索逻辑

### 集成测试

测试场景：
- 完整的文件加载流程
- 过滤和搜索组合使用
- 选择和导出流程

### UI测试

测试用户交互：
- 文件选择和加载
- 日志列表滚动性能
- 过滤和搜索响应速度

## 性能优化

### 大文件处理

1. **分批加载**: 对于超过10000行的日志，采用分批解析，每批1000行
2. **虚拟滚动**: 使用ListView.builder实现虚拟滚动，只渲染可见区域的日志
3. **延迟搜索**: 搜索输入使用debounce，延迟300ms执行

### 内存优化

1. **日志缓存**: 只保留当前显示的日志在内存中
2. **图片资源**: 使用矢量图标减少内存占用

## UI设计

### 颜色方案

- 主色调: Blue (Material Blue)
- 背景色: 白色 / 深色模式下为深灰色
- 日志级别颜色:
  - DEBUG: 灰色 (#9E9E9E)
  - INFO: 蓝色 (#2196F3)
  - WARN: 橙色 (#FF9800)
  - ERROR: 红色 (#F44336)

### 字体

- 日志内容: 等宽字体 (Courier New / Roboto Mono)
- 界面文字: 系统默认字体

### 响应式布局

- 最小窗口宽度: 800px
- 最小窗口高度: 600px
- 日志列表项高度: 自适应内容，最小48px

## 依赖包

```yaml
dependencies:
  flutter:
    sdk: flutter
  provider: ^6.1.1           # 状态管理
  file_picker: ^6.1.1        # 文件选择
  shared_preferences: ^2.2.2 # 本地存储
  path: ^1.8.3               # 路径处理
```

## 实现优先级

### 第一阶段 (MVP)
- 文件选择和读取
- 基本日志解析和显示
- 日志级别颜色区分

### 第二阶段
- 日志过滤功能
- 日志搜索功能
- 日志选择和复制

### 第三阶段
- 日志片段导出
- 最近文件记录
- 性能优化
