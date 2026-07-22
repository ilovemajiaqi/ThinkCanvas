// 对话列表页 - App 启动首页
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/chat.dart';
import '../../data/state/chat_list_provider.dart';
import '../widgets/common/empty_state.dart';
import 'chat_screen.dart';
import 'settings_screen.dart';

class ChatListScreen extends ConsumerWidget {
  const ChatListScreen({super.key});

  Future<void> _createChat(BuildContext context, WidgetRef ref) async {
    final id = await ref.read(chatListProvider.notifier).createChat();
    if (id == null) return;
    if (context.mounted) {
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => ChatScreen(chatId: id)),
      );
    }
  }

  void _openChat(BuildContext context, String chatId) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => ChatScreen(chatId: chatId)),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final listAsync = ref.watch(chatListProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('ThinkCanvas'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const SettingsScreen()),
            ),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.read(chatListProvider.notifier).refresh(),
        child: listAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => EmptyState(
            icon: Icons.error_outline,
            title: '加载失败',
            subtitle: e.toString(),
            actionText: '重试',
            onAction: () => ref.read(chatListProvider.notifier).refresh(),
          ),
          data: (list) {
            if (list.isEmpty) {
              return EmptyState(
                icon: Icons.chat_bubble_outline,
                title: '还没有对话',
                subtitle: '点击右下角 + 开始你的第一次对话',
                actionText: '新建对话',
                onAction: () => _createChat(context, ref),
              );
            }
            return ListView.separated(
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: list.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (context, i) {
                final chat = ChatMeta.fromJson(list[i]);
                return _ChatTile(
                  chat: chat,
                  onTap: () => _openChat(context, chat.id),
                  onDelete: () async {
                    final ok = await ref
                        .read(chatListProvider.notifier)
                        .deleteChat(chat.id);
                    if (ok && context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('已删除')),
                      );
                    }
                  },
                );
              },
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _createChat(context, ref),
        icon: const Icon(Icons.add),
        label: const Text('新对话'),
      ),
    );
  }
}

class _ChatTile extends StatelessWidget {
  final ChatMeta chat;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const _ChatTile({
    required this.chat,
    required this.onTap,
    required this.onDelete,
  });

  String _formatDate(String? iso) {
    if (iso == null) return '';
    try {
      final dt = DateTime.parse(iso).toLocal();
      final now = DateTime.now();
      final hh = dt.hour.toString().padLeft(2, '0');
      final mm = dt.minute.toString().padLeft(2, '0');
      if (dt.year == now.year && dt.month == now.month && dt.day == now.day) {
        return '今天 $hh:$mm';
      }
      final mo = dt.month.toString().padLeft(2, '0');
      final d = dt.day.toString().padLeft(2, '0');
      return '$mo-$d $hh:$mm';
    } catch (_) {
      return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: Key(chat.id),
      direction: DismissDirection.endToStart,
      background: Container(
        color: Theme.of(context).colorScheme.error,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        child: Icon(Icons.delete, color: Theme.of(context).colorScheme.onError),
      ),
      onDismissed: (_) => onDelete(),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: chat.status == 'running'
              ? Theme.of(context).colorScheme.primaryContainer
              : Theme.of(context).colorScheme.surfaceContainerHighest,
          child: Icon(
            chat.status == 'running' ? Icons.hourglass_top : Icons.chat,
            color: chat.status == 'running'
                ? Theme.of(context).colorScheme.primary
                : Theme.of(context).colorScheme.outline,
          ),
        ),
        title: Text(
          chat.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Text(
          _formatDate(chat.updatedAt),
          style: Theme.of(context).textTheme.bodySmall,
        ),
        trailing: chat.status == 'running'
            ? Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary,
                  shape: BoxShape.circle,
                ),
              )
            : null,
        onTap: onTap,
      ),
    );
  }
}
