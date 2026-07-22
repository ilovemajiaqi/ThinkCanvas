// 对话列表 Provider(改用 LocalDb,替代 ApiClient)
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/harness/local_db.dart';

final chatListProvider =
    StateNotifierProvider<ChatListNotifier, AsyncValue<List<Map<String, dynamic>>>>((ref) {
  return ChatListNotifier();
});

class ChatListNotifier extends StateNotifier<AsyncValue<List<Map<String, dynamic>>>> {
  ChatListNotifier() : super(const AsyncValue.loading()) {
    refresh();
  }

  Future<void> refresh() async {
    state = const AsyncValue.loading();
    try {
      final list = await localDb.listChats();
      state = AsyncValue.data(list);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<String?> createChat({String title = 'New Chat'}) async {
    try {
      final chat = await localDb.createChat(title: title);
      final current = state.valueOrNull ?? [];
      state = AsyncValue.data([chat, ...current]);
      return chat['id'] as String;
    } catch (e) {
      return null;
    }
  }

  Future<bool> deleteChat(String id) async {
    try {
      await localDb.deleteChat(id);
      final current = state.valueOrNull ?? [];
      state = AsyncValue.data(current.where((c) => c['id'] != id).toList());
      return true;
    } catch (e) {
      return false;
    }
  }

  void updateTitle(String id, String title) {
    final current = state.valueOrNull;
    if (current == null) return;
    state = AsyncValue.data([
      for (final c in current)
        if (c['id'] == id) {...c, 'title': title} else c,
    ]);
  }

  void updateStatus(String id, String status) {
    final current = state.valueOrNull;
    if (current == null) return;
    state = AsyncValue.data([
      for (final c in current)
        if (c['id'] == id) {...c, 'status': status} else c,
    ]);
  }
}
