// 对话详情 Provider(核心:D16 增量更新 + 本地 Agent 运行)
// 合并原 chat_detail_provider + websocket_provider 职责
// 直接调用 AgentRunner,无 WS 中转
import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../core/harness/agent_runner.dart';
import '../../core/harness/local_db.dart';
import '../../core/harness/llm_client.dart';
import '../models/client_message.dart';
import '../models/page.dart' as models;
import '../services/camera_service.dart';
import 'chat_list_provider.dart';
import 'settings_provider.dart';

const _uuid = Uuid();

class ChatDetailState {
  final List<models.Page> pages;
  final List<ClientMessage> messages;
  final List<Map<String, dynamic>> contextMessages; // LLM 上下文
  final bool isRunning;
  final String? error;

  const ChatDetailState({
    this.pages = const [],
    this.messages = const [],
    this.contextMessages = const [],
    this.isRunning = false,
    this.error,
  });

  ChatDetailState copyWith({
    List<models.Page>? pages,
    List<ClientMessage>? messages,
    List<Map<String, dynamic>>? contextMessages,
    bool? isRunning,
    String? error,
  }) {
    return ChatDetailState(
      pages: pages ?? this.pages,
      messages: messages ?? this.messages,
      contextMessages: contextMessages ?? this.contextMessages,
      isRunning: isRunning ?? this.isRunning,
      error: error,
    );
  }
}

final chatDetailProvider = StateNotifierProvider.family<
    ChatDetailNotifier, AsyncValue<ChatDetailState>, String>((ref, chatId) {
  return ChatDetailNotifier(ref, chatId);
});

class ChatDetailNotifier extends StateNotifier<AsyncValue<ChatDetailState>> {
  final Ref _ref;
  final String chatId;
  AgentRunner? _runner;

  ChatDetailNotifier(this._ref, this.chatId) : super(const AsyncValue.loading()) {
    load();
  }

  /// 从本地 DB 加载
  Future<void> load() async {
    state = const AsyncValue.loading();
    try {
      final chat = await localDb.getChat(chatId);
      if (chat == null) {
        state = AsyncValue.error('Chat not found', StackTrace.current);
        return;
      }
      final pagesRaw = (chat['pages'] as List? ?? []).cast<Map<String, dynamic>>();
      final pages = pagesRaw.map((p) => models.Page.fromJson(p)).toList();
      final messagesRaw = (chat['messages'] as List? ?? []).cast<Map<String, dynamic>>();
      final messages = messagesRaw.map((m) => parseClientMessage(m)).toList();
      final context = (chat['context'] as Map<String, dynamic>?) ?? {};
      final contextMessages =
          ((context['agent'] as List?) ?? []).cast<Map<String, dynamic>>();
      state = AsyncValue.data(ChatDetailState(
        pages: pages,
        messages: messages,
        contextMessages: contextMessages,
        isRunning: chat['status'] == 'running',
      ));
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  /// 发送用户输入(触发本地 Agent 运行)
  Future<void> sendUserInput(String prompt, List<ProcessedImage> images) async {
    final current = state.valueOrNull;
    if (current == null || current.isRunning) return;

    // 获取 BYOK 配置
    final byok = _ref.read(byokProvider).valueOrNull;
    if (byok == null) {
      state = AsyncValue.data(current.copyWith(error: '请先配置 API Key'));
      return;
    }

    // 立即添加 UserMessage 到 UI(thumbnail 用 base64 字符串,可 JSON 序列化)
    final imageDataUrls = images.map((img) => img.dataUrl).toList();
    final imageThumbnailsBase64 =
        images.map((img) => base64Encode(img.thumbnailBytes)).toList();
    final newMessages = List<ClientMessage>.from(current.messages);
    newMessages.add(UserMessage(
      id: _uuid.v4(),
      text: prompt,
      resources: imageThumbnailsBase64
          .map((b64) => <String, dynamic>{'thumbnail': b64})
          .toList(),
    ));

    state = AsyncValue.data(current.copyWith(
      messages: newMessages,
      isRunning: true,
      error: null,
    ));

    // 创建 LLM 客户端 + Agent Runner
    final llmClient = LlmClient(
      apiKey: byok.apiKey,
      baseURL: byok.baseURL,
      model: byok.model,
    );

    // pages 用可变 List<Map> 供 BlockParser 操作(直接用原始 Map 结构,因 steps 是 List<Map>)
    final pagesRaw = <Map<String, dynamic>>[
      for (final p in current.pages)
        {
          'id': p.id,
          'title': p.title,
          'type': p.type,
          'steps': p.steps,
        }
    ];

    _runner = AgentRunner(
      llmClient: llmClient,
      pages: pagesRaw,
      emit: _applyAction,
    );

    // 更新状态为 running
    await localDb.updateStatus(chatId, 'running');
    _ref.read(chatListProvider.notifier).updateStatus(chatId, 'running');

    // 运行 Agent(异步,流式更新通过 _applyAction)
    final contextMsgs = List<Map<String, dynamic>>.from(current.contextMessages);
    final isFirstMessage = current.contextMessages.isEmpty;
    try {
      await _runner!.run(prompt, imageDataUrls, contextMsgs);
    } catch (e) {
      _applyAction({
        'type': 'error',
        'options': {'message': e.toString()},
      });
    }

    // 持久化到本地 DB(用 finalState.pages 而非 pagesRaw,确保存的是 UI 最终状态)
    final finalState = state.valueOrNull;
    if (finalState != null) {
      debugPrint('[AgentDebug] pagesRaw.len=${pagesRaw.length} statePages.len=${finalState.pages.length}');
      for (final p in finalState.pages) {
        debugPrint('[AgentDebug] page ${p.id} type=${p.type} steps=${p.steps.length}');
      }
      await localDb.updateChat({
        'id': chatId,
        'pages': finalState.pages.map((p) => p.toJson()).toList(),
        'messages': finalState.messages.map((m) => _messageToJson(m)).toList(),
        'context': {'agent': contextMsgs},
        'status': 'pending',
      });
    }
    await localDb.updateStatus(chatId, 'pending');
    _ref.read(chatListProvider.notifier).updateStatus(chatId, 'pending');

    // 首次对话后异步生成标题
    if (isFirstMessage) {
      _generateTitle(llmClient, prompt);
    }
  }

  Future<void> _generateTitle(LlmClient llmClient, String prompt) async {
    try {
      final title = await llmClient.generateTitle(prompt);
      if (title.isNotEmpty && title != 'New Chat') {
        await localDb.updateTitle(chatId, title);
        _ref.read(chatListProvider.notifier).updateTitle(chatId, title);
      }
    } catch (e) {
      debugPrint('[TitleGen] failed: $e');
    }
  }

  /// 中止 Agent
  void abort() {
    _runner?.abort();
  }

  /// D16: 增量应用 action 到 UI
  /// 每次从 state 取最新值(避免 page-create 后 page-step 用旧 state 找不到 page)
  void _applyAction(Map<String, dynamic> action) {
    final type = action['type'] as String?;
    // DEBUG: 定位白板/笔记画不出来的根因
    debugPrint('[AgentAction] type=$type page=${action['page']}');
    switch (type) {
      case 'text':
        final current = state.valueOrNull;
        if (current != null) _applyText(current, action);
        break;
      case 'task':
        final current = state.valueOrNull;
        if (current != null) _applyTask(current, action);
        break;
      case 'task-complete':
        final current = state.valueOrNull;
        if (current != null) _applyTaskComplete(current, action);
        break;
      case 'page-create':
        final current = state.valueOrNull;
        if (current != null) _applyPageCreate(current, action);
        break;
      case 'note-append':
      case 'mermaid-update':
      case 'ggbscript-excute':
        final current = state.valueOrNull;
        if (current != null) _applyPageStep(current, action);
        break;
      case 'error':
        final current = state.valueOrNull;
        if (current != null) _applyError(current, action);
        break;
      case 'end':
        final current = state.valueOrNull;
        if (current != null) {
          state = AsyncValue.data(current.copyWith(isRunning: false, error: null));
        }
        break;
    }
  }

  void _applyText(ChatDetailState current, Map<String, dynamic> action) {
    final options = action['options'] as Map<String, dynamic>?;
    final text = options?['text'] as String? ?? '';
    debugPrint('[AgentDebug] _applyText len=${text.length} text="${text.length > 50 ? text.substring(0, 50) : text}"');
    final messages = List<ClientMessage>.from(current.messages);
    if (messages.isNotEmpty && messages.last is AgentMessage) {
      final last = messages.last as AgentMessage;
      messages[messages.length - 1] = last.copyWith(text: last.text + text);
    } else {
      messages.add(AgentMessage(id: _uuid.v4(), text: text));
    }
    state = AsyncValue.data(current.copyWith(messages: messages));
  }

  void _applyTask(ChatDetailState current, Map<String, dynamic> action) {
    final taskId = action['taskId'] as String;
    final taskType = action['taskType'] as String;
    final page = action['page'] as String?;
    final messages = List<ClientMessage>.from(current.messages);
    messages.add(DelayedMessage(
      type: taskType,
      id: _uuid.v4(),
      taskId: taskId,
      running: true,
      page: page,
    ));
    state = AsyncValue.data(current.copyWith(messages: messages));
  }

  void _applyTaskComplete(ChatDetailState current, Map<String, dynamic> action) {
    final taskId = action['taskId'] as String;
    final options = action['options'] as Map<String, dynamic>?;
    final content = options?['content'] as String? ?? '';
    final messages = List<ClientMessage>.from(current.messages);
    for (var i = messages.length - 1; i >= 0; i--) {
      if (messages[i] is DelayedMessage) {
        final dm = messages[i] as DelayedMessage;
        if (dm.taskId == taskId) {
          messages[i] = dm.copyWith(running: false, content: content);
          break;
        }
      }
    }
    state = AsyncValue.data(current.copyWith(messages: messages));
  }

  void _applyPageCreate(ChatDetailState current, Map<String, dynamic> action) {
    final options = action['options'] as Map<String, dynamic>?;
    final pageJson = options?['page'] as Map<String, dynamic>?;
    if (pageJson == null) return;
    final page = models.Page.fromJson(pageJson);
    final pages = List<models.Page>.from(current.pages);
    if (!pages.any((p) => p.id == page.id)) {
      pages.add(page);
    }
    final messages = List<ClientMessage>.from(current.messages);
    messages.add(PageCreateMessage(id: _uuid.v4(), page: page));
    state = AsyncValue.data(current.copyWith(pages: pages, messages: messages));
  }

  void _applyPageStep(ChatDetailState current, Map<String, dynamic> action) {
    final pageId = action['page'] as String?;
    if (pageId == null) return;
    final pages = List<models.Page>.from(current.pages);
    final idx = pages.indexWhere((p) => p.id == pageId);
    if (idx == -1) return;
    final steps = List<Map<String, dynamic>>.from(pages[idx].steps);
    steps.add(action);
    pages[idx] = pages[idx].copyWith(steps: steps);
    state = AsyncValue.data(current.copyWith(pages: pages));
  }

  void _applyError(ChatDetailState current, Map<String, dynamic> action) {
    final options = action['options'] as Map<String, dynamic>?;
    final message = options?['message'] as String? ?? '未知错误';
    final messages = List<ClientMessage>.from(current.messages);
    messages.add(ErrorMessage(id: _uuid.v4(), message: message));
    state = AsyncValue.data(current.copyWith(
      messages: messages,
      isRunning: false,
      error: message,
    ));
  }

  Map<String, dynamic> _messageToJson(ClientMessage m) {
    return switch (m) {
      UserMessage um => {
          'type': 'user',
          'id': um.id,
          'text': um.text,
          'resources': um.resources,
        },
      AgentMessage am => {
          'type': 'agent',
          'id': am.id,
          'text': am.text,
        },
      DelayedMessage dm => {
          'type': dm.type,
          'id': dm.id,
          'taskId': dm.taskId,
          'running': dm.running,
          'content': dm.content,
          if (dm.page != null) 'page': dm.page,
        },
      PageCreateMessage pm => {
          'type': 'page-create',
          'id': pm.id,
          'page': pm.page.toJson(),
        },
      ErrorMessage em => {
          'type': 'error',
          'id': em.id,
          'message': em.message,
        },
      _ => {'type': 'unknown', 'id': m.id},
    };
  }
}
