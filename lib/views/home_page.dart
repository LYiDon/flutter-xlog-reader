import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodels/log_viewer_viewmodel.dart';
import '../services/file_service.dart';
import '../services/storage_service.dart';

/// 主页面
class HomePage extends StatefulWidget {
  const HomePage({Key? key}) : super(key: key);

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  Widget build(BuildContext context) {
    return Consumer<LogViewerViewModel>(
      builder: (context, viewModel, child) {
        return Scaffold(
          appBar: _buildAppBar(context, viewModel),
          body: Column(
            children: [              
              // 日志列表
              Expanded(
                child: _buildLogList(context, viewModel),
              ),
              
              // 底部状态栏
              _buildStatusBar(context, viewModel),
            ],
          ),
        );
      },
    );
  }

  /// 构建顶部工具栏
  PreferredSizeWidget _buildAppBar(BuildContext context, LogViewerViewModel viewModel) {
    return AppBar(
      title: const Text('Xlog 查看器'),
      actions: [
        // 打开文件按钮
        IconButton(
          icon: const Icon(Icons.folder_open),
          tooltip: '打开文件',
          onPressed: () => _handleOpenFile(context, viewModel),
        ),
        
        // 最近文件菜单
        _buildRecentFilesMenu(context, viewModel),
        
        const SizedBox(width: 8),
        
        // 复制按钮
        IconButton(
          icon: const Icon(Icons.copy),
          tooltip: '复制选中日志',
          onPressed: viewModel.isSelectionMode
              ? () => _handleCopyLogs(context, viewModel)
              : null,
        ),
        
        // 导出片段按钮
        IconButton(
          icon: const Icon(Icons.save_alt),
          tooltip: '导出选中片段',
          onPressed: viewModel.isSelectionMode
              ? () => _handleExportLogs(context, viewModel)
              : null,
        ),
        
        const SizedBox(width: 16),
      ],
    );
  }

  /// 构建最近文件菜单
  Widget _buildRecentFilesMenu(BuildContext context, LogViewerViewModel viewModel) {
    return PopupMenuButton<String>(
      icon: const Icon(Icons.history),
      tooltip: '最近文件',
      onSelected: (filePath) => _handleLoadRecentFile(context, viewModel, filePath),
      itemBuilder: (context) {
        return [
          const PopupMenuItem<String>(
            enabled: false,
            child: Text(
              '最近文件',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ),
          const PopupMenuDivider(),
          const PopupMenuItem<String>(
            enabled: false,
            child: Text(
              '暂无最近文件',
              style: TextStyle(
                fontSize: 13,
                color: Colors.grey,
              ),
            ),
          ),
        ];
      },
    );
  }

  /// 构建日志列表
  Widget _buildLogList(BuildContext context, LogViewerViewModel viewModel) {
    // 显示加载指示器
    if (viewModel.isLoading) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // 显示进度条（如果有进度信息）
            if (viewModel.loadingProgress > 0)
              SizedBox(
                width: 200,
                child: Column(
                  children: [
                    LinearProgressIndicator(
                      value: viewModel.loadingProgress,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${(viewModel.loadingProgress * 100).toStringAsFixed(0)}%',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              )
            else
              const CircularProgressIndicator(),
            const SizedBox(height: 16),
            const Text('正在加载日志...'),
          ],
        ),
      );
    }

    // 显示空状态
    if (viewModel.currentFile == null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.description_outlined,
              size: 64,
              color: Colors.grey.shade400,
            ),
            const SizedBox(height: 16),
            Text(
              '请选择一个日志文件',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey.shade600,
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () => _handleOpenFile(context, viewModel),
              icon: const Icon(Icons.folder_open),
              label: const Text('打开文件'),
            ),
          ],
        ),
      );
    }

    // 显示日志为空
    if (viewModel.filteredLogs.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.search_off,
              size: 64,
              color: Colors.grey.shade400,
            ),
            const SizedBox(height: 16),
            Text(
              viewModel.searchKeyword.isNotEmpty || viewModel.filterLevel != null
                  ? '未找到匹配的日志'
                  : '日志文件为空',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey.shade600,
              ),
            ),
          ],
        ),
      );
    }

    // 显示日志列表
    return ListView.builder(
      itemCount: viewModel.filteredLogs.length,
      itemBuilder: (context, index) {
        final logEntry = viewModel.filteredLogs[index];
        final isSelected = viewModel.selectedIndices.contains(index);

        return ListTile(
          title: Text(logEntry.message),
          subtitle: Text(logEntry.timestamp),
          selected: isSelected,
          onTap: () {
            if (viewModel.isSelectionMode) {
              viewModel.toggleSelection(index);
            }
          },
          onLongPress: () {
            viewModel.toggleSelection(index);
          },
        );
      },
    );
  }

  /// 构建底部状态栏
  Widget _buildStatusBar(BuildContext context, LogViewerViewModel viewModel) {
    if (viewModel.currentFile == null) {
      return const SizedBox.shrink();
    }

    final fileInfo = context.read<FileService>().getFileInfo(viewModel.currentFile!);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
        border: Border(
          top: BorderSide(
            color: Colors.grey.shade400,
            width: 1,
          ),
        ),
      ),
      child: Row(
        children: [
          // 文件名
          Icon(
            Icons.insert_drive_file,
            size: 16,
            color: Colors.grey.shade700,
          ),
          const SizedBox(width: 6),
          Text(
            fileInfo.name,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
          
          const SizedBox(width: 24),
          
          // 文件大小
          Icon(
            Icons.storage,
            size: 16,
            color: Colors.grey.shade700,
          ),
          const SizedBox(width: 6),
          Text(
            fileInfo.formattedSize,
            style: const TextStyle(fontSize: 13),
          ),
          
          const SizedBox(width: 24),
          
          // 日志总数
          Icon(
            Icons.list_alt,
            size: 16,
            color: Colors.grey.shade700,
          ),
          const SizedBox(width: 6),
          Text(
            '总计: ${viewModel.allLogs.length} 条',
            style: const TextStyle(fontSize: 13),
          ),
          
          const SizedBox(width: 24),
          
          // 过滤后数量
          if (viewModel.filteredLogs.length != viewModel.allLogs.length) ...[
            Icon(
              Icons.filter_alt,
              size: 16,
              color: Colors.blue.shade700,
            ),
            const SizedBox(width: 6),
            Text(
              '显示: ${viewModel.filteredLogs.length} 条',
              style: TextStyle(
                fontSize: 13,
                color: Colors.blue.shade700,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
          
          const Spacer(),
          
          // 选择模式信息
          if (viewModel.isSelectionMode) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.blue.shade100,
                borderRadius: BorderRadius.circular(4),
                border: Border.all(color: Colors.blue.shade300),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.check_circle,
                    size: 16,
                    color: Colors.blue.shade700,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '已选中 ${viewModel.selectedCount} 条',
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.blue.shade700,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            TextButton(
              onPressed: () => viewModel.clearSelection(),
              child: const Text('取消选择'),
            ),
          ],
        ],
      ),
    );
  }

  /// 处理打开文件
  Future<void> _handleOpenFile(BuildContext context, LogViewerViewModel viewModel) async {
    try {
      final fileService = context.read<FileService>();
      final file = await fileService.pickLogFile();
      
      if (file == null) {
        // 用户取消选择
        return;
      }

      // 检查文件大小，如果超过100MB显示警告
      final fileInfo = fileService.getFileInfo(file);
      if (fileInfo.sizeInBytes > 100 * 1024 * 1024) {
        final shouldContinue = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Row(
              children: [
                Icon(Icons.warning_amber, color: Colors.orange),
                SizedBox(width: 8),
                Text('大文件警告'),
              ],
            ),
            content: Text(
              '文件大小为 ${fileInfo.formattedSize}，加载可能需要较长时间。\n是否继续？',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: const Text('取消'),
              ),
              ElevatedButton(
                onPressed: () => Navigator.of(context).pop(true),
                child: const Text('继续'),
              ),
            ],
          ),
        );

        if (shouldContinue != true) {
          return;
        }
      }

      // 加载文件
      await viewModel.loadLogFile(file);

      // 显示错误消息（如果有）
      if (viewModel.errorMessage != null && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.error_outline, color: Colors.white),
                const SizedBox(width: 8),
                Expanded(child: Text(viewModel.errorMessage!)),
              ],
            ),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        // 提取错误消息
        String errorMsg = e.toString();
        if (errorMsg.startsWith('Exception: ')) {
          errorMsg = errorMsg.substring(11);
        }
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.error_outline, color: Colors.white),
                const SizedBox(width: 8),
                Expanded(child: Text(errorMsg)),
              ],
            ),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    }
  }

  /// 处理加载最近文件
  Future<void> _handleLoadRecentFile(
    BuildContext context,
    LogViewerViewModel viewModel,
    String filePath,
  ) async {
    try {
      final file = File(filePath);
      
      if (!await file.exists()) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Row(
                children: [
                  const Icon(Icons.error_outline, color: Colors.white),
                  const SizedBox(width: 8),
                  const Expanded(child: Text('文件不存在或已被删除')),
                ],
              ),
              backgroundColor: Colors.red,
              duration: const Duration(seconds: 3),
            ),
          );
        }
        return;
      }

      await viewModel.loadLogFile(file);

      if (viewModel.errorMessage != null && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.error_outline, color: Colors.white),
                const SizedBox(width: 8),
                Expanded(child: Text(viewModel.errorMessage!)),
              ],
            ),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        // 提取错误消息
        String errorMsg = e.toString();
        if (errorMsg.startsWith('Exception: ')) {
          errorMsg = errorMsg.substring(11);
        }
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.error_outline, color: Colors.white),
                const SizedBox(width: 8),
                Expanded(child: Text(errorMsg)),
              ],
            ),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    }
  }

  /// 处理复制日志
  Future<void> _handleCopyLogs(BuildContext context, LogViewerViewModel viewModel) async {
    await viewModel.copySelectedLogs();
    
    if (context.mounted) {
      if (viewModel.errorMessage != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.error_outline, color: Colors.white),
                const SizedBox(width: 8),
                Expanded(child: Text(viewModel.errorMessage!)),
              ],
            ),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.check_circle, color: Colors.white),
                const SizedBox(width: 8),
                const Text('已复制到剪贴板'),
              ],
            ),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 2),
          ),
        );
      }
    }
  }

  /// 处理导出日志
  Future<void> _handleExportLogs(BuildContext context, LogViewerViewModel viewModel) async {
    final savedPath = await viewModel.exportSelectedLogs();
    
    if (context.mounted) {
      if (viewModel.errorMessage != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.error_outline, color: Colors.white),
                const SizedBox(width: 8),
                Expanded(child: Text(viewModel.errorMessage!)),
              ],
            ),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 4),
          ),
        );
      } else if (savedPath != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.check_circle, color: Colors.white),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('片段已导出'),
                      Text(
                        savedPath,
                        style: const TextStyle(fontSize: 11),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 5),
          ),
        );
      }
    }
  }
}
