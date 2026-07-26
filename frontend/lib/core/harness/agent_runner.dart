// Agent 运行时 - 协调 LLM 调用 + Block Parser + emit 回调
// 替代后端 core/agent.py + chat_service.py 的职责
// D35: 运行在主 isolate(对话量不大,无需 isolate 隔离)
// Sprint 修复:可中断流式(abort 立即取消订阅)+ 首块超时 + 重试 + 总时长上限,避免"一直思考中"
import 'dart:async';

import 'package:flutter/foundation.dart';

import 'block_parser.dart';
import 'llm_client.dart';
import 'prompts.dart';
import 'skills.dart';

typedef ActionEmitter = void Function(Map<String, dynamic> action);

/// 单次流式结果
enum _StreamOutcome { completed, aborted, error, timeout, loop }

class AgentRunner {
  final LlmClient llmClient;
  final List<Map<String, dynamic>> pages;
  final ActionEmitter emit;

  /// 学生档案摘要(Sprint 2.2:追加到系统提示,驱动按掌握度讲解;空则不注入)
  final String? profileSummary;

  /// 首块(首个内容)空闲超时:超过仍未收到任何内容 → 判定超时(可重试)
  final Duration firstContentTimeout;

  /// 总时长上限:整个生成超过该时长强制结束
  final Duration totalTimeout;

  /// 超时后最多尝试次数(含首次)
  final int maxAttempts;

  /// 重复输出护栏:连续 N 个 chunk 完全相同时判定死循环(D36)
  final int maxRepeatedChunks;

  /// 最大输出长度护栏:超过该字符数强制结束,避免无限输出(D36)
  final int maxOutputLength;

  bool _aborted = false;
  StreamSubscription<String>? _sub;
  Completer<_StreamOutcome>? _streamCompleter;
  Timer? _totalTimer;

  AgentRunner({
    required this.llmClient,
    required this.pages,
    required this.emit,
    this.profileSummary,
    this.firstContentTimeout = const Duration(seconds: 40),
    this.totalTimeout = const Duration(minutes: 2),
    this.maxAttempts = 2,
    this.maxRepeatedChunks = 30,
    this.maxOutputLength = 30000,
  });

  /// 停止生成:取消底层流订阅(即使流卡住也能立即中断)
  void abort() {
    _aborted = true;
    _streamCompleter?.complete(_StreamOutcome.aborted);
    _sub?.cancel();
  }

  /// 复习/出题会话触发正则:覆盖"出题/出一道综合练习题/来道题/复习/巩固/错题"等表达
  static final RegExp _reviewTrigger = RegExp(
    r'出.{0,8}题|来.{0,3}道题|复习|巩固|待巩固|错题',
  );

  /// 是否复习/出题会话:当前提问或历史用户消息含出题/复习意图
  bool _isReviewMode(String prompt, List<Map<String, dynamic>> contextMessages) {
    if (_reviewTrigger.hasMatch(prompt)) return true;
    for (final m in contextMessages) {
      if (m['role'] == 'user' &&
          (m['content']?.toString().contains(_reviewTrigger) ?? false)) {
        return true;
      }
    }
    return false;
  }

  /// 复习模式下提取"当前待解答的题目"(短期记忆锚定):
  /// 优先取第一条非空 assistant 消息(即 AI 出的那道题),
  /// 兜底取最近一条向学生提问的 assistant 消息(含问号/“需要我”)。
  String? _activeQuestion(List<Map<String, dynamic>> contextMessages) {
    String? fallback;
    for (final m in contextMessages) {
      if (m['role'] != 'assistant') continue;
      final c = (m['content'] as String? ?? '').trim();
      if (c.isEmpty) continue;
      // 第一条非空 assistant 即出题内容
      return c;
    }
    for (var i = contextMessages.length - 1; i >= 0; i--) {
      final m = contextMessages[i];
      if (m['role'] != 'assistant') continue;
      final c = (m['content'] as String? ?? '').trim();
      if (c.isEmpty) continue;
      fallback ??= c;
      if (c.contains('？') || c.contains('?') || c.contains('需要我')) {
        return c;
      }
    }
    return fallback;
  }

  /// 运行 Agent
  /// [prompt] 用户输入文本
  /// [imageDataUrls] 图片 data URL 列表(已压缩 base64)
  /// [contextMessages] LLM 上下文消息列表(会被修改,追加 user/assistant 消息)
  /// 返回完整 assistant 文本
  Future<String> run(
    String prompt,
    List<String> imageDataUrls,
    List<Map<String, dynamic>> contextMessages,
  ) async {
    _aborted = false;

    // 1. 构造 user message
    Map<String, dynamic> userMessage;
    if (imageDataUrls.isEmpty) {
      userMessage = {'role': 'user', 'content': prompt};
    } else {
      final content = <Map<String, dynamic>>[
        {'type': 'text', 'text': prompt},
        for (final url in imageDataUrls)
          {'type': 'image_url', 'image_url': {'url': url}},
      ];
      userMessage = {'role': 'user', 'content': content};
    }

    // 2. 拼装完整 messages(注入档案摘要 + 任务 skill,仅影响系统消息内容)
    final isReview = _isReviewMode(prompt, contextMessages);
    final skills = detectSkillsWithLimit(prompt, contextMessages);
    final systemMessage = {
      'role': 'system',
      'content': buildSystemPrompt(
        profileSummary: profileSummary,
        reviewMode: isReview,
        skillFragments: [
          for (final s in skills) s.promptFragment,
        ],
      ),
    };
    final messages = <Map<String, dynamic>>[
      systemMessage,
      ...contextMessages,
    ];
    // 复习模式:把"当前待解答的题目"作为独立 system 消息紧贴用户输入,
    // 比拼在 system prompt 尾部权重更高,防止 AI 忘记自己出的题
    if (isReview) {
      final question = _activeQuestion(contextMessages);
      if (question != null && question.trim().isNotEmpty) {
        messages.add({
          'role': 'system',
          'content':
              '## 当前待解答的题目(必须围绕这道题解答,不要忘记、不要重新出题)\n$question',
        });
      }
    }
    messages.add(userMessage);

    // 3. 创建 BlockParser
    final parser = BlockParser(pages: pages, emit: emit);

    // 4. 流式调用:可中断 + 首块超时重试 + 总时长上限
    final fullText = StringBuffer();
    _totalTimer = Timer(totalTimeout, () {
      if (!_aborted) {
        _streamCompleter?.complete(_StreamOutcome.timeout);
        _sub?.cancel();
      }
    });
    try {
      final outcome = await _stream(messages, parser, fullText);
      if (outcome == _StreamOutcome.aborted) {
        // 用户中止:保留已生成内容,截断的 assistant 不进入上下文
        contextMessages.add(userMessage);
        debugPrint('[LLMFull][aborted] ${fullText.toString().replaceAll('\n', '\\n')}');
        emit({'type': 'end', 'options': {}});
        return fullText.toString();
      }
      debugPrint('[LLMFull] ${fullText.toString().replaceAll('\n', '\\n').replaceAll('```', '<FENCE>')}');
      if (outcome != _StreamOutcome.completed) {
        // 超时/失败/死循环:错误卡片 + end,不提交消息进上下文(重试可重发)
        final msg = switch (outcome) {
          _StreamOutcome.timeout => 'AI 响应超时,请重试',
          _StreamOutcome.loop => 'AI 回复异常(检测到重复输出),请重试',
          _StreamOutcome.error => 'AI 响应失败,请重试',
          _ => 'AI 响应失败,请重试',
        };
        emit({
          'type': 'error',
          'options': {'message': msg},
        });
        emit({'type': 'end', 'options': {}});
        return fullText.toString();
      }
    } finally {
      _totalTimer?.cancel();
      _totalTimer = null;
    }

    // 5. 流成功结束,把 user + assistant 追加到 context
    contextMessages.add(userMessage);
    if (fullText.isNotEmpty) {
      contextMessages.add({
        'role': 'assistant',
        'content': fullText.toString(),
      });
    }

    // 6. 发射 end action
    emit({'type': 'end', 'options': {}});

    return fullText.toString();
  }

  /// 流式调用:首块空闲超时自动重试(最多 [maxAttempts] 次),可被 abort() 中断
  Future<_StreamOutcome> _stream(
    List<Map<String, dynamic>> messages,
    BlockParser parser,
    StringBuffer fullText,
  ) async {
    for (var attempt = 0; attempt < maxAttempts; attempt++) {
      if (_aborted) return _StreamOutcome.aborted;
      final outcome = await _streamOnce(messages, parser, fullText);
      if (_aborted) return _StreamOutcome.aborted;
      if (outcome != _StreamOutcome.timeout) return outcome;
      // 超时:若已收到内容则不再重试;否则重试
      if (fullText.isNotEmpty) return _StreamOutcome.timeout;
      debugPrint('[Agent] 首块超时,重试 ${attempt + 2}/$maxAttempts');
    }
    return _StreamOutcome.timeout;
  }

  Future<_StreamOutcome> _streamOnce(
    List<Map<String, dynamic>> messages,
    BlockParser parser,
    StringBuffer fullText,
  ) async {
    final completer = Completer<_StreamOutcome>();
    _streamCompleter = completer;
    Timer? idleTimer;
    var hasFirst = false;
    var repeatedChunks = 0;
    String? lastChunk;
    late StreamSubscription<String> sub;

    void finish(_StreamOutcome o) {
      if (completer.isCompleted) return;
      completer.complete(o);
    }

    sub = llmClient.streamChat(messages).listen(
      (chunk) {
        if (_aborted || completer.isCompleted) return;
        // 收到首个内容块后,空闲计时器使命结束
        if (!hasFirst) {
          hasFirst = true;
          idleTimer?.cancel();
          idleTimer = null;
        }
        // 死循环护栏:连续相同 chunk 超过阈值 → 判定为重复输出
        if (chunk == lastChunk) {
          repeatedChunks++;
          if (repeatedChunks >= maxRepeatedChunks) {
            debugPrint('[Agent] 检测到重复输出,终止本轮');
            finish(_StreamOutcome.loop);
            sub.cancel();
            return;
          }
        } else {
          repeatedChunks = 0;
          lastChunk = chunk;
        }
        fullText.write(chunk);
        // 输出长度护栏:超过阈值强制结束(视为已完成,保留已有内容)
        if (fullText.length >= maxOutputLength) {
          debugPrint('[Agent] 输出超长,强制结束');
          finish(_StreamOutcome.completed);
          sub.cancel();
          return;
        }
        debugPrint('[LLMChunk] ${chunk.replaceAll('\n', '\\n').replaceAll('```', '<FENCE>').replaceAll('~~~', '<TILDE>')}');
        parser.handle({
          'type': 'text',
          'options': {'text': chunk},
        });
      },
      onError: (e) {
        finish(e is TimeoutException ? _StreamOutcome.timeout : _StreamOutcome.error);
      },
      onDone: () => finish(_StreamOutcome.completed),
      cancelOnError: false,
    );
    _sub = sub;

    // 首块空闲超时:收到第一个内容块后取消
    idleTimer = Timer(firstContentTimeout, () {
      if (!completer.isCompleted) {
        unawaited(sub.cancel());
        finish(_StreamOutcome.timeout);
      }
    });

    final outcome = await completer.future;
    idleTimer?.cancel();
    _sub = null;
    _streamCompleter = null;
    return outcome;
  }
}
