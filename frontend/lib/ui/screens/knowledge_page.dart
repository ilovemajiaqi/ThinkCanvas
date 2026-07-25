// 知识库页(原型 #page-knowledge,读 Sprint 0 真实数据)
// Sprint 5: 搜索实时过滤(组内匹配数) + 来源会话跳转 + 详情(全文 Markdown)
// + 左滑/长按删除(二次确认,只删知识库记录) + 编辑知识点/移入未分类
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/think_canvas_tokens.dart';
import '../../data/models/knowledge_item.dart';
import '../../data/state/chat_list_provider.dart';
import '../../data/state/knowledge_provider.dart';
import '../../data/state/profile_provider.dart';
import '../../utils/markdown_latex.dart';
import '../../utils/relative_time.dart';
import '../widgets/design/tc_card.dart';
import '../widgets/design/tc_modal.dart';
import '../widgets/design/tc_section_head.dart';
import '../widgets/design/tc_topic_picker.dart';
import 'chat_screen.dart';

class KnowledgePage extends ConsumerStatefulWidget {
  const KnowledgePage({super.key});

  @override
  ConsumerState<KnowledgePage> createState() => _KnowledgePageState();
}

class _KnowledgePageState extends ConsumerState<KnowledgePage> {
  String _query = '';

  /// 删除知识库记录(只删知识库,原会话笔记不受影响)
  Future<void> _delete(KnowledgeItem item) async {
    final ok = await ref.read(knowledgeRepositoryProvider).removeNote(item.id);
    ref.invalidate(knowledgeNotesProvider);
    if (mounted) tcToast(context, ok ? '已删除' : '删除失败，请重试');
  }

  Future<bool> _confirmDelete(KnowledgeItem item) {
    return tcConfirm(
      context,
      title: '删除这条笔记?',
      description: '将删除知识库记录,原会话笔记不受影响。',
      confirmText: '删除',
      danger: true,
    );
  }

  /// 来源会话跳转:会话已删除则不可用(PRD 6.10.6)
  void _openSource(String sessionId) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => ChatScreen(chatId: sessionId)),
    );
  }

  Future<void> _showDetail(KnowledgeItem item, bool chatExists) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor:
          Theme.of(context).brightness == Brightness.dark
              ? TcTokens.darkSurface
              : TcTokens.surface,
      builder: (_) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height * 0.75,
          ),
          child: _NoteDetailSheet(
            item: item,
            chatExists: chatExists,
            onOpenSource: () => _openSource(item.sessionId),
            onDelete: () => _delete(item),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final notesAsync = ref.watch(knowledgeNotesProvider);
    final all = notesAsync.valueOrNull ?? const [];
    final existingChatIds = ref
            .watch(chatListProvider)
            .valueOrNull
            ?.map((c) => c['id'] as String)
            .toSet() ??
        const <String>{};

    final q = _query.trim();
    final filtered = q.isEmpty
        ? all
        : all.where((n) {
            final content = n.contentSnapshot;
            final topic = n.topic ?? '';
            return content.contains(q) || topic.contains(q);
          }).toList();

    final groups = <String, List<dynamic>>{};
    for (final n in filtered) {
      final key = n.topic ?? '未分类';
      groups.putIfAbsent(key, () => []).add(n);
    }

    return Scaffold(
      appBar: AppBar(title: const Text('知识库')),
      body: ListView(
        padding: const EdgeInsets.all(TcTokens.space4),
        children: [
          // 搜索框
          TextField(
            onChanged: (v) => setState(() => _query = v),
            decoration: InputDecoration(
              hintText: '搜索笔记…',
              prefixIcon: const Icon(Icons.search, size: 20),
              filled: true,
              fillColor: isDark ? TcTokens.darkSurface : TcTokens.surface,
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: TcTokens.inputHeight / 2 - 20,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(TcTokens.radiusFull),
                borderSide: BorderSide(
                  color: isDark ? TcTokens.darkOutline : TcTokens.outline,
                ),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(TcTokens.radiusFull),
                borderSide: BorderSide(
                  color: isDark ? TcTokens.darkOutline : TcTokens.outline,
                ),
              ),
            ),
          ),
          const SizedBox(height: TcTokens.space3),

          if (notesAsync.isLoading)
            const Padding(
              padding: EdgeInsets.all(32),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (groups.isEmpty)
            TcCard(
              child: Text(
                q.isEmpty
                    ? '在会话笔记页点击"存入知识库",沉淀你的学习笔记'
                    : '未找到相关笔记,试试其他关键词',
                style: TextStyle(
                  fontSize: 13,
                  color: isDark ? TcTokens.darkMutedForeground : TcTokens.mutedForeground,
                ),
              ),
            )
          else
            for (final entry in groups.entries) ...[
              TcSectionHead(
                title: entry.key,
                trailing: Text(
                  q.isEmpty ? '${entry.value.length} 篇' : '匹配 ${entry.value.length} 篇',
                  style: TextStyle(
                    fontSize: 13,
                    color: isDark ? TcTokens.darkMutedForeground : TcTokens.mutedForeground,
                  ),
                ),
              ),
              const SizedBox(height: TcTokens.space2),
              for (final item in entry.value) ...[
                Dismissible(
                  key: Key('kb-${item.id}'),
                  direction: DismissDirection.endToStart,
                  confirmDismiss: (_) => _confirmDelete(item),
                  onDismissed: (_) => _delete(item),
                  background: Container(
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 24),
                    decoration: BoxDecoration(
                      color: TcTokens.danger,
                      borderRadius: BorderRadius.circular(TcTokens.radiusLg),
                    ),
                    child: const Icon(Icons.delete, color: Colors.white),
                  ),
                  child: _KnowledgeCard(
                    item: item,
                    chatExists: existingChatIds.contains(item.sessionId),
                    onTap: () => _showDetail(item, existingChatIds.contains(item.sessionId)),
                    onLongPress: () async {
                      if (await _confirmDelete(item)) _delete(item);
                    },
                    onOpenSource: () => _openSource(item.sessionId),
                  ),
                ),
                const SizedBox(height: TcTokens.space2),
              ],
            ],
        ],
      ),
    );
  }
}

/// 知识库笔记卡片:标题/摘要 + 采纳时间 + 来源会话跳转(已删除则隐藏入口)
class _KnowledgeCard extends StatelessWidget {
  final KnowledgeItem item;
  final bool chatExists;
  final VoidCallback onTap;
  final VoidCallback onLongPress;
  final VoidCallback onOpenSource;

  const _KnowledgeCard({
    required this.item,
    required this.chatExists,
    required this.onTap,
    required this.onLongPress,
    required this.onOpenSource,
  });

  String _titleOf(String content) {
    final trimmed = content.trim().replaceAll(RegExp(r'^#+\s*'), '');
    final line = trimmed.split('\n').firstWhere(
          (l) => l.trim().isNotEmpty,
          orElse: () => '',
        );
    if (line.length <= 40) return line.isEmpty ? '（无标题笔记）' : line;
    return '${line.substring(0, 40)}…';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return TcCard(
      onTap: onTap,
      onLongPress: onLongPress,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _titleOf(item.contentSnapshot),
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              height: 1.35,
              color: isDark ? TcTokens.darkForeground : TcTokens.foreground,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '采纳于 ${formatRelativeTime(item.adoptedAt.toLocal())}',
            style: TextStyle(
              fontSize: 13,
              color: isDark ? TcTokens.darkMutedForeground : TcTokens.mutedForeground,
            ),
          ),
          const SizedBox(height: 8),
          if (item.sessionId.isNotEmpty)
            if (chatExists)
              InkWell(
                onTap: onOpenSource,
                borderRadius: BorderRadius.circular(TcTokens.radiusMd),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.chat_bubble_outline,
                          size: 14, color: TcTokens.primary),
                      const SizedBox(width: 4),
                      Text(
                        '来自会话',
                        style: TextStyle(
                          fontSize: 13,
                          color: TcTokens.primary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(width: 2),
                      const Icon(Icons.chevron_right,
                          size: 16, color: TcTokens.primary),
                    ],
                  ),
                ),
              )
            else
              Text(
                '来源会话已删除',
                style: TextStyle(
                  fontSize: 13,
                  color: isDark ? TcTokens.darkMutedForeground : TcTokens.mutedForeground,
                ),
              ),
        ],
      ),
    );
  }
}

/// 详情 bottom sheet:Markdown 全文 + 编辑知识点 + 删除 + 来源跳转
class _NoteDetailSheet extends ConsumerStatefulWidget {
  final KnowledgeItem item;
  final bool chatExists;
  final VoidCallback onOpenSource;
  final Future<void> Function() onDelete;

  const _NoteDetailSheet({
    required this.item,
    required this.chatExists,
    required this.onOpenSource,
    required this.onDelete,
  });

  @override
  ConsumerState<_NoteDetailSheet> createState() => _NoteDetailSheetState();
}

class _NoteDetailSheetState extends ConsumerState<_NoteDetailSheet> {
  late String? _topic = widget.item.topic;

  Future<void> _editTopic() async {
    final topics = await ref.read(profileRepositoryProvider).listTopics();
    if (!mounted) return;
    final result = await showTcTopicPicker(
      context,
      topics: [for (final t in topics) t.topic],
      initialTopic: _topic,
      title: '编辑知识点',
    );
    if (result == null || !mounted) return;
    final ok = await ref
        .read(knowledgeRepositoryProvider)
        .updateTopic(widget.item.id, result.topic);
    if (!mounted) return;
    if (!ok) {
      tcToast(context, '更新失败，请重试');
      return;
    }
    setState(() => _topic = result.topic);
    ref.invalidate(knowledgeNotesProvider);
    tcToast(context, result.topic == null ? '已移入未分类' : '已更新知识点');
  }

  Future<void> _delete() async {
    final ok = await tcConfirm(
      context,
      title: '删除这条笔记?',
      description: '将删除知识库记录,原会话笔记不受影响。',
      confirmText: '删除',
      danger: true,
    );
    if (!ok || !mounted) return;
    await widget.onDelete();
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    '笔记详情',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: isDark ? TcTokens.darkForeground : TcTokens.foreground,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: '编辑知识点',
                  icon: const Icon(Icons.edit_outlined, size: 20),
                  color: TcTokens.primary,
                  onPressed: _editTopic,
                ),
                IconButton(
                  tooltip: '删除',
                  icon: const Icon(Icons.delete_outline, size: 20),
                  color: TcTokens.danger,
                  onPressed: _delete,
                ),
              ],
            ),
            InkWell(
              onTap: _editTopic,
              borderRadius: BorderRadius.circular(TcTokens.radiusMd),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  children: [
                    const Icon(Icons.tag, size: 16, color: TcTokens.mutedForeground),
                    const SizedBox(width: 8),
                    Text(
                      '知识点',
                      style: TextStyle(
                        fontSize: 14,
                        color: isDark
                            ? TcTokens.darkMutedForeground
                            : TcTokens.mutedForeground,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        _topic ?? '未分类',
                        textAlign: TextAlign.right,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: isDark
                              ? TcTokens.darkForeground
                              : TcTokens.foreground,
                        ),
                      ),
                    ),
                    const Icon(Icons.chevron_right,
                        size: 18, color: TcTokens.mutedForeground),
                  ],
                ),
              ),
            ),
            Text(
              '采纳于 ${formatRelativeTime(widget.item.adoptedAt.toLocal())}'
              '${widget.chatExists ? ' · ' : ''}'
              '${widget.chatExists ? '来自会话' : ''}',
              style: TextStyle(
                fontSize: 13,
                color: isDark
                    ? TcTokens.darkMutedForeground
                    : TcTokens.mutedForeground,
              ),
            ),
            if (widget.chatExists) ...[
              const SizedBox(height: 4),
              InkWell(
                onTap: widget.onOpenSource,
                borderRadius: BorderRadius.circular(TcTokens.radiusMd),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.open_in_new,
                          size: 14, color: TcTokens.primary),
                      const SizedBox(width: 4),
                      Text(
                        '查看来源会话',
                        style: TextStyle(
                          fontSize: 13,
                          color: TcTokens.primary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
            const SizedBox(height: 8),
            const Divider(height: 1),
            const SizedBox(height: 12),
            Flexible(
              child: SingleChildScrollView(
                child: SafeMarkdownBody(
                  data: widget.item.contentSnapshot,
                  selectable: true,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
