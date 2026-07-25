// 打开新会话的公共动作(复习入口/去复习共用)
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/state/chat_list_provider.dart';
import '../widgets/design/tc_modal.dart';
import 'chat_screen.dart';

/// 新建会话并跳转,可预填输入框([initialPrompt] 复习入口用)
/// 返回是否成功;创建失败时提示用户且不改动原数据(PRD 6.2.6 / Sprint 3.6)
Future<bool> openNewChat(
  BuildContext context,
  WidgetRef ref, {
  String? initialPrompt,
}) async {
  final id = await ref.read(chatListProvider.notifier).createChat();
  if (id == null) {
    if (context.mounted) {
      tcToast(context, '创建会话失败');
    }
    return false;
  }
  if (!context.mounted) return true;
  Navigator.of(context).push(
    MaterialPageRoute(
      builder: (_) => ChatScreen(chatId: id, initialPrompt: initialPrompt),
    ),
  );
  return true;
}
