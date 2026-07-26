// StudyStatsDao 统计单测(Sprint 0.1/0.3 + Sprint 4.1/4.2)
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite/sqflite.dart';

import 'package:thinkcanvas/data/db/study_stats_dao.dart';

import 'test_helpers.dart';

void main() {
  late Database db;
  late StudyStatsDao dao;

  setUpAll(initTestFfi);

  setUp(() async {
    db = await openInMemoryDb();
    dao = StudyStatsDao(dbProvider: providerFor(db));
  });

  tearDown(() => db.close());

  test('空数据返回零统计', () async {
    final stats = await dao.compute();
    expect(stats.completedSessionCount, 0);
    expect(stats.questionCount, 0);
    expect(stats.totalDuration, Duration.zero);
    expect(stats.streakDays, 0);
  });

  test('会话数 / 用户题目数统计', () async {
    await _insertChat(
      db,
      'c1',
      createdAt: '2026-07-21T08:00:00.000Z',
      updatedAt: '2026-07-21T08:30:00.000Z',
      messages: '''
        [{"type":"user","id":"m1"},{"type":"agent","id":"m2"},{"type":"user","id":"m3"}]
      ''',
    );
    await _insertChat(
      db,
      'c2',
      createdAt: '2026-07-20T08:00:00.000Z',
      updatedAt: '2026-07-20T08:10:00.000Z',
      messages: '''
        [{"type":"user","id":"m4"}]
      ''',
    );
    expect(await dao.countSessions(), 2);
    expect(await dao.countUserQuestions(), 3);
  });

  test('完成会话口径:中止与空会话不计入(Sprint 4.1)', () async {
    await _insertChat(db, 'a',
        createdAt: '2026-07-21T08:00:00.000Z',
        updatedAt: '2026-07-21T09:00:00.000Z',
        messages: '[{"type":"user","id":"m1"}]');
    await _insertChat(db, 'b',
        status: kAbortedStatus,
        createdAt: '2026-07-21T09:00:00.000Z',
        messages: '[{"type":"user","id":"m2"}]');
    await _insertChat(db, 'c',
        createdAt: '2026-07-21T10:00:00.000Z', messages: '[]');
    // 累计时长含中止会话(b2 30min + a 60min)
    await _insertChat(db, 'b2',
        status: kAbortedStatus,
        createdAt: '2026-07-21T09:00:00.000Z',
        updatedAt: '2026-07-21T09:30:00.000Z',
        messages: '[{"type":"user","id":"m2"}]');

    expect(await dao.countSessions(), 1); // 仅 a
    expect(await dao.countUserQuestions(), 1); // 中止会话题目不计入
    expect((await dao.totalDuration()).inMinutes, 60 + 30);
  });

  test('累计学习时长 = updated_at - created_at 累加', () async {
    await _insertChat(db, 'c1',
        createdAt: '2026-07-21T08:00:00.000Z',
        updatedAt: '2026-07-21T08:30:00.000Z');
    await _insertChat(db, 'c2',
        createdAt: '2026-07-21T09:00:00.000Z',
        updatedAt: '2026-07-21T09:10:00.000Z');
    final d = await dao.totalDuration();
    expect(d.inMinutes, 40);
  });

  test('连续学习天数:跨天连续', () async {
    await _insertChat(db, 'c1', createdAt: '2026-07-21T08:00:00.000Z');
    await _insertChat(db, 'c2', createdAt: '2026-07-20T08:00:00.000Z');
    await _insertChat(db, 'c3', createdAt: '2026-07-19T08:00:00.000Z');
    expect(await dao.streakDays(), 3);
  });

  test('连续学习天数:中断超过 1 天重计', () async {
    await _insertChat(db, 'c1', createdAt: '2026-07-21T08:00:00.000Z');
    await _insertChat(db, 'c2', createdAt: '2026-07-18T08:00:00.000Z');
    // 最近会话是 07-21,前一个会话在 07-18(中断 3 天),连续天数 = 1
    expect(await dao.streakDays(), 1);
  });

  test('连续学习天数:同一天多次会话按一天计', () async {
    await _insertChat(db, 'c1', createdAt: '2026-07-21T08:00:00.000Z');
    await _insertChat(db, 'c2', createdAt: '2026-07-21T20:00:00.000Z');
    await _insertChat(db, 'c3', createdAt: '2026-07-20T08:00:00.000Z');
    expect(await dao.streakDays(), 2);
  });

  group('weeklyStats 本周统计 (Sprint 4.1)', () {
    // 基准时间:周二 12:00(本周窗口 = 周一 00:00 ~ 下周一 00:00)
    final base = DateTime(2026, 7, 21, 12, 0);

    test('周内完成会话计入会话/题目/时长;中止与空会话排除', () async {
      await _insertChat(db, 'c1',
          createdAt: base
              .subtract(const Duration(hours: 4))
              .toUtc()
              .toIso8601String(),
          updatedAt: base
              .subtract(const Duration(hours: 3, minutes: 30))
              .toUtc()
              .toIso8601String(),
          messages: '[{"type":"user","id":"m1"}]');
      await _insertChat(db, 'c2',
          status: kAbortedStatus,
          createdAt: base
              .subtract(const Duration(hours: 2))
              .toUtc()
              .toIso8601String(),
          messages: '[{"type":"user","id":"m2"}]');
      await _insertChat(db, 'c3',
          createdAt: base
              .subtract(const Duration(hours: 6))
              .toUtc()
              .toIso8601String(),
          messages: '[]');

      final w = await dao.weeklyStats(now: base);
      expect(w.sessionCount, 1);
      expect(w.questionCount, 1);
      expect(w.duration.inMinutes, 30);
    });

    test('跨周时长切分:仅本周交集段计入', () async {
      // 周六 23:00 创建,下周一 02:00 结束 → 本周(周一 00:00~02:00)计入 2 小时
      final sat = base.subtract(const Duration(days: 3));
      final mon = base.subtract(const Duration(days: 1));
      await _insertChat(db, 'c4',
          createdAt: DateTime(sat.year, sat.month, sat.day, 23, 0)
              .toUtc()
              .toIso8601String(),
          updatedAt: DateTime(mon.year, mon.month, mon.day, 2, 0)
              .toUtc()
              .toIso8601String(),
          messages: '[]');

      final w = await dao.weeklyStats(now: base);
      expect(w.duration.inHours, 2);
      expect(w.sessionCount, 0); // 创建于本周之前,不计会话数
    });

    test('本周之前结束的会话不计入时长', () async {
      final sat = base.subtract(const Duration(days: 3));
      await _insertChat(db, 'c5',
          createdAt: DateTime(sat.year, sat.month, sat.day, 10, 0)
              .toUtc()
              .toIso8601String(),
          updatedAt: DateTime(sat.year, sat.month, sat.day, 11, 0)
              .toUtc()
              .toIso8601String(),
          messages: '[{"type":"user","id":"m1"}]');
      final w = await dao.weeklyStats(now: base);
      expect(w.duration, Duration.zero);
      expect(w.sessionCount, 0);
    });
  });
}

Future<void> _insertChat(
  Database db,
  String id, {
  required String createdAt,
  String? updatedAt,
  String messages = '[]',
  String status = 'pending',
}) async {
  await db.insert('chat', {
    'id': id,
    'title': 'title-$id',
    'created_at': createdAt,
    'updated_at': updatedAt ?? createdAt,
    'pages': '[]',
    'messages': messages,
    'context': '{"agent":[]}',
    'status': status,
  });
}
