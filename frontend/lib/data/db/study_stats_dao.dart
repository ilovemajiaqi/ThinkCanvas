// StudyStatsDao 学习统计 DAO(PRD 6.3.3)
// 实时计算,不落库;完成/中止口径:中止(status=aborted)与空会话不计入完成会话数
import 'dart:convert';

import 'package:sqflite/sqflite.dart';

import '../models/learning_stats.dart';
import 'app_schema.dart';
import 'db_provider.dart';

/// 中止会话状态(排除统计)
const String kAbortedStatus = 'aborted';

class StudyStatsDao {
  final DbProvider _db;

  StudyStatsDao({DbProvider? dbProvider}) : _db = dbProvider ?? defaultDbProvider();

  Future<Database> get _d => _db();

  /// 完成的会话数:排除中止,且排除从未发消息的空会话
  Future<int> countSessions() async {
    final d = await _d;
    final rows = await d.rawQuery(
      'SELECT COUNT(*) AS c FROM $kChatTable '
      "WHERE ${ChatCols.status} != '$kAbortedStatus' AND ${ChatCols.messages} != '[]'",
    );
    return (rows.first['c'] as int?) ?? 0;
  }

  /// 用户消息题目数(文字与图片提问,messages JSON 中 type=user;排除中止会话)
  Future<int> countUserQuestions() async {
    final d = await _d;
    final rows = await d.query(
      kChatTable,
      columns: [ChatCols.messages],
      where: '${ChatCols.status} != ?',
      whereArgs: [kAbortedStatus],
    );
    var count = 0;
    for (final row in rows) {
      count += _countUserMessages(row[ChatCols.messages] as String? ?? '[]');
    }
    return count;
  }

  /// 累计学习时长(创建到最近更新,以 updated_at - created_at 累加,含中止会话)
  Future<Duration> totalDuration() async {
    final d = await _d;
    final rows =
        await d.query(kChatTable, columns: [ChatCols.createdAt, ChatCols.updatedAt]);
    var ms = 0;
    for (final row in rows) {
      final created = DateTime.tryParse(row[ChatCols.createdAt] as String? ?? '');
      final updated = DateTime.tryParse(row[ChatCols.updatedAt] as String? ?? '');
      if (created != null && updated != null && updated.isAfter(created)) {
        ms += updated.difference(created).inMilliseconds;
      }
    }
    return Duration(milliseconds: ms);
  }

  /// 本周统计(PRD 6.3.1,周一为周起点)
  /// [now] 当前时间(默认系统时间),用于确定"本周"窗口
  Future<WeekStats> weeklyStats({DateTime? now}) async {
    final reference = now ?? DateTime.now();
    final weekStart = _weekStart(reference);
    final weekEnd = weekStart.add(const Duration(days: 7));
    final nowUtc = reference.toUtc();

    final d = await _d;
    final rows = await d.query(kChatTable,
        columns: [
          ChatCols.createdAt,
          ChatCols.updatedAt,
          ChatCols.status,
          ChatCols.messages,
        ]);

    var sessionCount = 0;
    var durationMs = 0;
    var questionCount = 0;
    for (final row in rows) {
      final created = DateTime.tryParse(row[ChatCols.createdAt] as String? ?? '');
      if (created == null) continue;
      final updated = DateTime.tryParse(row[ChatCols.updatedAt] as String? ?? '');
      final status = row[ChatCols.status] as String? ?? 'pending';
      final hasMessages =
          (row[ChatCols.messages] as String? ?? '[]') != '[]';
      final inWeek = !created.isBefore(weekStart) && created.isBefore(weekEnd);

      // 会话数/题目数:本周创建、未中止(空会话不计入会话数)
      if (inWeek && status != kAbortedStatus) {
        if (hasMessages) sessionCount++;
        questionCount += _countUserMessages(row[ChatCols.messages] as String? ?? '[]');
      }
      // 时长:会话时间窗与本周窗口的交集段(跨天/跨周切分,含中止会话)
      if (updated != null && updated.isAfter(created)) {
        final overlapStart = created.isAfter(weekStart) ? created : weekStart;
        var overlapEnd = updated.isBefore(weekEnd) ? updated : weekEnd;
        if (overlapEnd.isAfter(nowUtc)) overlapEnd = nowUtc;
        if (overlapEnd.isAfter(overlapStart)) {
          durationMs += overlapEnd.difference(overlapStart).inMilliseconds;
        }
      }
    }
    return WeekStats(
      sessionCount: sessionCount,
      duration: Duration(milliseconds: durationMs),
      questionCount: questionCount,
    );
  }

  /// 连续学习天数:自最近会话日期向前连续存在会话的天数;中断 >1 天重计;上限 365
  Future<int> streakDays() async {
    final d = await _d;
    final rows = await d.query(kChatTable, columns: [ChatCols.createdAt]);
    final dates = <DateTime>{};
    for (final row in rows) {
      final t = DateTime.tryParse(row[ChatCols.createdAt] as String? ?? '');
      if (t != null) dates.add(DateTime(t.year, t.month, t.day));
    }
    if (dates.isEmpty) return 0;
    final sorted = dates.toList()..sort();
    var streak = 1;
    var current = sorted.last;
    for (var i = sorted.length - 2; i >= 0; i--) {
      final prev = sorted[i];
      if (current.difference(prev).inDays == 1) {
        streak++;
        current = prev;
      } else {
        break;
      }
    }
    return streak > 365 ? 365 : streak;
  }

  /// 聚合计算(完成/中止口径见 countSessions)
  Future<LearningStats> compute() async {
    return LearningStats(
      completedSessionCount: await countSessions(),
      questionCount: await countUserQuestions(),
      totalDuration: await totalDuration(),
      streakDays: await streakDays(),
    );
  }

  int _countUserMessages(String raw) {
    var count = 0;
    try {
      final list = (jsonDecode(raw) as List? ?? const []);
      for (final m in list) {
        if (m is Map && m['type'] == 'user') count++;
      }
    } catch (_) {
      // 单条损坏忽略
    }
    return count;
  }

  /// 本周起点:周一 00:00(本地时区)
  DateTime _weekStart(DateTime reference) {
    final local = reference.toLocal();
    final monday = DateTime(local.year, local.month, local.day)
        .subtract(Duration(days: local.weekday - 1));
    return monday.toUtc();
  }
}
