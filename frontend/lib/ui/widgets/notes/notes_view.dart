// 笔记页(D20: Markdown + LaTeX 渲染)
// D50: 双源收集 - DelayedMessage(note task-complete) + pages.note-append steps
// 双源按 trim 去重合并,避免同一条笔记显示两遍
// Sprint 5: 每条笔记卡片常驻"存入知识库"(采纳制,PRD 6.9),重复采纳显示"已存入"
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/think_canvas_tokens.dart';
import '../../../data/models/client_message.dart';
import '../../../data/models/page.dart' as page_model;
import '../../../data/services/message_favorite.dart';
import '../../../data/state/knowledge_provider.dart';
import '../../../data/state/profile_provider.dart';
import '../../../utils/markdown_latex.dart';
import '../design/tc_card.dart';
import '../design/tc_modal.dart';
import '../design/tc_topic_picker.dart';

// 笔记合并去重(按 trim 后内容去重;双源内容尾部空白不同也能合并)
List<String> mergeNotes(List<String> source1, List<String> source2) {
  final out = <String>[];
  final seen = <String>{};
  void add(String content) {
    final key = content.trim();
    if (key.isEmpty || !seen.add(key)) return;
    out.add(content);
  }

  for (final c in source1) {
    add(c);
  }
  for (final c in source2) {
    add(c);
  }
  return out;
}

class NotesView extends ConsumerWidget {
  final List<ClientMessage> messages;
  final List<page_model.Page> pages;
  final String sessionId;

  const NotesView({
    super.key,
    required this.messages,
    required this.pages,
    required this.sessionId,
  });

  /// 双源收集笔记(按 trim 后内容去重)
  /// 源1:DelayedMessage(note task-complete 的 content,优先)
  /// 源2:pages 的 note-append steps(补充)
  List<String> _extractNotes() {
    final source1 = <String>[];
    final source2 = <String>[];
    // 源1:DelayedMessage(优先,task-complete 的 content)
    for (final m in messages) {
      if (m is DelayedMessage &&
          m.type == MessageType.note &&
          !m.running &&
          m.content.isNotEmpty) {
        source1.add(m.content);
      }
    }
    // 源2:pages 的 note-append steps(补充,源1没收集到的)
    for (final p in pages) {
      for (final step in p.steps) {
        if (step['type'] == 'note-append') {
          final content = step['options']?['content'] as String?;
          if (content != null && content.isNotEmpty) {
            source2.add(content);
          }
        }
      }
    }
    return mergeNotes(source1, source2);
  }

  /// 采纳一条笔记:弹出知识点选择(搜索选已有/新建,复用档案命名空间)→ 写入知识库快照
  /// 未采纳笔记仍保留在会话内;失败静默降级为 toast
  Future<void> _adopt(BuildContext context, WidgetRef ref, String content) async {
    final topics = await ref.read(profileRepositoryProvider).listTopics();
    if (!context.mounted) return;
    final initial = inferTopicFromContent(content, topics);
    final result = await showTcTopicPicker(
      context,
      topics: [for (final t in topics) t.topic],
      initialTopic: initial,
      title: '存入知识库',
    );
    if (result == null || !context.mounted) return;

    final added = await ref.read(knowledgeRepositoryProvider).adoptNote(
          contentSnapshot: content,
          sessionId: sessionId,
          topic: result.topic,
        );
    if (!context.mounted) return;
    if (added == null) {
      tcToast(context, '存入失败，请重试');
      return;
    }
    tcToast(context, '已存入知识库');
    ref.invalidate(knowledgeNotesProvider);
    ref.invalidate(adoptedNoteContentsProvider(sessionId));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notes = _extractNotes();
    if (notes.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.note_alt_outlined,
                  size: 64,
                  color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.5)),
              const SizedBox(height: 16),
              Text(
                '还没有笔记',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'AI 讲解时会自动记录要点',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.outline,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      );
    }

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final adopted =
        ref.watch(adoptedNoteContentsProvider(sessionId)).valueOrNull ??
            const <String>{};

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: notes.length,
      separatorBuilder: (_, _) => const SizedBox(height: TcTokens.space3),
      itemBuilder: (context, i) {
        final content = notes[i];
        final isAdopted = adopted.contains(content.trim());
        return TcCard(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 外层 SelectionArea 保证长按可选中复制(MarkdownBody 自带 selectable 在滚动列表内不稳定)
              SelectionArea(
                child: SafeMarkdownBody(data: content, selectable: false),
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Expanded(child: SizedBox.shrink()),
                  // 复制按钮
                  TextButton.icon(
                    onPressed: () async {
                      await Clipboard.setData(ClipboardData(text: content));
                      if (context.mounted) tcToast(context, '已复制');
                    },
                    icon: const Icon(Icons.copy_outlined, size: 16),
                    label: const Text('复制', style: TextStyle(fontSize: 13)),
                    style: TextButton.styleFrom(
                      foregroundColor: TcTokens.primary,
                      minimumSize: const Size(0, 32),
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                    ),
                  ),
                  if (isAdopted)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.check_circle,
                            size: 14, color: TcTokens.success),
                        const SizedBox(width: 4),
                        Text(
                          '已存入知识库',
                          style: TextStyle(
                            fontSize: 13,
                            color: isDark
                                ? TcTokens.darkMutedForeground
                                : TcTokens.mutedForeground,
                          ),
                        ),
                      ],
                    )
                  else
                    TextButton.icon(
                      onPressed: () => _adopt(context, ref, content),
                      icon: const Icon(Icons.bookmark_add_outlined, size: 16),
                      label: const Text('存入知识库', style: TextStyle(fontSize: 13)),
                      style: TextButton.styleFrom(
                        foregroundColor: TcTokens.primary,
                        minimumSize: const Size(0, 32),
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                      ),
                    ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
