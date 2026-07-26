// 知识点提取/解析/合并测试(Sprint 1.1-1.5)
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite/sqflite.dart';

import 'package:thinkcanvas/data/db/profile_dao.dart';
import 'package:thinkcanvas/data/models/mastery_level.dart';
import 'package:thinkcanvas/data/repositories/profile_repository.dart';
import 'package:thinkcanvas/data/services/knowledge_extractor.dart';

import 'test_helpers.dart';

List<Map<String, dynamic>> _conversation() => [
      {'role': 'user', 'content': '帮我讲一下二次函数'},
      {'role': 'assistant', 'content': '好的,二次函数 y=x² 的图像是开口向上的抛物线……'},
    ];

void main() {
  group('parseExtraction 容错解析', () {
    test('标准 JSON 数组', () {
      final items = parseExtraction('[{"topic":"二次函数","mastery":"reviewing"}]');
      expect(items, hasLength(1));
      expect(items.first.topic, '二次函数');
      expect(items.first.mastery, MasteryLevel.reviewing);
    });

    test('带 ```json 代码块', () {
      final raw = '''
好的,提取结果如下:
```json
[{"topic":"三角函数","mastery":"unknown"}]
```
''';
      final items = parseExtraction(raw);
      expect(items, hasLength(1));
      expect(items.first.topic, '三角函数');
      expect(items.first.mastery, MasteryLevel.unknown);
    });

    test('坏 JSON 返回空', () {
      expect(parseExtraction('这不是JSON'), isEmpty);
      expect(parseExtraction(''), isEmpty);
      expect(parseExtraction('[]'), isEmpty);
    });

    test('空 topic 被过滤,超长 topic 截断到 30 字符', () {
      final items = parseExtraction(
        '[{"topic":"  ","mastery":"mastered"},'
        '{"topic":"知识点名称特别长需要截断处理测试abcdefghijklmnop","mastery":"reviewing"}]',
      );
      expect(items, hasLength(1));
      expect(items.first.topic.length, 30);
    });

    test('非法 mastery 降级 unknown', () {
      final items = parseExtraction('[{"topic":"数列","mastery":"expert"}]');
      expect(items.first.mastery, MasteryLevel.unknown);
    });
  });

  group('KnowledgeExtractor 提取与合并', () {
    late Database db;
    late ProfileRepository profile;

    setUpAll(initTestFfi);

    setUp(() async {
      db = await openInMemoryDb();
      profile = ProfileRepository(dao: ProfileDao(dbProvider: providerFor(db)));
    });

    tearDown(() => db.close());

    test('正常提取并合并入档案(命名空间)', () async {
      final extractor = KnowledgeExtractor(
        llm: (_) async =>
            '[{"topic":"二次函数","mastery":"reviewing"},{"topic":"二次函数","mastery":"reviewing"}]',
        profile: profile,
      );
      final items = await extractor.extractAndMerge(_conversation());
      expect(items, hasLength(2));
      // 完全匹配去重 → 档案只有一条
      final topics = await profile.listTopics();
      expect(topics, hasLength(1));
      expect(topics.first.topic, '二次函数');
      expect(topics.first.mastery, MasteryLevel.reviewing);
      expect(topics.first.sessionCount, 1);
    });

    test('未匹配 topic 自动新增进入命名空间', () async {
      final extractor = KnowledgeExtractor(
        llm: (_) async => '[{"topic":"勾股定理","mastery":"mastered"}]',
        profile: profile,
      );
      await extractor.extractAndMerge(_conversation());
      final topics = await profile.listTopics();
      expect(topics.single.topic, '勾股定理');
      expect(topics.single.mastery, MasteryLevel.mastered);
    });

    test('失败 1 次后重试成功可更新(重试机制 1.5)', () async {
      var calls = 0;
      final extractor = KnowledgeExtractor(
        llm: (_) async {
          calls++;
          if (calls == 1) throw Exception('网络抖动');
          return '[{"topic":"数列","mastery":"reviewing"}]';
        },
        profile: profile,
      );
      final items = await extractor.extractAndMerge(_conversation());
      expect(calls, 2);
      expect(items, hasLength(1));
      expect((await profile.listTopics()).single.topic, '数列');
    });

    test('连续失败 2 次则跳过,不阻塞(降级 1.2/1.5)', () async {
      var calls = 0;
      final extractor = KnowledgeExtractor(
        llm: (_) async {
          calls++;
          throw Exception('持续失败');
        },
        profile: profile,
      );
      final items = await extractor.extractAndMerge(_conversation());
      expect(calls, 2);
      expect(items, isEmpty);
      expect(await profile.listTopics(), isEmpty);
    });

    test('空上下文不触发 LLM 调用', () async {
      var calls = 0;
      final extractor = KnowledgeExtractor(
        llm: (_) async {
          calls++;
          return '[]';
        },
        profile: profile,
      );
      await extractor.extractAndMerge(const []);
      expect(calls, 0);
    });

    test('LLM 返回空数组则不更新档案', () async {
      final extractor = KnowledgeExtractor(
        llm: (_) async => '[]',
        profile: profile,
      );
      await extractor.extractAndMerge(_conversation());
      expect(await profile.listTopics(), isEmpty);
    });

    test('掌握度双向:可升级也可降级;locked 免疫降级', () async {
      final extractor = KnowledgeExtractor(
        llm: (_) async => '[{"topic":"二次函数","mastery":"mastered"}]',
        profile: profile,
      );
      // 升级到 mastered
      await extractor.extractAndMerge(_conversation());
      expect((await profile.getTopic('二次函数'))!.mastery, MasteryLevel.mastered);

      // 手动锁定(已掌握锁定)后,后续弱信号不降级
      await profile.recordStudySession('二次函数',
          newMastery: MasteryLevel.mastered, locked: true);
      final locked = await profile.getTopic('二次函数');
      expect(locked!.locked, isTrue);

      final weak = KnowledgeExtractor(
        llm: (_) async => '[{"topic":"二次函数","mastery":"reviewing"}]',
        profile: profile,
      );
      await weak.extractAndMerge(_conversation());
      expect((await profile.getTopic('二次函数'))!.mastery, MasteryLevel.mastered);
      // 锁定状态被保持,不会被隐式推断清除(PRD 6.1.3 / Sprint 6.3 修复)
      expect((await profile.getTopic('二次函数'))!.locked, isTrue);

      // 手动解除锁定(显式 locked:false)后恢复隐式推断
      await profile.recordStudySession('二次函数',
          newMastery: MasteryLevel.mastered, locked: false);
      final unlocked = await profile.getTopic('二次函数');
      expect(unlocked!.locked, isFalse);
      await weak.extractAndMerge(_conversation());
      expect((await profile.getTopic('二次函数'))!.mastery, MasteryLevel.reviewing);
    });
  });
}
