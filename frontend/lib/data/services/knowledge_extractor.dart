// 知识点提取服务(Sprint 1.1-1.5)
// 会话结束后非流式调用 LLM 提取 [{"topic","mastery"}],归一化后合并入档案
// 失败/超时重试最多 1 次,仍失败则跳过,不影响主流程
import 'dart:async';
import 'dart:convert';

import '../models/mastery_level.dart';
import '../repositories/profile_repository.dart';
import '../../utils/topic_namespace.dart';

/// LLM 非流式调用抽象(生产传 LlmClient.completeChat;单测注入 mock)
typedef NonStreamLlm = Future<String> Function(
    List<Map<String, dynamic>> messages);

/// 提取出的单个知识点
class ExtractedKnowledge {
  final String topic;
  final MasteryLevel mastery;

  const ExtractedKnowledge(this.topic, this.mastery);
}

class KnowledgeExtractor {
  final NonStreamLlm _llm;
  final ProfileRepository _profile;

  static const int _maxRetries = 1;
  static const Duration _timeout = Duration(seconds: 60);
  static const int _maxMessages = 12;
  static const int _maxContentChars = 1500;

  KnowledgeExtractor({
    required NonStreamLlm llm,
    ProfileRepository? profile,
  })  : _llm = llm,
        _profile = profile ?? ProfileRepository();

  /// 从会话上下文提取并合并知识点;返回本次提取的条目(可能为空)
  /// 永不抛出:LLM 失败/解析失败/超时均静默降级
  Future<List<ExtractedKnowledge>> extractAndMerge(
    List<Map<String, dynamic>> contextMessages,
  ) async {
    final trimmed = _trimConversation(contextMessages);
    if (trimmed.isEmpty) return const [];

    String? raw;
    for (var attempt = 0; attempt <= _maxRetries; attempt++) {
      try {
        raw = await _llm(trimmed).timeout(_timeout);
        break;
      } catch (_) {
        raw = null;
        if (attempt == _maxRetries) return const []; // 连续失败,跳过
      }
    }

    final items = parseExtraction(raw ?? '');
    if (items.isEmpty) return const [];

    // 完全匹配去重 + 统一命名空间合并
    final seen = <String>{};
    for (final item in items) {
      if (!seen.add(item.topic)) continue; // 去重
      await _profile.recordStudySession(item.topic, newMastery: item.mastery);
    }
    return items;
  }

  /// 压缩会话:保留最近 N 条,单条内容截断
  List<Map<String, dynamic>> _trimConversation(
    List<Map<String, dynamic>> messages,
  ) {
    final recent = messages.length > _maxMessages
        ? messages.sublist(messages.length - _maxMessages)
        : messages;
    final result = <Map<String, dynamic>>[];
    for (final m in recent) {
      final role = m['role'];
      final content = m['content'];
      if (role == null || content == null) continue;
      var text = content.toString();
      if (text.length > _maxContentChars) {
        text = text.substring(0, _maxContentChars);
      }
      result.add({'role': role, 'content': text});
    }
    return result;
  }
}

/// 解析 LLM 输出为知识点列表(容错:剥 json fence/前后文本/坏 JSON 返回空)
List<ExtractedKnowledge> parseExtraction(String raw) {
  final items = <ExtractedKnowledge>[];
  if (raw.trim().isEmpty) return items;
  try {
    var text = raw.trim();
    // 剥 ```json ... ``` 代码块
    final fence = RegExp(r'```(?:json)?\s*([\s\S]*?)```');
    final fenceMatch = fence.firstMatch(text);
    if (fenceMatch != null) {
      text = fenceMatch.group(1)!.trim();
    }
    final start = text.indexOf('[');
    final end = text.lastIndexOf(']');
    if (start == -1 || end == -1 || end <= start) return items;
    final decoded = jsonDecode(text.substring(start, end + 1));
    if (decoded is! List) return items;
    for (final e in decoded) {
      if (e is! Map) continue;
      final topic = normalizeTopic(e['topic']?.toString() ?? '');
      if (topic.isEmpty) continue;
      final mastery = MasteryLevelX.fromWireValue(e['mastery']?.toString());
      items.add(ExtractedKnowledge(topic, mastery));
    }
  } catch (_) {
    return const [];
  }
  return items;
}
