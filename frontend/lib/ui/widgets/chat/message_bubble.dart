// 消息气泡组件 - 渲染单条 ClientMessage
// Task 消息支持展开/折叠 + 点击跳转白板
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../../core/think_canvas_tokens.dart';
import '../../../data/models/client_message.dart';
import '../../../utils/markdown_latex.dart';
import '../design/mascot_avatar.dart';

class MessageBubble extends StatelessWidget {
  final ClientMessage message;
  final void Function(String? pageId)? onNavigateToBoard;

  /// 是否已收藏(星标实心态,Sprint 3.1)
  final bool collected;

  /// 点击星标回调;为 null 时不渲染星标
  final VoidCallback? onToggleFavorite;

  const MessageBubble({
    super.key,
    required this.message,
    this.onNavigateToBoard,
    this.collected = false,
    this.onToggleFavorite,
  });

  @override
  Widget build(BuildContext context) {
    final base = switch (message) {
      UserMessage m => _buildUser(context, m),
      AgentMessage m => _buildAgent(context, m),
      DelayedMessage m => TaskMessageBubble(
          message: m,
          onNavigateToBoard: onNavigateToBoard,
        ),
      PageCreateMessage m => _buildPageCreate(context, m),
      ErrorMessage m => _buildError(context, m),
      _ => const SizedBox.shrink(),
    };
    // 星标仅限用户提问(错题本收藏"题目",Sprint 修复)
    final canStar = onToggleFavorite != null && message is UserMessage;
    return canStar ? _wrapWithStar(base, isUser: true) : base;
  }

  /// 消息旁常驻星标:用户消息在左、其余在右(右上角位)
  Widget _wrapWithStar(Widget bubble, {required bool isUser}) {
    if (onToggleFavorite == null) return bubble;
    final star = _StarButton(
      collected: collected,
      onTap: onToggleFavorite!,
    );
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (isUser) ...[
          const Spacer(),
          star,
          const SizedBox(width: 4),
        ],
        Flexible(child: bubble),
        if (!isUser) ...[
          const SizedBox(width: 4),
          star,
        ],
      ],
    );
  }

  Widget _buildUser(BuildContext context, UserMessage m) {
    return Align(
      alignment: Alignment.centerRight,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 12),
        padding: const EdgeInsets.all(12),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.8,
        ),
        decoration: BoxDecoration(
          color: TcTokens.primary,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(TcTokens.radiusLg),
            topRight: Radius.circular(TcTokens.radiusSm),
            bottomLeft: Radius.circular(TcTokens.radiusLg),
            bottomRight: Radius.circular(TcTokens.radiusLg),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (m.resources.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: m.resources.map((r) {
                    final thumb = r['thumbnail'];
                    Uint8List? bytes;
                    if (thumb is String) {
                      try {
                        bytes = base64Decode(thumb);
                      } catch (_) {
                        bytes = null;
                      }
                    } else if (thumb is Uint8List) {
                      bytes = thumb;
                    }
                    if (bytes == null) return const SizedBox.shrink();
                    return ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.memory(
                        bytes,
                        width: 80,
                        height: 80,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => Container(
                          width: 80,
                          height: 80,
                          color: Colors.white.withValues(alpha: 0.2),
                          child: const Icon(Icons.broken_image, size: 24),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            Text(
              m.text,
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(color: Colors.white),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAgent(BuildContext context, AgentMessage m) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Align(
      alignment: Alignment.centerLeft,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          const _FoxAvatar(),
          const SizedBox(width: 8),
          Flexible(
            child: Container(
              margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 12),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isDark ? TcTokens.darkSurface : TcTokens.surface,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(TcTokens.radiusSm),
                  topRight: Radius.circular(TcTokens.radiusLg),
                  bottomLeft: Radius.circular(TcTokens.radiusLg),
                  bottomRight: Radius.circular(TcTokens.radiusLg),
                ),
                border: Border.all(
                  color: isDark ? TcTokens.darkOutline : TcTokens.outline,
                ),
              ),
              child: m.text.isEmpty
                  ? _typingIndicator(context)
                  : SafeMarkdownBody(data: m.text, selectable: true),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPageCreate(BuildContext context, PageCreateMessage m) {
    final canNavigate = onNavigateToBoard != null;
    return Align(
      alignment: Alignment.center,
      child: GestureDetector(
        onTap: canNavigate ? () => onNavigateToBoard!(m.page.id) : null,
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          constraints: BoxConstraints(
            maxWidth: MediaQuery.of(context).size.width * 0.85,
          ),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.tertiaryContainer,
            borderRadius: BorderRadius.circular(20),
            border: canNavigate
                ? Border.all(
                    color: Theme.of(context).colorScheme.tertiary.withValues(alpha: 0.3),
                    width: 1,
                  )
                : null,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(_pageTypeIcon(m.page.type),
                  size: 16, color: Theme.of(context).colorScheme.tertiary),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  '新建${_pageTypeLabel(m.page.type)}:${m.page.title}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelMedium,
                ),
              ),
              if (canNavigate) ...[
                const SizedBox(width: 4),
                Icon(Icons.chevron_right,
                    size: 16, color: Theme.of(context).colorScheme.tertiary),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildError(BuildContext context, ErrorMessage m) {
    return Align(
      alignment: Alignment.center,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.errorContainer,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline,
                size: 16, color: Theme.of(context).colorScheme.error),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                m.message,
                style: TextStyle(color: Theme.of(context).colorScheme.onErrorContainer),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _typingIndicator(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(3, (i) => _Dot(i)),
    );
  }

  static IconData _pageTypeIcon(String type) => switch (type) {
        'mermaid' => Icons.account_tree,
        'ggb' => Icons.functions,
        _ => Icons.dashboard,
      };

  static String _pageTypeLabel(String type) => switch (type) {
        'mermaid' => '流程图',
        'ggb' => '画板',
        _ => '页面',
      };
}

// ===== Task 消息(展开/折叠 + 点击跳转) =====
class TaskMessageBubble extends StatefulWidget {  final DelayedMessage message;
  final void Function(String? pageId)? onNavigateToBoard;

  const TaskMessageBubble({
    super.key,
    required this.message,
    this.onNavigateToBoard,
  });

  @override
  State<TaskMessageBubble> createState() => _TaskMessageBubbleState();
}

class _TaskMessageBubbleState extends State<TaskMessageBubble> {
  bool _expanded = false;

  IconData _taskIcon(String taskType) => switch (taskType) {
        'plan' => Icons.list_alt,
        'note' => Icons.note_add,
        'mermaid' => Icons.account_tree,
        'ggb' => Icons.functions,
        _ => Icons.task,
      };

  String _taskLabel(String taskType) => switch (taskType) {
        'plan' => '规划中',
        'note' => '记笔记',
        'mermaid' => '绘制流程图',
        'ggb' => '生成画板',
        _ => '处理中',
      };

  String _taskDoneLabel(String taskType) => switch (taskType) {
        'plan' => '规划完成',
        'note' => '笔记已记录',
        'mermaid' => '流程图已生成',
        'ggb' => '画板已生成',
        _ => '已完成',
      };

  @override
  Widget build(BuildContext context) {
    final m = widget.message;
    final canNavigate =
        widget.onNavigateToBoard != null && m.page != null && !m.running;
    final canExpand = !m.running && m.content.isNotEmpty;

    return Align(
      alignment: Alignment.centerLeft,
      child: GestureDetector(
        onTap: canNavigate ? () => widget.onNavigateToBoard!(m.page) : null,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 12),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.secondaryContainer,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: canNavigate
                  ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.3)
                  : Theme.of(context).colorScheme.outlineVariant,
              width: canNavigate ? 1 : 0.5,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(_taskIcon(m.type),
                      size: 18, color: Theme.of(context).colorScheme.primary),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      m.running ? _taskLabel(m.type) : _taskDoneLabel(m.type),
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ),
                  if (m.running) ...[
                    const SizedBox(width: 8),
                    SizedBox(
                      width: 12,
                      height: 12,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                  ] else if (canExpand) ...[
                    const SizedBox(width: 4),
                    GestureDetector(
                      onTap: () => setState(() => _expanded = !_expanded),
                      child: Icon(
                        _expanded
                            ? Icons.keyboard_arrow_up
                            : Icons.keyboard_arrow_down,
                        size: 20,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                  ],
                  if (canNavigate) ...[
                    const SizedBox(width: 4),
                    Icon(Icons.chevron_right,
                        size: 18, color: Theme.of(context).colorScheme.primary),
                  ],
                ],
              ),
              if (_expanded && canExpand) ...[
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  constraints: BoxConstraints(
                    maxWidth: MediaQuery.of(context).size.width * 0.75,
                  ),
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surface,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: Theme.of(context).colorScheme.outlineVariant,
                      width: 0.5,
                    ),
                  ),
                  child: SelectableText(
                    m.content,
                    style: TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 12,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _Dot extends StatefulWidget {
  final int index;
  const _Dot(this.index);

  @override
  State<_Dot> createState() => _DotState();
}

class _DotState extends State<_Dot> with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    )..repeat();
    _anim = Tween<double>(begin: 0.3, end: 1.0).animate(
      CurvedAnimation(
        parent: _ctrl,
        curve: Interval(
          (widget.index / 3).toDouble(),
          ((widget.index + 1) / 3).toDouble(),
          curve: Curves.easeInOut,
        ),
      ),
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _anim,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 2),
        width: 6,
        height: 6,
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.primary,
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}

// ===== 消息星标(Sprint 3.1:常驻,实心=已收藏;仅限用户提问) =====
class _StarButton extends StatelessWidget {
  final bool collected;
  final VoidCallback onTap;

  const _StarButton({required this.collected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(TcTokens.radiusFull),
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: Icon(
          collected ? Icons.star : Icons.star_border,
          size: 20,
          color: collected
              ? TcTokens.primary
              : (isDark ? TcTokens.darkOutline : const Color(0xFFA8A29E)),
        ),
      ),
    );
  }
}

// ===== AI 乐乐头像(狐狸吉祥物,对齐原型 .msg-avatar) =====
class _FoxAvatar extends StatelessWidget {
  const _FoxAvatar();

  @override
  Widget build(BuildContext context) {
    return const MascotAvatar(size: 40);
  }
}
