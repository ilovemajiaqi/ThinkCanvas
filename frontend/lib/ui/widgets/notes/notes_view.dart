// 笔记页(D20: Markdown + LaTeX 渲染)
// D50: 双源收集 - DelayedMessage(note task-complete) + pages.note-append steps
import 'package:flutter/material.dart';

import '../../../data/models/client_message.dart';
import '../../../data/models/page.dart' as page_model;
import '../../../utils/markdown_latex.dart';

class NotesView extends StatelessWidget {
  final List<ClientMessage> messages;
  final List<page_model.Page> pages;

  const NotesView({
    super.key,
    required this.messages,
    required this.pages,
  });

  /// 双源收集笔记
  /// 源1:DelayedMessage(note task-complete 的 content)
  /// 源2:pages 的 note-append steps(fallback,以及 note 不关联 page 时仍能显示)
  List<String> _extractNotes() {
    final notes = <String>[];
    // 源1:DelayedMessage(优先,task-complete 的 content)
    for (final m in messages) {
      if (m is DelayedMessage &&
          m.type == MessageType.note &&
          !m.running &&
          m.content.isNotEmpty) {
        notes.add(m.content);
      }
    }
    // 源2:pages 的 note-append steps(补充,源1没收集到的)
    for (final p in pages) {
      for (final step in p.steps) {
        if (step['type'] == 'note-append') {
          final content = step['options']?['content'] as String?;
          if (content != null && content.isNotEmpty && !notes.contains(content)) {
            notes.add(content);
          }
        }
      }
    }
    return notes;
  }

  @override
  Widget build(BuildContext context) {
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
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: notes.length,
      separatorBuilder: (_, __) => const Padding(
        padding: EdgeInsets.symmetric(vertical: 12),
        child: Divider(),
      ),
      itemBuilder: (context, i) {
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: SafeMarkdownBody(
              data: notes[i],
              selectable: true,
            ),
          ),
        );
      },
    );
  }
}
