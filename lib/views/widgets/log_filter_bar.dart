import 'package:flutter/material.dart';
import '../../models/log_level.dart';
import '../../viewmodels/log_viewer_viewmodel.dart';

/// 日志过滤栏组件
class LogFilterBar extends StatelessWidget {
  final LogViewerViewModel viewModel;

  const LogFilterBar({
    Key? key,
    required this.viewModel,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        border: Border(
          bottom: BorderSide(
            color: Colors.grey.shade300,
            width: 1,
          ),
        ),
      ),
      child: Row(
        children: [
          // 日志级别标签
          const Text(
            '日志级别:',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(width: 8),

          // 日志级别下拉选择器
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(4),
              border: Border.all(color: Colors.grey.shade400),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<LogLevel?>(
                value: viewModel.filterLevel,
                hint: const Text('全部'),
                items: [
                  const DropdownMenuItem<LogLevel?>(
                    value: null,
                    child: Text('全部'),
                  ),
                  ...LogLevel.values.map((level) {
                    return DropdownMenuItem<LogLevel?>(
                      value: level,
                      child: Row(
                        children: [
                          Container(
                            width: 12,
                            height: 12,
                            decoration: BoxDecoration(
                              color: level.color,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(level.displayName.toUpperCase()),
                        ],
                      ),
                    );
                  }),
                ],
                onChanged: (value) {
                  viewModel.setLogLevelFilter(value);
                },
              ),
            ),
          ),

          const SizedBox(width: 24),

          // 标签过滤标签
          const Text(
            '标签:',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(width: 8),

          // 标签过滤输入框
          SizedBox(
            width: 200,
            child: TextField(
              decoration: InputDecoration(
                hintText: '输入标签过滤...',
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(4),
                  borderSide: BorderSide(color: Colors.grey.shade400),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(4),
                  borderSide: BorderSide(color: Colors.grey.shade400),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(4),
                  borderSide: const BorderSide(color: Colors.blue, width: 2),
                ),
                filled: true,
                fillColor: Colors.white,
                isDense: true,
              ),
              style: const TextStyle(fontSize: 14),
              onChanged: (value) {
                viewModel.setTagFilter(value.isEmpty ? null : value);
              },
            ),
          ),

          const SizedBox(width: 16),

          // 清除过滤按钮
          ElevatedButton.icon(
            onPressed: () {
              viewModel.clearFilters();
            },
            icon: const Icon(Icons.clear, size: 18),
            label: const Text('清除过滤'),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              backgroundColor: Colors.grey.shade300,
              foregroundColor: Colors.black87,
            ),
          ),

          const Spacer(),

          // 显示过滤结果统计
          if (viewModel.filterLevel != null ||
              (viewModel.filterTag != null && viewModel.filterTag!.isNotEmpty))
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(4),
                border: Border.all(color: Colors.blue.shade200),
              ),
              child: Text(
                '已过滤: ${viewModel.filteredLogs.length} / ${viewModel.allLogs.length}',
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.blue.shade700,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
