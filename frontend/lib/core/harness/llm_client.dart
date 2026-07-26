// LLM 客户端 - OpenAI 兼容 SSE 流式调用(D34: dio ResponseType.stream)
// 替代后端 litellm,直调 OpenAI Chat Completions
// D29: 仅支持 OpenAI 兼容 API
import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

class LlmException implements Exception {
  final int statusCode;
  final String message;
  LlmException(this.statusCode, this.message);

  @override
  String toString() => 'LlmException($statusCode): $message';
}

class LlmClient {
  final String apiKey;
  final String baseURL;
  final String model;

  late final Dio _dio;

  LlmClient({
    required this.apiKey,
    String? baseURL,
    String? model,
  })  : baseURL = baseURL ?? 'https://api.openai.com/v1',
        model = model ?? 'gpt-4o-mini' {
    _dio = Dio(BaseOptions(
      baseUrl: this.baseURL,
      connectTimeout: const Duration(seconds: 30),
      // 收窄接收超时:避免 LLM 卡住导致"一直思考中"(总时长由 AgentRunner 再兜底)
      receiveTimeout: const Duration(seconds: 90),
      headers: {
        'Authorization': 'Bearer $apiKey',
        'Content-Type': 'application/json',
      },
    ));
  }

  /// 流式调用 Chat Completions
  /// 返回 token 流(每个元素是一个 delta content 字符串)
  Stream<String> streamChat(List<Map<String, dynamic>> messages) async* {
    final response = await _dio.post(
      '/chat/completions',
      data: {
        'model': model,
        'messages': messages,
        'stream': true,
      },
      options: Options(responseType: ResponseType.stream),
    );

    // dio 实际返回 Stream<Uint8List>,用 cast<List<int>> 做安全元素级转换
    // (Uint8List 是 List<int> 子类型,cast 无运行时开销;as 不做元素级转换会导致泛型不匹配)
    final stream = response.data.stream.cast<List<int>>();

    // 流空闲超时:任何字节间隔超过 40s 视为连接卡死 → 抛 TimeoutException
    // 由 AgentRunner 捕获并重试/报错,避免"一直思考中不回复"
    final idleStream = stream.transform(utf8.decoder).timeout(
      const Duration(seconds: 40),
      onTimeout: (sink) {
        sink.addError(TimeoutException('LLM 响应空闲超时(40s 无数据)'));
      },
    );
    String buffer = '';

    // 用 utf8.decoder transform 流,自动处理多字节字符跨 chunk 边界
    await for (final chunk in idleStream) {
      buffer += chunk;
      // SSE 以 \n\n 分隔事件
      while (buffer.contains('\n\n')) {
        final idx = buffer.indexOf('\n\n');
        final event = buffer.substring(0, idx);
        buffer = buffer.substring(idx + 2);
        final data = _parseSseData(event);
        if (data == null) continue;
        if (data == '[DONE]') return;
        final content = _extractDeltaContent(data);
        if (content != null && content.isNotEmpty) {
          yield content;
        }
      }
    }
  }

  /// 解析 SSE data 行
  String? _parseSseData(String event) {
    for (final line in event.split('\n')) {
      if (line.startsWith('data: ')) {
        return line.substring(6);
      }
      if (line.startsWith('data:')) {
        return line.substring(5);
      }
    }
    return null;
  }

  /// 从 SSE data JSON 提取 delta content
  String? _extractDeltaContent(String data) {
    try {
      final json = jsonDecode(data) as Map<String, dynamic>;
      final choices = json['choices'] as List?;
      if (choices == null || choices.isEmpty) return null;
      final delta = choices[0]['delta'] as Map<String, dynamic>?;
      return delta?['content'] as String?;
    } catch (_) {
      return null;
    }
  }

  /// 非流式调用 Chat Completions,返回完整文本(供后处理/提取等使用)
  /// 容错:content 可能是字符串或多模态 parts 数组;推理模型 content 为空时回退 reasoning_content
  /// 若带 max_tokens 被服务拒绝(4xx),自动去掉该参数重试一次
  Future<String> completeChat(
    List<Map<String, dynamic>> messages, {
    int? maxTokens,
  }) async {
    try {
      return await _postComplete(messages, maxTokens: maxTokens);
    } on DioException catch (e) {
      final code = e.response?.statusCode;
      if (maxTokens != null && code != null && code >= 400 && code < 500) {
        return await _postComplete(messages, maxTokens: null);
      }
      rethrow;
    }
  }

  Future<String> _postComplete(
    List<Map<String, dynamic>> messages, {
    int? maxTokens,
  }) async {
    final response = await _dio.post(
      '/chat/completions',
      data: {
        'model': model,
        'messages': messages,
        'stream': false,
        'max_tokens': ?maxTokens,
      },
    );
    final json = response.data as Map<String, dynamic>;
    final choices = json['choices'] as List?;
    if (choices == null || choices.isEmpty) return '';
    final message = choices[0]['message'] as Map<String, dynamic>?;
    if (message == null) return '';
    final text = extractContentText(message['content']);
    if (text.trim().isNotEmpty) return text.trim();
    // 推理模型:content 为 null,文本在 reasoning_content
    final reasoning = extractContentText(message['reasoning_content']);
    return reasoning.trim();
  }

  /// 从字符串或多模态 parts 数组提取纯文本(纯函数,可单测)
  static String extractContentText(Object? content) {
    if (content == null) return '';
    if (content is String) return content;
    if (content is List) {
      final sb = StringBuffer();
      for (final part in content) {
        if (part is Map<String, dynamic>) {
          if (part['text'] != null) sb.write(part['text'].toString());
        } else if (part is String) {
          sb.write(part);
        }
      }
      return sb.toString();
    }
    return content.toString();
  }

  /// 非流式调用,生成对话标题(替代原版 title.ts)
  static const _titleSystemPrompt =
      'You are a helpful assistant that generates a title for a chat. '
      'You will be given a user input, you **SHOULD ONLY** output the title, no other text. '
      'The title **MUST LESS THAN 10 WORDS**.';

  Future<String> generateTitle(String userInput) async {
    // 不传 max_tokens:部分 OpenAI 兼容服务会拒绝该参数,导致标题生成失败
    try {
      final content = await completeChat(
        [
          {'role': 'system', 'content': _titleSystemPrompt},
          {'role': 'user', 'content': userInput},
        ],
      );
      if (content.isNotEmpty) {
        final title = content.replaceAll('"', '').replaceAll("'", '');
        if (title.isNotEmpty) return title;
      }
    } catch (e) {
      debugPrint('[TitleGen] LLM 失败,使用启发式标题: $e');
    }
    // 启发式回退:取用户输入前 20 个有效字符,保证列表标题不再停留在 "New Chat"
    return fallbackTitle(userInput);
  }

  /// 启发式标题:用户输入前 20 字符(压缩空白,纯函数可单测)
  static String fallbackTitle(String userInput) {
    final trimmed = userInput.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (trimmed.isEmpty) return 'New Chat';
    return trimmed.length <= 20 ? trimmed : trimmed.substring(0, 20);
  }
}
