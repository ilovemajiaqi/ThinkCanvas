// 会话搜索页(首页搜索功能补全)
// 按标题实时过滤本地会话,点击进入详情
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/think_canvas_tokens.dart';
import '../../data/models/chat.dart';
import '../../data/state/chat_list_provider.dart';
import '../../utils/relative_time.dart';
import 'chat_screen.dart';

class ChatSearchPage extends ConsumerStatefulWidget {
  const ChatSearchPage({super.key});

  @override
  ConsumerState<ChatSearchPage> createState() => _ChatSearchPageState();
}

class _ChatSearchPageState extends ConsumerState<ChatSearchPage> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final muted = isDark ? TcTokens.darkMutedForeground : TcTokens.mutedForeground;
    final chats = ref.watch(chatListProvider).valueOrNull ?? const [];
    final q = _query.trim();

    final results = q.isEmpty
        ? const <Map<String, dynamic>>[]
        : chats.where((c) {
            final title = (c['title'] as String? ?? '').toLowerCase();
            return title.contains(q.toLowerCase());
          }).toList();

    return Scaffold(
      appBar: AppBar(
        title: TextField(
          autofocus: true,
          onChanged: (v) => setState(() => _query = v),
          style: TextStyle(
            color: isDark ? TcTokens.darkForeground : TcTokens.foreground,
          ),
          decoration: InputDecoration(
            hintText: '搜索会话标题…',
            hintStyle: TextStyle(fontSize: 15, color: muted),
            border: InputBorder.none,
          ),
        ),
      ),
      body: q.isEmpty
          ? Center(
              child: Text(
                '输入关键词搜索你的会话',
                style: TextStyle(fontSize: 14, color: muted),
              ),
            )
          : results.isEmpty
              ? Center(
                  child: Text(
                    '未找到相关会话',
                    style: TextStyle(fontSize: 14, color: muted),
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  itemCount: results.length,
                  separatorBuilder: (_, _) => const Divider(height: 1),
                  itemBuilder: (context, i) {
                    final chat = ChatMeta.fromJson(results[i]);
                    return ListTile(
                      leading: Icon(
                        chat.status == 'running'
                            ? Icons.hourglass_top
                            : Icons.chat_bubble_outline,
                        color: TcTokens.primary,
                      ),
                      title: Text(
                        chat.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      subtitle: Text(
                        formatRelativeTime(parseIso(chat.updatedAt)),
                        style: TextStyle(fontSize: 12, color: muted),
                      ),
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => ChatScreen(chatId: chat.id),
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}
