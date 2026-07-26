// LlmClient 纯函数单测(修复:标题生成回退 + 非流式响应解析)
import 'package:flutter_test/flutter_test.dart';

import 'package:thinkcanvas/core/harness/llm_client.dart';

void main() {
  group('fallbackTitle (标题生成回退,修复"New Chat 不更新")', () {
    test('中文输入 → 取前 20 字符作为标题', () {
      const input = '帮我详细讲解一下二次函数的图像和性质问题以及顶点坐标求法';
      final title = LlmClient.fallbackTitle(input);
      expect(title.length, 20);
      expect(input.startsWith(title), isTrue);
    });

    test('短输入 → 保留全部', () {
      expect(LlmClient.fallbackTitle('求顶点坐标'), '求顶点坐标');
    });

    test('空白输入 → 回退 New Chat', () {
      expect(LlmClient.fallbackTitle('   '), 'New Chat');
    });

    test('多空白压缩为单空格', () {
      expect(LlmClient.fallbackTitle('二次函数   图像'), '二次函数 图像');
    });
  });

  group('extractContentText (非流式响应内容解析)', () {
    test('纯字符串', () {
      expect(LlmClient.extractContentText('二次函数图像'), '二次函数图像');
    });

    test('多模态 parts 数组取 text', () {
      const parts = [
        {'type': 'text', 'text': '讲解要点'},
        {'type': 'image_url', 'image_url': {'url': 'data:...'}},
      ];
      expect(LlmClient.extractContentText(parts), '讲解要点');
    });

    test('null / 空内容', () {
      expect(LlmClient.extractContentText(null), '');
      expect(LlmClient.extractContentText(''), '');
      expect(LlmClient.extractContentText(const []), '');
    });

    test('数字等其他类型转字符串', () {
      expect(LlmClient.extractContentText(42), '42');
    });
  });
}
