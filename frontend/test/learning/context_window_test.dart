// ContextWindow 单测(D36)
// token 估算 / 60k 阈值不压缩 / 超窗滑窗 / 摘要替换 / 压缩失败回退纯滑窗 / 不修改入参
import 'package:flutter_test/flutter_test.dart';

import 'package:thinkcanvas/core/harness/context_window.dart';

/// 注入式 mock 压缩 LLM
class _FakeCompressLlm {
  final String response;
  int calls = 0;
  List<Map<String, dynamic>>? lastMessages;
  bool fail;

  _FakeCompressLlm(this.response, {this.fail = false});

  Future<String> call(List<Map<String, dynamic>> messages) async {
    calls++;
    lastMessages = messages;
    if (fail) throw Exception('LLM 压缩失败');
    return response;
  }
}

List<Map<String, dynamic>> _manyTurns(int turns) {
  final list = <Map<String, dynamic>>[];
  for (var i = 0; i < turns; i++) {
    list.add({'role': 'user', 'content': '问题 $i ' * 40});
    list.add({'role': 'assistant', 'content': '回答 $i ' * 80});
  }
  return list;
}

void main() {
  group('estimateTokens', () {
    test('空串 → 0', () {
      expect(estimateTokens(''), 0);
    });

    test('中文按 1.5 token/字 估算', () {
      // 100 个中文字 → 150
      expect(estimateTokens('中' * 100), 150);
    });

    test('英文按 4 字符/token 估算', () {
      // 80 字符英文 → 20
      expect(estimateTokens('a' * 80), 20);
    });
  });

  group('estimateMessagesTokens', () {
    test('含多消息累加(含每消息固定开销)', () {
      final msgs = [
        {'role': 'user', 'content': '中' * 100},
        {'role': 'assistant', 'content': 'a' * 80},
      ];
      final total = estimateMessagesTokens(msgs);
      expect(total, greaterThan(150 + 20));
    });
  });

  group('ContextCompressor.compressIfNeeded', () {
    test('未超窗 → 返回原列表,不调用 LLM', () async {
      final fake = _FakeCompressLlm('摘要');
      final compressor = ContextCompressor(
        llm: fake.call,
        maxTokens: 60000,
      );
      // 少量消息,远低于阈值
      final msgs = [
        {'role': 'user', 'content': '你好'},
        {'role': 'assistant', 'content': '你好'},
      ];
      final result = await compressor.compressIfNeeded(msgs);
      expect(identical(result, msgs), isTrue);
      expect(fake.calls, 0);
    });

    test('超窗 → 调用 LLM 压缩,摘要替换被裁历史', () async {
      final fake = _FakeCompressLlm('这段讲了二次函数顶点式');
      final compressor = ContextCompressor(
        llm: fake.call,
        maxTokens: 1000, // 小阈值,强制触发
        recentRounds: 2,
      );
      final msgs = _manyTurns(10); // 大量消息
      final result = await compressor.compressIfNeeded(msgs);

      expect(fake.calls, 1);
      expect(fake.lastMessages, isNotNull);
      // 首条是 system 摘要
      expect(result.first['role'], 'system');
      expect((result.first['content'] as String).contains('会话摘要'), isTrue);
      expect((result.first['content'] as String).contains('二次函数顶点式'), isTrue);
      // 保留最近 2 轮 + 锚点
      expect(result.length, greaterThan(0));
      expect(result.length, lessThan(msgs.length));
    });

    test('压缩失败 → 回退纯滑窗截断,不抛异常', () async {
      final fake = _FakeCompressLlm('', fail: true);
      final compressor = ContextCompressor(
        llm: fake.call,
        maxTokens: 1000,
        recentRounds: 2,
      );
      final msgs = _manyTurns(10);
      final result = await compressor.compressIfNeeded(msgs);

      expect(fake.calls, 1);
      // 无 system 摘要,只有滑窗结果
      expect(result.any((m) => m['role'] == 'system'), isFalse);
      expect(result.length, lessThan(msgs.length));
      // 保留最近几轮内容
      final lastContent = result.last['content'] as String;
      expect(lastContent, contains('回答 9'));
    });

    test('不修改入参(返回新列表)', () async {
      final fake = _FakeCompressLlm('摘要');
      final compressor = ContextCompressor(
        llm: fake.call,
        maxTokens: 1000,
      );
      final msgs = _manyTurns(10);
      final before = List.of(msgs);
      await compressor.compressIfNeeded(msgs);
      expect(msgs.length, before.length);
      expect(msgs.first, before.first);
    });

    test('空列表 → 直接返回空', () async {
      final fake = _FakeCompressLlm('x');
      final compressor = ContextCompressor(llm: fake.call);
      expect(await compressor.compressIfNeeded([]), isEmpty);
      expect(fake.calls, 0);
    });

    test('摘要超时 → 回退滑窗', () async {
      final compressor = ContextCompressor(
        llm: (_) async {
          await Future<void>.delayed(const Duration(seconds: 5));
          return 'x';
        },
        maxTokens: 1000,
        summaryTimeout: const Duration(milliseconds: 10),
      );
      final msgs = _manyTurns(10);
      final result = await compressor.compressIfNeeded(msgs);
      expect(result.any((m) => m['role'] == 'system'), isFalse);
    });
  });
}
