import 'package:flutter/material.dart';
import '../../viewmodels/log_viewer_viewmodel.dart';

/// 日志搜索栏组件
class LogSearchBar extends StatefulWidget {
  final LogViewerViewModel viewModel;

  const LogSearchBar({
    Key? key,
    required this.viewModel,
  }) : super(key: key);

  @override
  State<LogSearchBar> createState() => _LogSearchBarState();
}

class _LogSearchBarState extends State<LogSearchBar> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        border: Border(
          bottom: BorderSide(
            color: Colors.grey.shade300,
            width: 1,
          ),
        ),
      ),
      child: Row(
        children: [
          // 搜索图标
          Icon(
            Icons.search,
            color: Colors.grey.shade600,
            size: 20,
          ),
          const SizedBox(width: 8),

          // 搜索输入框
          Expanded(
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: '搜索日志内容...',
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
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear, size: 18),
                        onPressed: () {
                          _searchController.clear();
                          widget.viewModel.setSearchKeyword('');
                          setState(() {});
                        },
                      )
                    : null,
              ),
              style: const TextStyle(fontSize: 14),
              onChanged: (value) {
                widget.viewModel.setSearchKeyword(value);
                setState(() {});
              },
            ),
          ),

          const SizedBox(width: 16),

          // 大小写敏感开关
          Row(
            children: [
              Checkbox(
                value: widget.viewModel.caseSensitive,
                onChanged: (value) {
                  widget.viewModel.setCaseSensitive(value ?? false);
                },
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              const Text(
                '区分大小写',
                style: TextStyle(fontSize: 13),
              ),
            ],
          ),

          const SizedBox(width: 16),

          // 搜索结果数量显示
          if (widget.viewModel.searchKeyword.isNotEmpty)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: widget.viewModel.filteredLogs.isEmpty
                    ? Colors.red.shade50
                    : Colors.green.shade50,
                borderRadius: BorderRadius.circular(4),
                border: Border.all(
                  color: widget.viewModel.filteredLogs.isEmpty
                      ? Colors.red.shade200
                      : Colors.green.shade200,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    widget.viewModel.filteredLogs.isEmpty
                        ? Icons.search_off
                        : Icons.check_circle_outline,
                    size: 16,
                    color: widget.viewModel.filteredLogs.isEmpty
                        ? Colors.red.shade700
                        : Colors.green.shade700,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    widget.viewModel.filteredLogs.isEmpty
                        ? '未找到匹配的日志'
                        : '找到 ${widget.viewModel.filteredLogs.length} 条结果',
                    style: TextStyle(
                      fontSize: 13,
                      color: widget.viewModel.filteredLogs.isEmpty
                          ? Colors.red.shade700
                          : Colors.green.shade700,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
