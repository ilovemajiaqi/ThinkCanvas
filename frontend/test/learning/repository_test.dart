// Repository 层单测(Sprint 0.3/0.4):命名空间、降级路径、快照独立性
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite/sqflite.dart';

import 'package:thinkcanvas/data/db/favorite_dao.dart';
import 'package:thinkcanvas/data/db/knowledge_dao.dart';
import 'package:thinkcanvas/data/db/profile_dao.dart';
import 'package:thinkcanvas/data/repositories/favorite_repository.dart';
import 'package:thinkcanvas/data/repositories/knowledge_repository.dart';
import 'package:thinkcanvas/data/repositories/profile_repository.dart';
import 'package:thinkcanvas/data/models/mastery_level.dart';
import 'package:thinkcanvas/data/models/profile.dart';

import 'test_helpers.dart';

void main() {
  late Database db;
  late ProfileRepository profileRepo;
  late FavoriteRepository favoriteRepo;
  late KnowledgeRepository knowledgeRepo;

  setUpAll(initTestFfi);

  setUp(() async {
    db = await openInMemoryDb();
    profileRepo = ProfileRepository(dao: ProfileDao(dbProvider: providerFor(db)));
    favoriteRepo = FavoriteRepository(
      dao: FavoriteDao(dbProvider: providerFor(db)),
      profile: profileRepo,
    );
    knowledgeRepo = KnowledgeRepository(
      dao: KnowledgeDao(dbProvider: providerFor(db)),
      profile: profileRepo,
    );
  });

  tearDown(() => db.close());

  group('知识点命名空间 (Sprint 0.4)', () {
    test('findOrCreateTopic 规范化 + 精确匹配复用', () async {
      final t1 = await profileRepo.findOrCreateTopic('  二次函数  ');
      expect(t1, '二次函数');
      // 再以不同空白调用,复用同一 topic
      final t2 = await profileRepo.findOrCreateTopic('二次函数');
      expect(t2, '二次函数');
      expect(await profileRepo.listTopics(), hasLength(1));
    });

    test('空输入返回 null,不创建', () async {
      expect(await profileRepo.findOrCreateTopic('   '), isNull);
      expect(await profileRepo.listTopics(), isEmpty);
    });

    test('超过 30 字符截断', () async {
      final long = '知识点名称特别长需要截断处理测试abcdefghijklmnop';
      final topic = await profileRepo.findOrCreateTopic(long);
      expect(topic!.length, 30);
    });

    test('同一 topic 跨模块互相引用', () async {
      // 档案先建 topic
      await profileRepo.findOrCreateTopic('二次函数');
      // 错题本引用同一 topic
      final fav = await favoriteRepo.addFavorite(
        sessionId: 's-1',
        messageId: 'm-1',
        messageType: 'user',
        contentSnapshot: '题目',
        topic: '二次函数',
      );
      // 知识库引用同一 topic
      final note = await knowledgeRepo.adoptNote(
        contentSnapshot: '笔记',
        sessionId: 's-1',
        topic: '二次函数',
      );
      expect(fav!.topic, '二次函数');
      expect(note!.topic, '二次函数');
      // 档案里只有一条(复用而非新建)
      expect(await profileRepo.listTopics(), hasLength(1));
    });

    test('未匹配 topic 自动进入统一命名空间', () async {
      final fav = await favoriteRepo.addFavorite(
        sessionId: 's-1',
        messageId: 'm-1',
        messageType: 'user',
        contentSnapshot: '题目',
        topic: '三角函数',
      );
      expect(fav!.topic, '三角函数');
      expect((await profileRepo.listTopics()).single.topic, '三角函数');
    });
  });

  group('recordStudySession (掌握度合并基础)', () {    test('新 topic 自动创建并计数', () async {
      await profileRepo.recordStudySession('二次函数',
          newMastery: MasteryLevel.reviewing);
      final p = await profileRepo.getTopic('二次函数');
      expect(p!.mastery, MasteryLevel.reviewing);
      expect(p.sessionCount, 1);
    });

    test('升级 unknown→reviewing→mastered', () async {
      await profileRepo.recordStudySession('二次函数',
          newMastery: MasteryLevel.reviewing);
      await profileRepo.recordStudySession('二次函数',
          newMastery: MasteryLevel.mastered);
      final p = await profileRepo.getTopic('二次函数');
      expect(p!.mastery, MasteryLevel.mastered);
      expect(p.sessionCount, 2);
      expect(p.masteryHistory, hasLength(2));
    });

    test('locked 时不隐式降级', () async {
      await profileRepo.recordStudySession('二次函数',
          newMastery: MasteryLevel.mastered, locked: true);
      final locked = await profileRepo.getTopic('二次函数');
      expect(locked!.mastery, MasteryLevel.mastered);
      // 后续弱信号(reviewing)不应降级
      await profileRepo.recordStudySession('二次函数',
          newMastery: MasteryLevel.reviewing);
      final after = await profileRepo.getTopic('二次函数');
      expect(after!.mastery, MasteryLevel.mastered);
    });

    test('未锁定时允许降级', () async {
      await profileRepo.recordStudySession('二次函数',
          newMastery: MasteryLevel.mastered);
      await profileRepo.recordStudySession('二次函数',
          newMastery: MasteryLevel.reviewing);
      final p = await profileRepo.getTopic('二次函数');
      expect(p!.mastery, MasteryLevel.reviewing);
    });
  });

  group('setMastery (手动设置掌握度,独立于错题本)', () {
    test('已掌握 → 置 mastered 且锁定,后续隐式推断不降级', () async {
      await profileRepo.recordStudySession('二次函数',
          newMastery: MasteryLevel.reviewing);
      expect(await profileRepo.setMastery('二次函数', MasteryLevel.mastered), isTrue);
      final p = await profileRepo.getTopic('二次函数');
      expect(p!.mastery, MasteryLevel.mastered);
      expect(p.locked, isTrue);
      // 后处理弱信号不降级
      await profileRepo.recordStudySession('二次函数',
          newMastery: MasteryLevel.reviewing);
      expect((await profileRepo.getTopic('二次函数'))!.mastery,
          MasteryLevel.mastered);
    });

    test('待巩固/未掌握 → 解锁,恢复隐式推断', () async {
      await profileRepo.recordStudySession('二次函数',
          newMastery: MasteryLevel.mastered, locked: true);
      expect(await profileRepo.setMastery('二次函数', MasteryLevel.reviewing),
          isTrue);
      final p = await profileRepo.getTopic('二次函数');
      expect(p!.mastery, MasteryLevel.reviewing);
      expect(p.locked, isFalse);
    });

    test('手动设置不计入会话次数', () async {
      await profileRepo.recordStudySession('二次函数',
          newMastery: MasteryLevel.unknown);
      expect((await profileRepo.getTopic('二次函数'))!.sessionCount, 1);
      await profileRepo.setMastery('二次函数', MasteryLevel.mastered);
      expect((await profileRepo.getTopic('二次函数'))!.sessionCount, 1);
    });
  });

  group('快照独立性 (PRD 6.2.6 / 6.10.6)', () {
    test('收藏后删除原会话,错题本仍可展示', () async {
      await favoriteRepo.addFavorite(
        sessionId: 'chat-deleted',
        messageId: 'm-1',
        messageType: 'user',
        contentSnapshot: '求 y=x² 顶点坐标',
        topic: '二次函数',
      );
      await db.delete('chat', where: 'id = ?', whereArgs: ['chat-deleted']);
      final items = await favoriteRepo.listFavorites();
      expect(items, hasLength(1));
      expect(items.first.contentSnapshot, '求 y=x² 顶点坐标');
      expect(items.first.topic, '二次函数');
    });
  });

  group('收藏动作 (Sprint 3.1/3.2)', () {
    test('getByMessage / removeByMessage / collectedMessageIds', () async {
      await favoriteRepo.addFavorite(
        sessionId: 's-1',
        messageId: 'm-1',
        messageType: 'user',
        contentSnapshot: '题目一',
      );
      await favoriteRepo.addFavorite(
        sessionId: 's-1',
        messageId: 'm-2',
        messageType: 'agent',
        contentSnapshot: '讲解二',
        topic: '二次函数',
      );

      final got = await favoriteRepo.getByMessage('s-1', 'm-2');
      expect(got, isNotNull);
      expect(got!.topic, '二次函数');

      final ids = await favoriteRepo.collectedMessageIds('s-1');
      expect(ids.toSet(), {'m-1', 'm-2'});

      // 取消收藏 → 记录移除
      expect(await favoriteRepo.removeByMessage('s-1', 'm-1'), isTrue);
      expect(await favoriteRepo.getByMessage('s-1', 'm-1'), isNull);
      expect(await favoriteRepo.collectedMessageIds('s-1'), ['m-2']);
      // 不存在 → 返回 false
      expect(await favoriteRepo.removeByMessage('s-1', 'm-999'), isFalse);
    });

    test('markMastered 置 mastered;removeFavorite 移除(6.3)', () async {
      final f = await favoriteRepo.addFavorite(
        sessionId: 's-1',
        messageId: 'm-1',
        messageType: 'user',
        contentSnapshot: '题目',
      );
      expect(await favoriteRepo.markMastered(f!.id), isTrue);
      expect((await favoriteRepo.getByMessage('s-1', 'm-1'))!.status, 'mastered');
      // 已掌握记录仍在列表(移入已掌握筛选)
      expect(await favoriteRepo.listFavorites(), hasLength(1));
      expect(await favoriteRepo.removeFavorite(f.id), isTrue);
      expect(await favoriteRepo.getByMessage('s-1', 'm-1'), isNull);
    });
  });

  group('统一降级 (Sprint 0.3)', () {
    late ProfileRepository brokenProfile;
    late FavoriteRepository brokenFavorite;
    late KnowledgeRepository brokenKnowledge;

    setUp(() {
      Future<Database> broken() => throw Exception('db 不可用');
      brokenProfile = ProfileRepository(dao: ProfileDao(dbProvider: broken));
      brokenFavorite = FavoriteRepository(
        dao: FavoriteDao(dbProvider: broken),
        profile: brokenProfile,
      );
      brokenKnowledge = KnowledgeRepository(
        dao: KnowledgeDao(dbProvider: broken),
        profile: brokenProfile,
      );
    });

    test('读失败降级为空列表/空统计,不抛异常', () async {
      expect(await brokenProfile.listTopics(), isEmpty);
      expect(await brokenProfile.getTopic('x'), isNull);
      expect(await brokenProfile.existsTopic('x'), isFalse);
    });

    test('写失败降级为 false/null,不抛异常', () async {
      expect(await brokenProfile.upsertTopic(const Profile(topic: 'x')), isFalse);
      expect(await brokenProfile.findOrCreateTopic('x'), isNull);
      expect(await brokenFavorite.addFavorite(
            sessionId: 's',
            messageId: 'm',
            messageType: 'user',
            contentSnapshot: 'c',
          ),
          isNull);
      expect(await brokenKnowledge.adoptNote(contentSnapshot: 'c', sessionId: 's'),
          isNull);
    });
  });
}
