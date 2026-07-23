// LLM 客户端 - OpenAI 兼容 SSE 流式调用(D34: dio ResponseType.stream)
// 替代后端 litellm,直调 OpenAI Chat Completions
// D29: 仅支持 OpenAI 兼容 API
import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';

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
      receiveTimeout: const Duration(minutes: 5),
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
    String buffer = '';

    // 用 utf8.decoder transform 流,自动处理多字节字符跨 chunk 边界
    await for (final chunk in stream.transform(utf8.decoder)) {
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

  /// 非流式调用,生成对话标题(替代原版 title.ts)
  static const _titleSystemPrompt =
      'You are a helpful assistant that generates a title for a chat. '
      'You will be given a user input, you **SHOULD ONLY** output the title, no other text. '
      'The title **MUST LESS THAN 10 WORDS**.';

  Future<String> generateTitle(String userInput) async {
    final response = await _dio.post(
      '/chat/completions',
      data: {
        'model': model,
        'messages': [
          {'role': 'system', 'content': _titleSystemPrompt},
          {'role': 'user', 'content': userInput},
        ],
        'stream': false,
        'max_tokens': 50,
      },
    );
    final json = response.data as Map<String, dynamic>;
    final choices = json['choices'] as List?;
    if (choices == null || choices.isEmpty) return 'New Chat';
    final content = choices[0]['message']?['content'] as String?;
    if (content == null) return 'New Chat';
    return content.trim().replaceAll('"', '').replaceAll("'", '');
  }
}
