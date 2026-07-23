// Agent 运行时 - 协调 LLM 调用 + Block Parser + emit 回调
// 替代后端 core/agent.py + chat_service.py 的职责
// D35: 运行在主 isolate(对话量不大,无需 isolate 隔离)
import 'dart:async';

import 'package:flutter/foundation.dart';

import 'block_parser.dart';
import 'llm_client.dart';
import 'prompts.dart';

typedef ActionEmitter = void Function(Map<String, dynamic> action);

class AgentRunner {
  final LlmClient llmClient;
  final List<Map<String, dynamic>> pages;
  final ActionEmitter emit;

  bool _aborted = false;

  AgentRunner({
    required this.llmClient,
    required this.pages,
    required this.emit,
  });

  void abort() {
    _aborted = true;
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
      // 多模态:OpenAI vision 格式
      final content = <Map<String, dynamic>>[
        {'type': 'text', 'text': prompt},
        for (final url in imageDataUrls)
          {'type': 'image_url', 'image_url': {'url': url}},
      ];
      userMessage = {'role': 'user', 'content': content};
    }

    // 2. 拼装完整 messages
    final systemMessage = {'role': 'system', 'content': systemPrompt};
    final messages = <Map<String, dynamic>>[
      systemMessage,
      ...contextMessages,
      userMessage,
    ];

    // 3. 创建 BlockParser
    final parser = BlockParser(pages: pages, emit: emit);

    // 4. 调用 LLM 流式
    final fullText = StringBuffer();
    try {
      await for (final chunk in llmClient.streamChat(messages)) {
        if (_aborted) break;
        fullText.write(chunk);
        // 打印 LLM 原始 chunk(转义换行和 fence 便于日志阅读)
        debugPrint('[LLMChunk] ${chunk.replaceAll('\n', '\\n').replaceAll('```', '<FENCE>').replaceAll('~~~', '<TILDE>')}');
        // 喂给 BlockParser(~~~ → ``` 标准化由 BlockParser 在 buffer 级处理,解决跨 chunk 边界)
        parser.handle({
          'type': 'text',
          'options': {'text': chunk},
        });
      }
      // 打印完整 LLM 输出(用于诊断 fence 格式问题)
      debugPrint('[LLMFull] ${fullText.toString().replaceAll('\n', '\\n').replaceAll('```', '<FENCE>').replaceAll('~~~', '<TILDE>')}');
    } catch (e) {
      // 发射 error action
      emit({
        'type': 'error',
        'options': {'message': e.toString()},
      });
      // 发射 end action
      emit({'type': 'end', 'options': {}});
      return fullText.toString();
    }

    // 5. 流结束后,把 user + assistant 追加到 context
    //    对齐 ChatTutor 原版 index.ts:if (fullText) 非空才追加 assistant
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
}
