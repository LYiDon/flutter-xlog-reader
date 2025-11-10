import 'package:flutter/material.dart';
import '../../models/log_entry.dart';
import '../../models/log_level.dart';

/// 日志列表项组件
class LogListItem extends StatelessWidget {
  final LogEntry logEntry;
  final bool isSelected;
  final bool isSelectionMode;
  final String searchKeyword;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  const LogListItem({
    Key? key,
    required this.logEntry,
    required this.isSelected,
    required this.isSelectionMode,
    required this.searchKeyword,
    required this.onTap,
    required this.onLongPress,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final levelColor = logEntry.level.color;

    return InkWell(
      onTap: onTap,
      onLongPress: onLongPress,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? levelColor.withOpacity(0.1) : null,
          border: Border(
            bottom: BorderSide(
              color: Colors.grey.shade300,
              width: 0.5,
            ),
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 复选框（选择模式下显示）
            if (isSelectionMode)
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: Checkbox(
                  value: isSelected,
                  onChanged: (_) => onTap(),
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
              ),

            // 行号
            SizedBox(
              width: 50,
              child: Text(
                '${logEntry.lineNumber}',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade600,
                  fontFamily: 'monospace',
                ),
              ),
            ),

            const SizedBox(width: 8),

            // 时间戳
            if (logEntry.timestamp.isNotEmpty)
              SizedBox(
                width: 180,
                child: Text(
                  logEntry.timestamp,
                  style: const TextStyle(
                    fontSize: 12,
                    fontFamily: 'monospace',
                  ),
                ),
              ),

            const SizedBox(width: 8),

            // 日志级别标签
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: levelColor.withOpacity(0.2),
                borderRadius: BorderRadius.circular(4),
                border: Border.all(color: levelColor, width: 1),
              ),
              child: Text(
                logEntry.level.displayName,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: levelColor,
                ),
              ),
            ),

            const SizedBox(width: 8),

            // 标签
            if (logEntry.tag.isNotEmpty)
              Container(
                constraints: const BoxConstraints(maxWidth: 120),
                child: Text(
                  logEntry.tag,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey.shade700,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),

            const SizedBox(width: 8),

            // 消息内容（支持高亮搜索关键词）
            Expanded(
              child: _buildMessageWithHighlight(context),
            ),
          ],
        ),
      ),
    );
  }

  /// 构建带高亮的消息文本
  Widget _buildMessageWithHighlight(BuildContext context) {
    if (searchKeyword.isEmpty) {
      return Text(
        logEntry.message,
        style: const TextStyle(
          fontSize: 13,
          fontFamily: 'monospace',
        ),
      );
    }

    // 查找所有匹配的关键词位置
    final message = logEntry.message;
    final keyword = searchKeyword;
    final spans = <TextSpan>[];

    int currentIndex = 0;
    while (currentIndex < message.length) {
      final index = message.toLowerCase().indexOf(
        keyword.toLowerCase(),
        currentIndex,
      );

      if (index == -1) {
        // 没有更多匹配，添加剩余文本
        if (currentIndex < message.length) {
          spans.add(TextSpan(
            text: message.substring(currentIndex),
            style: const TextStyle(
              fontSize: 13,
              fontFamily: 'monospace',
            ),
          ));
        }
        break;
      }

      // 添加匹配前的文本
      if (index > currentIndex) {
        spans.add(TextSpan(
          text: message.substring(currentIndex, index),
          style: const TextStyle(
            fontSize: 13,
            fontFamily: 'monospace',
          ),
        ));
      }

      // 添加高亮的匹配文本
      spans.add(TextSpan(
        text: message.substring(index, index + keyword.length),
        style: const TextStyle(
          fontSize: 13,
          fontFamily: 'monospace',
          backgroundColor: Colors.yellow,
          fontWeight: FontWeight.bold,
        ),
      ));

      currentIndex = index + keyword.length;
    }

    return RichText(
      text: TextSpan(
        children: spans,
        style: DefaultTextStyle.of(context).style,
      ),
    );
  }
}
