// 学习闭环 E2E 逻辑测试(Sprint 6.2/6.3)
// 会话 → 提取(合并档案) → 摘要 → AgentRunner 注入;错题本锁定不降级
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite/sqflite.dart';

import 'package:thinkcanvas/core/harness/agent_runner.dart';
import 'package:thinkcanvas/core/harness/llm_client.dart';
import 'package:thinkcanvas/data/db/profile_dao.dart';
import 'package:thinkcanvas/data/models/mastery_level.dart';
import 'package:thinkcanvas/data/repositories/profile_repository.dart';
import 'package:thinkcanvas/data/services/knowledge_extractor.dart';
import 'package:thinkcanvas/data/services/profile_summarizer.dart';

import 'test_helpers.dart';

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
  late Database db;
  late ProfileRepository profile;

  setUpAll(initTestFfi);

  setUp(() async {
    db = await openInMemoryDb();
    profile = ProfileRepository(dao: ProfileDao(dbProvider: providerFor(db)));
  });

  tearDown(() => db.close());

  List<Map<String, dynamic>> makeConversation() => [
        {'role': 'user', 'content': '帮我讲一下二次函数'},
        {'role': 'assistant', 'content': '二次函数 y=x² 的顶点公式……'},
      ];

  test('完整链路:提取→合并→摘要→AgentRunner 注入(6.2 验收)', () async {
    // 1. 会话结束后后处理:提取并合并入档案
    final extractor = KnowledgeExtractor(
      llm: (_) async => '[{"topic":"二次函数","mastery":"reviewing"}]',
      profile: profile,
    );
    await extractor.extractAndMerge(makeConversation());

    // 2. 生成档案摘要
    final topics = await profile.listTopics();
    expect(topics.single.topic, '二次函数');
    final summary = ProfileSummarizer.buildSummary(topics);
    expect(summary.contains('二次函数'), isTrue);

    // 3. 新会话初始化注入摘要
    final fake = _FakeLlm((_) async* {
      yield '讲解';
    });
    final runner = AgentRunner(
      llmClient: fake,
      pages: [],
      emit: (_) {},
      profileSummary: summary,
    );
    await runner.run('二次函数', [], []);
    final system = fake.captured!.first;
    expect((system['content'] as String).contains('二次函数'), isTrue);
  });

  test('空档案 → 标准模式,不注入(6.4.3)', () async {
    final summary = ProfileSummarizer.buildSummary(await profile.listTopics());
    expect(summary, isEmpty);

    final fake = _FakeLlm((_) async* {
      yield '讲解';
    });
    final runner = AgentRunner(
      llmClient: fake,
      pages: [],
      emit: (_) {},
      profileSummary: summary,
    );
    await runner.run('提问', [], []);
    final system = fake.captured!.first;
    expect((system['content'] as String).contains('学生档案'), isFalse);
  });

  test('错题本"已掌握"锁定后,后处理弱信号不降级(6.3 联动)', () async {
    // 模拟错题本"已掌握":档案 topic 置 mastered 且锁定
    await profile.recordStudySession(
      '二次函数',
      newMastery: MasteryLevel.mastered,
      locked: true,
    );

    // 后续会话后处理返回弱信号 reviewing
    final extractor = KnowledgeExtractor(
      llm: (_) async => '[{"topic":"二次函数","mastery":"reviewing"}]',
      profile: profile,
    );
    await extractor.extractAndMerge(makeConversation());

    final p = await profile.getTopic('二次函数');
    expect(p!.mastery, MasteryLevel.mastered);
    expect(p.locked, isTrue);
  });
}
