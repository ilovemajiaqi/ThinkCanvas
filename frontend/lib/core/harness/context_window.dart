// 会话内上下文管理:token 估算 + 滑窗 + 摘要压缩(D36)
// 目标:长会话不把全量历史直接发给 LLM,防止超出窗口后早期信息丢失/报错。
// 策略(决策锁:保守 60k token,超窗才压缩,一次压缩永久生效):
// 1. 估算全部消息 token,未超阈值 → 原样返回(零额外调用)。
// 2. 超窗 → 滑窗:保留最近 N 轮(user+assistant 对)+ 首条用户原问题。
// 3. 窗口外消息调 LLM 非流式压缩为一条 <会话摘要>(system 角色),替换被裁历史。
// 4. 压缩 LLM 失败/超时 → 纯滑窗截断(丢最早),不报错、不影响主流程。
import 'dart:async';

/// 纯函数 token 估算(保守估算,可单测)
/// 中文 ≈ 1.5 token/字,英文/数字 ≈ 1 token/4 字符,其余按字符数/4。
int estimateTokens(String text) {
  if (text.isEmpty) return 0;
  var tokens = 0;
  var cjk = 0;
  for (final rune in text.runes) {
    if (rune >= 0x4E00 && rune <= 0x9FFF) {
      cjk++;
    }
  }
  final nonCjk = text.length - cjk;
  tokens = (cjk * 1.5).round() + (nonCjk / 4).ceil();
  return tokens < 1 ? 1 : tokens;
}

/// 估算消息列表的 token 总量(含 system/user/assistant 头部开销,保守 +1/message)
int estimateMessagesTokens(List<Map<String, dynamic>> messages) {
  var total = messages.length; // 每消息固定开销
  for (final m in messages) {
    final content = m['content'];
    if (content is String) {
      total += estimateTokens(content);
    } else if (content is List) {
      for (final part in content) {
        if (part is Map<String, dynamic>) {
          final text = part['text'];
          if (text is String) total += estimateTokens(text);
        } else if (part is String) {
          total += estimateTokens(part);
        }
      }
    }
  }
  return total;
}

/// LLM 非流式调用抽象(生产传 LlmClient.completeChat;单测注入 mock)
typedef CompressLlm = Future<String> Function(
    List<Map<String, dynamic>> messages);

/// 摘要压缩 Prompt:要求 LLM 输出会话要点,保留数学符号/结论,拒绝编造
const String contextSummarySystemPrompt = r'''
You are a conversation summarizer for a STEM tutoring app. Condense the OLD part of a tutoring conversation into a compact factual summary.

Rules:
1. Output plain text only. No JSON, no code fences, no markdown headers.
2. Preserve: the original question(s), key conclusions, formulas/concepts covered (use LaTeX where appropriate), and any unresolved follow-ups.
3. Keep it under 400 characters. Prefer dense bullet-like lines separated by newlines.
4. Only summarize what is actually present. Do NOT invent content, theorems, or answers.
5. End with a line: [历史会话摘要,非本轮对话] to remind the tutor this is condensed history.
''';

class ContextCompressor {
  /// token 阈值:超过则触发压缩(保守 60k,适配大多数 BYOK 模型)
  final int maxTokens;

  /// 滑窗保留的最近轮数(每轮 = 1 条 user + 1 条 assistant)
  final int recentRounds;

  /// 单条消息内容最大字符数(滑窗截断用)
  final int maxContentChars;

  /// 压缩调用的 LLM(可注入 mock)
  final CompressLlm llm;

  /// 摘要 LLM 调用超时
  final Duration summaryTimeout;

  ContextCompressor({
    required this.llm,
    this.maxTokens = 60000,
    this.recentRounds = 6,
    this.maxContentChars = 8000,
    this.summaryTimeout = const Duration(seconds: 45),
  });

  /// 对消息列表执行"超窗才压缩"。
  /// 返回处理后的新列表(不修改入参)。
  /// 未超窗 → 返回原列表;超窗 → 滑窗 + 摘要替换;压缩失败 → 纯滑窗。
  /// 永不抛出。
  Future<List<Map<String, dynamic>>> compressIfNeeded(
    List<Map<String, dynamic>> messages,
  ) async {
    if (messages.isEmpty) return messages;
    final total = estimateMessagesTokens(messages);
    if (total <= maxTokens) return messages;

    // 压缩失败也至少做滑窗截断,避免上下文超窗报错
    final trimmed = _slidingWindow(messages);
    if (trimmed.length == messages.length) return trimmed;

    final summary = await _trySummarize(messages);
    if (summary == null || summary.trim().isEmpty) return trimmed;

    // 摘要替换被裁历史:摘要置首(次位于 user 首问前),保留滑窗结果
    final summaryMsg = {
      'role': 'system',
      'content': '<会话摘要>\n$summary',
    };
    return [summaryMsg, ...trimmed];
  }

  /// 滑窗:保留最近 N 轮 + 首条用户原问题(作为会话锚点)
  List<Map<String, dynamic>> _slidingWindow(
    List<Map<String, dynamic>> messages,
  ) {
    if (messages.isEmpty) return messages;

    // 找出首条 user 消息作为锚点
    final anchorIdx = messages.indexWhere((m) => m['role'] == 'user');
    final anchor = anchorIdx == -1
        ? null
        : _truncate(messages[anchorIdx]);

    // 滑窗:从尾部向前收集 recentRounds 轮(user+assistant 交替)
    final tail = <Map<String, dynamic>>[];
    for (var i = messages.length - 1; i >= 0 && tail.length < recentRounds * 2; i--) {
      final role = messages[i]['role'];
      if (role != 'user' && role != 'assistant') continue;
      // 已锚定的首条 user 不重复收集
      if (anchorIdx != -1 && i == anchorIdx) continue;
      tail.insert(0, _truncate(messages[i]));
    }

    final result = <Map<String, dynamic>>[];
    if (anchor != null) result.add(anchor);
    result.addAll(tail);
    return result;
  }

  Map<String, dynamic> _truncate(Map<String, dynamic> m) {
    final content = m['content'];
    if (content is String && content.length > maxContentChars) {
      return {...m, 'content': content.substring(0, maxContentChars)};
    }
    return m;
  }

  /// 调 LLM 压缩被裁历史;失败/超时返回 null(走纯滑窗回退)
  Future<String?> _trySummarize(List<Map<String, dynamic>> messages) async {
    try {
      final msgs = [
        {'role': 'system', 'content': contextSummarySystemPrompt},
        {'role': 'user', 'content': _buildOldHistoryText(messages)},
      ];
      final text = await llm(msgs).timeout(summaryTimeout);
      return text.trim();
    } catch (_) {
      return null;
    }
  }

  /// 将全部历史(含角色前缀)转为纯文本供摘要;单条内容截断防超限
  String _buildOldHistoryText(List<Map<String, dynamic>> messages) {
    final sb = StringBuffer();
    for (final m in messages) {
      final role = m['role'];
      final content = m['content'];
      if (role == null || content == null) continue;
      var text = content.toString();
      if (text.length > maxContentChars) {
        text = text.substring(0, maxContentChars);
      }
      sb.writeln('[$role] $text');
    }
    return sb.toString();
  }
}
