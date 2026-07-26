// 聊天列表组件 - ListView.builder 增量更新(D16)
import 'package:flutter/material.dart';

import '../../../data/models/client_message.dart';
import 'message_bubble.dart';

class ChatView extends StatefulWidget {
  final List<ClientMessage> messages;
  final void Function(String? pageId)? onNavigateToBoard;

  /// 已收藏消息 id 集合(Sprint 3.1)
  final Set<String> collectedIds;

  /// 点击星标回调
  final void Function(ClientMessage message)? onToggleFavorite;

  const ChatView({
    super.key,
    required this.messages,
    this.onNavigateToBoard,
    this.collectedIds = const {},
    this.onToggleFavorite,
  });

  @override
  State<ChatView> createState() => _ChatViewState();
}

class _ChatViewState extends State<ChatView> {
  final _scrollController = ScrollController();
  bool _autoScroll = true;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(() {
      // 用户手动上滑时停止自动滚动
      final max = _scrollController.position.maxScrollExtent;
      final current = _scrollController.position.pixels;
      if (max - current > 100) {
        if (_autoScroll) setState(() => _autoScroll = false);
      } else {
        if (!_autoScroll) setState(() => _autoScroll = true);
      }
    });
  }

  @override
  void didUpdateWidget(covariant ChatView oldWidget) {
    super.didUpdateWidget(oldWidget);
    // 新消息到达时自动滚动到底部
    if (widget.messages.length != oldWidget.messages.length && _autoScroll) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());
    } else if (widget.messages.isNotEmpty &&
        oldWidget.messages.isNotEmpty &&
        widget.messages.last != oldWidget.messages.last &&
        _autoScroll) {
      // 最后一条消息内容更新(流式追加)也滚动
      WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());
    }
  }

  void _scrollToBottom() {
    if (!_scrollController.hasClients) return;
    _scrollController.animateTo(
      _scrollController.position.maxScrollExtent,
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOut,
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.messages.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.chat_bubble_outline, size: 64, color: Colors.grey),
              SizedBox(height: 16),
              Text('开始一段新的对话', style: TextStyle(color: Colors.grey)),
              SizedBox(height: 8),
              Text(
                '试试问我:\n"帮我画一个函数图象"\n"解释一下勾股定理"',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey, fontSize: 13),
              ),
            ],
          ),
        ),
      );
    }
    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: widget.messages.length,
      itemBuilder: (context, i) {
        final msg = widget.messages[i];
        return MessageBubble(
          message: msg,
          onNavigateToBoard: widget.onNavigateToBoard,
          collected: widget.collectedIds.contains(msg.id),
          onToggleFavorite: widget.onToggleFavorite == null
              ? null
              : () => widget.onToggleFavorite!(msg),
        );
      },
    );
  }
}
