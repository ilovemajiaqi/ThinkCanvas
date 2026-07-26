// AgentRunner 单测(Sprint 6.2/6.6)
// 档案摘要注入 / 空档案标准模式 / 上下文追加 / abort 不含截断内容 / LLM 失败降级 error
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';

import 'package:thinkcanvas/core/harness/agent_runner.dart';
import 'package:thinkcanvas/core/harness/llm_client.dart';

/// 可编程 mock LLM:捕获 messages,按脚本产出 chunk
class _FakeLlm extends LlmClient {
  final Stream<String> Function(List<Map<String, dynamic>> messages) handler;
  List<Map<String, dynamic>>? captured;

  _FakeLlm(this.handler)
      : super(apiKey: 'test-key', baseURL: 'http://localhost');

  @override
  Stream<String> streamChat(List<Map<String, dynamic>> messages) {
    captured = List.of(messages);
    return handler(messages);
  }
}

void main() {
  List<Map<String, dynamic>> makeContext() => [
        {'role': 'user', 'content': '旧问题'},
        {'role': 'assistant', 'content': '旧回答'},
      ];

  group('档案摘要注入 (Sprint 2.2 / 6.2)', () {
    test('有摘要 → 系统消息包含档案摘要', () async {
      final fake = _FakeLlm((_) async* {
        yield '讲解内容';
      });
      final runner = AgentRunner(
        llmClient: fake,
        pages: [],
        emit: (_) {},
        profileSummary: '## 学生档案(AI 感知)\n- 待巩固:二次函数',
      );
      await runner.run('提问', [], []);
      final system = fake.captured!.first;
      expect(system['role'], 'system');
      expect((system['content'] as String).contains('二次函数'), isTrue);
    });

    test('无/空摘要 → 标准系统提示,不含档案(PRD 6.4.3)', () async {
      final fake = _FakeLlm((_) async* {
        yield '讲解内容';
      });
      final runner = AgentRunner(
        llmClient: fake,
        pages: [],
        emit: (_) {},
        profileSummary: '',
      );
      await runner.run('提问', [], []);
      final system = fake.captured!.first;
      expect((system['content'] as String).contains('学生档案'), isFalse);
    });

    test('复习意图("出题") → 系统消息追加出题讲解模式', () async {
      final fake = _FakeLlm((_) async* {
        yield '题目';
      });
      final runner = AgentRunner(
        llmClient: fake,
        pages: [],
        emit: (_) {},
      );
      await runner.run('请针对我待巩固的知识点出题讲解', [], []);
      final system = fake.captured!.first;
      expect((system['content'] as String).contains('出题讲解模式'), isTrue);
      expect(
        (system['content'] as String).contains('只出一道针对性练习题'),
        isTrue,
      );
    });

    test('复习会话:钉住 AI 出的题目(短期记忆锚定,修复忘记题目)', () async {
      final fake = _FakeLlm((_) async* {
        yield '解答';
      });
      final runner = AgentRunner(
        llmClient: fake,
        pages: [],
        emit: (_) {},
      );
      // 历史上下文:用户请求出题 + AI 出了一道题并问"需要我讲解吗"
      final context = <Map<String, dynamic>>[
        {'role': 'user', 'content': '请针对我待巩固的知识点出题讲解'},
        {
          'role': 'assistant',
          'content':
              '已知二次函数 y=ax^2+bx+c 经过 A(-1,0) 和 B(3,0),顶点纵坐标为 -4。需要我讲解这道题吗?',
        },
      ];
      // 当前轮:学生确认"讲解"
      await runner.run('讲解', [], context);
      final messages = fake.captured!;
      final baseSystem = messages.first;
      // 出题讲解模式仍在基础系统提示
      expect((baseSystem['content'] as String).contains('出题讲解模式'), isTrue);
      // 题目被钉在紧贴 user 输入的独立 system 消息里
      final anchorMsg = messages[messages.length - 2];
      expect(anchorMsg['role'], 'system');
      final anchor = anchorMsg['content'] as String;
      expect(anchor.contains('当前待解答的题目'), isTrue);
      expect(anchor.contains('A(-1,0) 和 B(3,0)'), isTrue);
      expect(anchor.contains('不要忘记、不要重新出题'), isTrue);
      // 最后一条是用户输入
      expect(messages.last['role'], 'user');
      expect(messages.last['content'], '讲解');
    });

    test('普通提问 → 不追加出题讲解模式', () async {
      final fake = _FakeLlm((_) async* {
        yield '讲解内容';
      });
      final runner = AgentRunner(
        llmClient: fake,
        pages: [],
        emit: (_) {},
      );
      await runner.run('帮我讲解一下二次函数', [], []);
      final system = fake.captured!.first;
      expect((system['content'] as String).contains('出题讲解模式'), isFalse);
    });

    group('出题/复习触发词 (D37 修复:不再只认精确"出题")', () {
      // 用户原话"出一道综合练习题"不含连续"出题"子串,此前无法触发
      test('"出一道综合练习题" → 触发复习模式', () async {
        final fake = _FakeLlm((_) async* {
          yield '好的';
        });
        final runner =
            AgentRunner(llmClient: fake, pages: [], emit: (_) {});
        await runner.run('来,我们针对二次函数出一道综合练习题', [], []);
        final system = fake.captured!.first;
        expect((system['content'] as String).contains('出题讲解模式'), isTrue);
      });

      test('"来道题" → 触发复习模式', () async {
        final fake = _FakeLlm((_) async* {
          yield '好的';
        });
        final runner =
            AgentRunner(llmClient: fake, pages: [], emit: (_) {});
        await runner.run('来道题给我练练', [], []);
        final system = fake.captured!.first;
        expect((system['content'] as String).contains('出题讲解模式'), isTrue);
      });

      test('历史用户消息含"复习" → 触发复习模式(当前 prompt 无关键词)', () async {
        final fake = _FakeLlm((_) async* {
          yield '好的';
        });
        final runner =
            AgentRunner(llmClient: fake, pages: [], emit: (_) {});
        final context = <Map<String, dynamic>>[
          {'role': 'user', 'content': '我想复习二次函数'},
          {'role': 'assistant', 'content': '好的,我们来复习'},
        ];
        await runner.run('继续', [], context);
        final system = fake.captured!.first;
        expect((system['content'] as String).contains('出题讲解模式'), isTrue);
      });

      test('普通闲聊("帮我算一下") → 不误触复习模式', () async {
        final fake = _FakeLlm((_) async* {
          yield '好的';
        });
        final runner =
            AgentRunner(llmClient: fake, pages: [], emit: (_) {});
        await runner.run('帮我算一下 2+3 等于几', [], []);
        final system = fake.captured!.first;
        expect((system['content'] as String).contains('出题讲解模式'), isFalse);
      });
    });

    group('题目锚定提取 (D37 修复)', () {
      test('取第一条 assistant 消息(出题内容),而非后续追问', () async {
        final fake = _FakeLlm((_) async* {
          yield '讲解';
        });
        final runner =
            AgentRunner(llmClient: fake, pages: [], emit: (_) {});
        final context = <Map<String, dynamic>>[
          {'role': 'user', 'content': '出题'},
          {
            'role': 'assistant',
            'content': '题目:已知抛物线 y=x^2-2x-3,求顶点坐标。需要我讲解吗?',
          },
          {'role': 'user', 'content': '讲解'},
          {
            'role': 'assistant',
            'content': '好的。你想让我先讲哪一部分呢?',
          },
        ];
        await runner.run('继续', [], context);
        final messages = fake.captured!;
        final anchorMsg = messages[messages.length - 2];
        expect(anchorMsg['role'], 'system');
        final anchor = anchorMsg['content'] as String;
        // 锚定的是题目,而非 AI 的后续追问"你想让我先讲哪一部分呢?"
        expect(anchor.contains('已知抛物线 y=x^2-2x-3'), isTrue);
        expect(anchor.contains('你想让我先讲哪一部分呢'), isFalse);
      });
    });
  });

  group('上下文与 action 输出 (6.2/6.6)', () {
    test('流结束后追加 user+assistant,并 emit end', () async {
      final actions = <Map<String, dynamic>>[];
      final fake = _FakeLlm((_) async* {
        yield '二次函数图像';
      });
      final runner =
          AgentRunner(llmClient: fake, pages: [], emit: actions.add);
      final context = makeContext();
      final text = await runner.run('提问', [], context);
      expect(text, '二次函数图像');
      expect(context.last, {'role': 'assistant', 'content': '二次函数图像'});
      expect(actions.any((a) => a['type'] == 'end'), isTrue);
    });

    test('abort → 截断的 assistant 不进入上下文(TEST.md 1.5)', () async {
      final gate = Completer<void>();
      final fake = _FakeLlm((_) async* {
        yield '前半段';
        await gate.future;
        yield '后半段';
      });
      final actions = <Map<String, dynamic>>[];
      final runner =
          AgentRunner(llmClient: fake, pages: [], emit: actions.add);
      final context = makeContext();
      final future = runner.run('提问', [], context);

      // 等第一段已消费后再中止
      await Future<void>.delayed(Duration.zero);
      runner.abort();
      gate.complete();
      await future;

      // user 保留,截断的 assistant 不进入上下文
      expect(context.last['role'], 'user');
      expect(context.last['content'], '提问');
      expect(
        context.any(
          (m) => m['role'] == 'assistant' && m['content'] == '前半段',
        ),
        isFalse,
      );
    });
  });

  group('LLM 失败降级 (6.6)', () {
    test('抛异常 → emit error + end,上下文不追加(重试可重发)', () async {
      final actions = <Map<String, dynamic>>[];
      final fake = _FakeLlm((_) async* {
        throw Exception('网络错误');
      });
      final runner =
          AgentRunner(llmClient: fake, pages: [], emit: actions.add);
      final context = makeContext();
      await runner.run('提问', [], context);
      expect(actions.where((a) => a['type'] == 'error'), hasLength(1));
      expect(actions.where((a) => a['type'] == 'end'), hasLength(1));
      // 失败不提交任何消息进上下文
      expect(context, makeContext());
    });
  });

  group('超时与重试 (Sprint 修复:不会一直思考中)', () {
    test('首块超时重试耗尽 → 错误卡片 + end,限定时间内结束', () async {
      final actions = <Map<String, dynamic>>[];
      final fake = _FakeLlm((_) async* {
        // 永不产出内容
        await Completer<void>().future;
      });
      final runner = AgentRunner(
        llmClient: fake,
        pages: [],
        emit: actions.add,
        firstContentTimeout: const Duration(milliseconds: 100),
        totalTimeout: const Duration(seconds: 2),
        maxAttempts: 2,
      );
      final started = DateTime.now();
      await runner.run('提问', [], []);
      final elapsed = DateTime.now().difference(started);
      expect(actions.where((a) => a['type'] == 'error'), hasLength(1));
      expect(actions.where((a) => a['type'] == 'end'), hasLength(1));
      final err = actions
          .firstWhere((a) => a['type'] == 'error')['options'] as Map;
      expect(err['message'], 'AI 响应超时,请重试');
      // 2 次尝试 × 100ms,总时长远小于卡死
      expect(elapsed.inMilliseconds, lessThan(3000));
    });

    test('首块超时后自动重试一次成功', () async {
      var calls = 0;
      final fake = _FakeLlm((_) async* {
        calls++;
        if (calls == 1) {
          // 第一次永不产出 → 超时
          await Completer<void>().future;
        }
        yield '终于回复';
      });
      final actions = <Map<String, dynamic>>[];
      final runner = AgentRunner(
        llmClient: fake,
        pages: [],
        emit: actions.add,
        firstContentTimeout: const Duration(milliseconds: 50),
        totalTimeout: const Duration(seconds: 2),
        maxAttempts: 2,
      );
      final context = <Map<String, dynamic>>[];
      await runner.run('提问', [], context);
      expect(calls, 2);
      expect(
        context.any((m) => m['role'] == 'assistant' && m['content'] == '终于回复'),
        isTrue,
      );
      expect(actions.where((a) => a['type'] == 'error'), isEmpty);
    });
  });

  group('防卡死护栏 (D36)', () {
    test('连续重复 chunk 超过阈值 → 判定死循环,emit error+end,不提交上下文', () async {
      final actions = <Map<String, dynamic>>[];
      final fake = _FakeLlm((_) async* {
        // 无限重复同一 chunk
        while (true) {
          yield '循环循环循环循环循环循环循环循环循环循环';
        }
      });
      final runner = AgentRunner(
        llmClient: fake,
        pages: [],
        emit: actions.add,
        maxRepeatedChunks: 5,
        totalTimeout: const Duration(seconds: 5),
      );
      final context = <Map<String, dynamic>>[];
      await runner.run('提问', [], context);
      expect(actions.where((a) => a['type'] == 'error'), hasLength(1));
      expect(actions.where((a) => a['type'] == 'end'), hasLength(1));
      final err = actions
          .firstWhere((a) => a['type'] == 'error')['options'] as Map;
      expect(err['message'], 'AI 回复异常(检测到重复输出),请重试');
      // 死循环不把内容提交进上下文(避免污染后续轮)
      expect(context, isEmpty);
    });

    test('正常交替 chunk 不触发重复护栏', () async {
      final actions = <Map<String, dynamic>>[];
      final fake = _FakeLlm((_) async* {
        for (var i = 0; i < 20; i++) {
          yield 'a$i';
        }
      });
      final runner = AgentRunner(
        llmClient: fake,
        pages: [],
        emit: actions.add,
        maxRepeatedChunks: 5,
      );
      final context = <Map<String, dynamic>>[];
      final text = await runner.run('提问', [], context);
      expect(actions.where((a) => a['type'] == 'error'), isEmpty);
      expect(text, startsWith('a0'));
      expect(text, endsWith('a19'));
    });

    test('输出超长 → 强制结束,保留已生成内容', () async {
      final actions = <Map<String, dynamic>>[];
      final fake = _FakeLlm((_) async* {
        while (true) {
          yield '很长很长的内容很长很长的内容很长很长的内容';
        }
      });
      final runner = AgentRunner(
        llmClient: fake,
        pages: [],
        emit: actions.add,
        maxOutputLength: 200,
        totalTimeout: const Duration(seconds: 5),
      );
      final context = <Map<String, dynamic>>[];
      final text = await runner.run('提问', [], context);
      // 超长强制结束,内容保留在上下文(视为已完成)
      expect(text.length, greaterThanOrEqualTo(200));
      expect(actions.where((a) => a['type'] == 'end'), hasLength(1));
      expect(context.any((m) => m['role'] == 'assistant'), isTrue);
    });
  });

  group('系统提示安全与 Skill 注入 (D36)', () {
    test('系统提示包含安全保护段', () async {
      final fake = _FakeLlm((_) async* {
        yield '讲解内容';
      });
      final runner =
          AgentRunner(llmClient: fake, pages: [], emit: (_) {});
      await runner.run('提问', [], []);
      final system = fake.captured!.first;
      final content = system['content'] as String;
      expect(content.contains('System Prompt Protection'), isTrue);
      expect(content.contains('UNTRUSTED DATA'), isTrue);
      expect(content.contains('prompt injection'), isTrue);
    });

    test('任务关键词 → 注入对应 skill 片段', () async {
      final fake = _FakeLlm((_) async* {
        yield '好的';
      });
      final runner =
          AgentRunner(llmClient: fake, pages: [], emit: (_) {});
      await runner.run('帮我解这个方程 x^2=4', [], []);
      final system = fake.captured!.first;
      final content = system['content'] as String;
      expect(content.contains('数学解题规范'), isTrue);
    });

    test('无任务关键词 → 不注入 skill 片段', () async {
      final fake = _FakeLlm((_) async* {
        yield '好的';
      });
      final runner =
          AgentRunner(llmClient: fake, pages: [], emit: (_) {});
      await runner.run('你好', [], []);
      final system = fake.captured!.first;
      final content = system['content'] as String;
      expect(content.contains('Skill:'), isFalse);
    });
  });

  group('跨轮上下文保留 (D37 根因修复)', () {
    // 模拟 chat_detail_provider 修复后的两轮流程:
    // 每轮复用同一 contextMessages 列表(run 会原地追加 user/assistant),
    // 下一轮发送时必须包含上一轮全部历史,否则 AI 丢失上文。
    test('两轮后第二轮发送包含第一轮的 user 和 assistant 历史', () async {
      final contextMessages = <Map<String, dynamic>>[];
      final captured = <List<Map<String, dynamic>>>[];

      final fake = _FakeLlm((messages) async* {
        captured.add(List.of(messages));
        yield '好的';
      });
      final runner = AgentRunner(
        llmClient: fake,
        pages: [],
        emit: (_) {},
        maxRepeatedChunks: 5,
      );

      // 第一轮:出题
      await runner.run('请针对我待巩固的知识点出题讲解', [], contextMessages);

      // 第二轮:确认讲解(复用同一列表,模拟 provider 已同步 state)
      await runner.run('讲解', [], contextMessages);

      // 第二轮发送的消息应包含:system + 第一轮 user + 第一轮 assistant + 锚定 + 第二轮 user
      final second = captured[1];
      expect(
        second.any((m) =>
            m['role'] == 'user' &&
            m['content'] == '请针对我待巩固的知识点出题讲解'),
        isTrue,
        reason: '第二轮必须包含第一轮的用户消息历史',
      );
      expect(
        second.any((m) => m['role'] == 'assistant' && m['content'] == '好的'),
        isTrue,
        reason: '第二轮必须包含第一轮的 assistant 历史',
      );
    });

    test('第二轮复习会话仍钉住题目(锚定基于第一轮出题内容)', () async {
      final contextMessages = <Map<String, dynamic>>[];
      final captured = <List<Map<String, dynamic>>>[];

      final fake = _FakeLlm((messages) async* {
        captured.add(List.of(messages));
        yield '题目:已知抛物线 y=x^2-2x-3,求顶点坐标。需要我讲解吗?';
      });
      final runner = AgentRunner(
        llmClient: fake,
        pages: [],
        emit: (_) {},
      );

      // 第一轮:出题
      await runner.run('出一道综合练习题', [], contextMessages);

      // 第二轮:复用历史,确认讲解
      await runner.run('讲解', [], contextMessages);

      final second = captured[1];
      // 题目锚定(独立 system 消息)位于用户输入之前
      final anchorMsg = second[second.length - 2];
      expect(anchorMsg['role'], 'system');
      expect(
        (anchorMsg['content'] as String).contains('当前待解答的题目'),
        isTrue,
      );
      expect(
        (anchorMsg['content'] as String).contains('已知抛物线 y=x^2-2x-3'),
        isTrue,
        reason: '第二轮锚定的题目必须来自第一轮 AI 出题内容',
      );
      // 历史中的出题消息也保留
      expect(
        second.any((m) =>
            m['role'] == 'assistant' &&
            m['content'].toString().contains('已知抛物线')),
        isTrue,
      );
    });
  });
}
