// FavoriteDao / KnowledgeDao 单测(Sprint 0.1/0.3)
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite/sqflite.dart';

import 'package:thinkcanvas/data/db/favorite_dao.dart';
import 'package:thinkcanvas/data/db/knowledge_dao.dart';
import 'package:thinkcanvas/data/models/favorite_item.dart';
import 'package:thinkcanvas/data/models/knowledge_item.dart';

import 'test_helpers.dart';

void main() {
  late Database db;

  setUpAll(initTestFfi);

  setUp(() async {
    db = await openInMemoryDb();
  });

  tearDown(() => db.close());

  group('FavoriteDao (PRD 6.2.5)', () {
    late FavoriteDao dao;
    setUp(() => dao = FavoriteDao(dbProvider: providerFor(db)));

    test('插入 / 查询 / 计数', () async {
      await dao.insert(_favorite('f-1', topic: '二次函数'));
      await dao.insert(_favorite('f-2', topic: '一元二次方程'));
      expect(await dao.count(), 2);
      expect((await dao.list()).length, 2);
      expect((await dao.list(status: 'pending')).length, 2);
    });

    test('按 status / topic 过滤', () async {
      await dao.insert(_favorite('f-1', topic: '二次函数'));
      await dao.insert(_favorite('f-2', topic: '二次函数', status: 'mastered'));
      await dao.insert(_favorite('f-3', topic: '三角函数'));
      expect((await dao.list(status: 'mastered')).single.id, 'f-2');
      expect((await dao.list(topic: '二次函数')).length, 2);
      expect(await dao.count(status: 'pending'), 2);
    });

    test('isCollected 按 session+message 判断', () async {
      await dao.insert(_favorite('f-1', sessionId: 's-1', messageId: 'm-1'));
      expect(await dao.isCollected('s-1', 'm-1'), isTrue);
      expect(await dao.isCollected('s-1', 'm-2'), isFalse);
    });

    test('getByMessage / listMessageIdsBySession / removeByMessage', () async {
      await dao.insert(_favorite('f-1', sessionId: 's-1', messageId: 'm-1'));
      await dao.insert(_favorite('f-2', sessionId: 's-1', messageId: 'm-2'));
      await dao.insert(_favorite('f-3', sessionId: 's-2', messageId: 'm-9'));

      final got = await dao.getByMessage('s-1', 'm-2');
      expect(got, isNotNull);
      expect(got!.id, 'f-2');
      expect(await dao.getByMessage('s-1', 'm-999'), isNull);

      final ids = await dao.listMessageIdsBySession('s-1');
      expect(ids.toSet(), {'m-1', 'm-2'});
      expect((await dao.listMessageIdsBySession('s-2')), ['m-9']);

      // 取消收藏(removeByMessage 走 Repository)
      expect(await dao.getByMessage('s-1', 'm-1'), isNotNull);
    });

    test('updateStatus / updateTopic / delete', () async {
      await dao.insert(_favorite('f-1', topic: '二次函数'));
      await dao.updateStatus('f-1', 'mastered');
      expect((await dao.get('f-1'))!.status, 'mastered');
      await dao.updateTopic('f-1', '一元二次方程');
      expect((await dao.get('f-1'))!.topic, '一元二次方程');
      await dao.delete('f-1');
      expect(await dao.exists('f-1'), isFalse);
    });

    test('空消息快照允许收藏(降级展示占位)', () async {
      await dao.insert(_favorite('f-1', content: ''));
      final got = await dao.get('f-1');
      expect(got!.contentSnapshot, isEmpty);
    });
  });

  group('KnowledgeDao (PRD 6.10.5)', () {
    late KnowledgeDao dao;
    setUp(() => dao = KnowledgeDao(dbProvider: providerFor(db)));

    test('插入 / 查询 / 计数 / topic 过滤', () async {
      await dao.insert(_knowledge('k-1', topic: '二次函数'));
      await dao.insert(_knowledge('k-2'));
      expect(await dao.count(), 2);
      expect((await dao.list(topic: '二次函数')).length, 1);
    });

    test('updateTopic / delete / exists', () async {
      await dao.insert(_knowledge('k-1', topic: '二次函数'));
      await dao.updateTopic('k-1', '一元二次方程');
      expect((await dao.get('k-1'))!.topic, '一元二次方程');
      expect(await dao.exists('k-1'), isTrue);
      await dao.delete('k-1');
      expect(await dao.exists('k-1'), isFalse);
    });
  });
}

FavoriteItem _favorite(
  String id, {
  String sessionId = 's',
  String messageId = 'm',
  String content = '题目快照',
  String? topic,
  String status = 'pending',
}) {
  return FavoriteItem(
    id: id,
    sessionId: sessionId,
    messageId: messageId,
    messageType: 'user',
    contentSnapshot: content,
    topic: topic,
    collectedAt: DateTime.utc(2026, 7, 21),
    status: status,
  );
}

KnowledgeItem _knowledge(String id, {String? topic}) {
  return KnowledgeItem(
    id: id,
    contentSnapshot: '笔记快照',
    sessionId: 's',
    topic: topic,
    adoptedAt: DateTime.utc(2026, 7, 21),
  );
}
