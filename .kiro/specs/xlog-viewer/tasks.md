# 实现计划

- [x] 1. 配置项目依赖和基础结构
  - 在pubspec.yaml中添加所需依赖包(provider, file_picker, shared_preferences, path)
  - 创建项目目录结构(models, services, viewmodels, views, utils)
  - 配置应用为桌面应用，设置窗口最小尺寸
  - _需求: 1.1, 1.2_

- [x] 2. 实现数据模型层
- [x] 2.1 创建LogLevel枚举和颜色映射
  - 定义LogLevel枚举(debug, info, warn, error, unknown)
  - 创建日志级别到颜色的映射常量
  - 添加日志级别的中文显示名称
  - _需求: 3.3_

- [x] 2.2 实现LogEntry日志条目模型
  - 创建LogEntry类，包含timestamp、level、tag、message、rawLine、lineNumber字段
  - 实现fromRawLine工厂构造函数用于解析日志行
  - 添加copyWith方法和toString方法
  - _需求: 2.3, 3.2_

- [x] 3. 实现服务层
- [x] 3.1 实现LogParser日志解析服务
  - 创建LogParser类
  - 实现parseLogContent方法，按行解析整个日志文件
  - 实现parseLine方法，解析单行日志提取时间戳、级别、标签、消息
  - 实现detectLogLevel方法，通过关键字识别日志级别
  - 实现extractTimestamp、extractTag辅助方法
  - _需求: 2.1, 2.2, 2.3_

- [x] 3.2 实现FileService文件操作服务
  - 创建FileService类
  - 实现pickLogFile方法，使用file_picker选择.log文件
  - 实现readFileContent方法，读取文件文本内容
  - 实现saveLogFile方法，保存日志内容到文件
  - 实现getFileInfo方法，获取文件名和大小信息
  - _需求: 1.1, 1.2, 1.3, 7.2, 7.3_

- [x] 3.3 实现StorageService本地存储服务
  - 创建StorageService类
  - 使用shared_preferences实现saveRecentFile方法
  - 实现getRecentFiles方法，返回最近5个文件路径
  - 实现clearRecentFiles方法
  - _需求: 1.5_

- [x] 4. 实现视图模型层
- [x] 4.1 创建LogViewerViewModel核心视图模型
  - 创建LogViewerViewModel类继承ChangeNotifier
  - 定义状态变量(currentFile, allLogs, filteredLogs, selectedIndices, isLoading等)
  - 定义过滤条件变量(filterLevel, filterTag, searchKeyword, caseSensitive)
  - 注入FileService、LogParser、StorageService依赖
  - _需求: 2.1, 3.1, 4.1, 5.1_

- [x] 4.2 实现文件加载功能
  - 实现loadLogFile方法，调用FileService读取文件
  - 调用LogParser解析日志内容
  - 更新allLogs和filteredLogs状态
  - 处理加载过程中的错误，设置errorMessage
  - 显示加载进度指示器
  - _需求: 1.3, 2.1, 2.4, 2.5_

- [x] 4.3 实现过滤和搜索功能
  - 实现applyFilters方法，根据filterLevel、filterTag、searchKeyword过滤日志
  - 实现setLogLevelFilter方法
  - 实现setTagFilter方法
  - 实现setSearchKeyword方法，使用debounce延迟执行
  - 支持大小写敏感/不敏感搜索
  - _需求: 4.1, 4.2, 4.3, 4.4, 4.5, 5.1, 5.2, 5.4_

- [x] 4.4 实现日志选择和操作功能
  - 实现toggleSelection方法，切换单条日志的选中状态
  - 实现selectAll和clearSelection方法
  - 实现copySelectedLogs方法，将选中日志复制到剪贴板
  - 实现exportSelectedLogs方法，调用FileService导出选中日志
  - _需求: 6.1, 6.2, 6.4, 7.1, 7.2, 7.3_

- [x] 5. 实现视图层 - 自定义组件
- [x] 5.1 创建LogListItem日志列表项组件
  - 创建LogListItem StatelessWidget
  - 显示行号、时间戳、日志级别标签、标签、消息
  - 根据日志级别显示不同颜色
  - 支持选择模式，显示复选框
  - 支持搜索关键词高亮显示
  - 实现长按进入选择模式
  - _需求: 3.1, 3.2, 3.3, 3.4, 5.2, 6.2_

- [x] 5.2 创建LogFilterBar过滤栏组件
  - 创建LogFilterBar StatelessWidget
  - 添加日志级别下拉选择器(ALL, DEBUG, INFO, WARN, ERROR)
  - 添加标签过滤输入框
  - 添加清除过滤按钮
  - 连接到ViewModel的过滤方法
  - _需求: 4.1, 4.2, 4.3_

- [x] 5.3 创建LogSearchBar搜索栏组件
  - 创建LogSearchBar StatelessWidget
  - 添加搜索输入框
  - 添加大小写敏感开关
  - 显示搜索结果数量
  - 连接到ViewModel的搜索方法
  - _需求: 5.1, 5.2, 5.3, 5.4, 5.5_

- [x] 6. 实现主页面
- [x] 6.1 创建HomePage主页面布局
  - 创建HomePage StatefulWidget
  - 使用ChangeNotifierProvider包装LogViewerViewModel
  - 实现顶部工具栏(AppBar)，包含打开文件、最近文件菜单、导出、复制按钮
  - 集成LogFilterBar和LogSearchBar到页面中部
  - 实现底部状态栏，显示文件名、文件大小、日志总数、过滤后数量
  - _需求: 1.1, 1.5, 6.3, 7.1_

- [x] 6.2 实现日志列表显示
  - 使用ListView.builder实现虚拟滚动日志列表
  - 使用Consumer监听filteredLogs变化
  - 渲染LogListItem组件
  - 显示加载指示器(isLoading为true时)
  - 显示空状态提示(日志为空时)
  - _需求: 3.1, 3.5_

- [x] 6.3 实现文件选择和加载交互
  - 实现打开文件按钮点击事件，调用ViewModel.loadLogFile
  - 实现最近文件菜单，显示最近打开的文件列表
  - 点击最近文件项时加载对应文件
  - 显示文件读取错误提示(SnackBar)
  - 大文件警告对话框(超过100MB)
  - _需求: 1.1, 1.2, 1.3, 1.4, 1.5, 2.4_

- [x] 6.4 实现日志操作交互
  - 实现复制按钮，调用ViewModel.copySelectedLogs
  - 实现导出片段按钮，调用ViewModel.exportSelectedLogs
  - 显示操作成功提示(SnackBar)
  - 选择模式下显示选中数量
  - _需求: 6.3, 6.4, 6.5, 7.1, 7.4, 7.5_

- [x] 7. 配置应用入口和主题
  - 修改main.dart，配置MaterialApp
  - 设置应用主题(亮色和深色模式)
  - 配置中文字体和等宽字体
  - 设置HomePage为首页
  - 初始化Provider
  - _需求: 3.3_

- [x] 8. 性能优化和错误处理
- [x] 8.1 实现大文件分批解析
  - 在LogParser中实现分批解析逻辑
  - 每批处理1000行日志
  - 更新解析进度
  - _需求: 2.5_

- [x] 8.2 实现搜索防抖
  - 在LogViewerViewModel的setSearchKeyword中添加debounce
  - 延迟300ms执行搜索
  - _需求: 5.1_

- [x] 8.3 完善错误处理
  - 处理文件读取失败错误
  - 处理空文件情况
  - 处理导出失败错误
  - 所有错误使用SnackBar显示中文提示
  - _需求: 1.4, 2.4_
