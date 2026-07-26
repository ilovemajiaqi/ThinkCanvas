// ProfileDao 单测(Sprint 0.1/0.3)
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite/sqflite.dart';

import 'package:thinkcanvas/data/db/profile_dao.dart';
import 'package:thinkcanvas/data/models/mastery_level.dart';
import 'package:thinkcanvas/data/models/profile.dart';

import 'test_helpers.dart';

void main() {
  late Database db;
  late ProfileDao dao;

  setUpAll(initTestFfi);

  setUp(() async {
    db = await openInMemoryDb();
    dao = ProfileDao(dbProvider: providerFor(db));
  });

  tearDown(() => db.close());

  test('空库返回空列表', () async {
    expect(await dao.list(), isEmpty);
    expect(await dao.count(), 0);
  });

  test('插入 / 查询 / 存在判断', () async {
    await dao.upsert(const Profile(topic: '二次函数', mastery: MasteryLevel.reviewing));
    expect(await dao.exists('二次函数'), isTrue);
    expect(await dao.exists('不存在'), isFalse);

    final got = await dao.get('二次函数');
    expect(got, isNotNull);
    expect(got!.mastery, MasteryLevel.reviewing);
  });

  test('主键冲突 upsert 覆盖', () async {
    await dao.upsert(const Profile(topic: '二次函数', sessionCount: 1));
    await dao.upsert(const Profile(topic: '二次函数', sessionCount: 5));
    final got = await dao.get('二次函数');
    expect(got!.sessionCount, 5);
    expect(await dao.count(), 1);
  });

  test('按掌握度过滤', () async {
    await dao.upsert(const Profile(topic: 'a', mastery: MasteryLevel.unknown));
    await dao.upsert(const Profile(topic: 'b', mastery: MasteryLevel.reviewing));
    await dao.upsert(const Profile(topic: 'c', mastery: MasteryLevel.mastered));

    final mastered = await dao.list(mastery: MasteryLevel.mastered);
    expect(mastered.map((p) => p.topic), ['c']);
    final unknown = await dao.list(mastery: MasteryLevel.unknown);
    expect(unknown.map((p) => p.topic), ['a']);
  });

  test('updateMastery 追加历史并更新会话次数/时间', () async {
    await dao.upsert(const Profile(topic: '二次函数'));
    final at = DateTime.utc(2026, 7, 21, 8, 0);
    await dao.updateMastery(
      '二次函数',
      newMastery: MasteryLevel.reviewing,
      sessionIncrement: 1,
      lastStudiedAt: at,
    );
    final got = await dao.get('二次函数');
    expect(got!.mastery, MasteryLevel.reviewing);
    expect(got.sessionCount, 1);
    expect(got.lastStudiedAt, at);
    expect(got.masteryHistory, hasLength(1));
    expect(got.masteryHistory.first['from'], 'unknown');
    expect(got.masteryHistory.first['to'], 'reviewing');
  });

  test('delete 删除成功', () async {
    await dao.upsert(const Profile(topic: '二次函数'));
    await dao.delete('二次函数');
    expect(await dao.exists('二次函数'), isFalse);
    expect(await dao.count(), 0);
  });

  test('locked 布尔持久化', () async {
    await dao.upsert(const Profile(topic: '二次函数', locked: true));
    final got = await dao.get('二次函数');
    expect(got!.locked, isTrue);
  });
}
