// ProfileDao 学生档案 DAO(PRD 6.1.5,表结构见 app_schema.dart)
// 纯数据访问,不包含业务规则(业务规则在 Repository 层)
import 'dart:convert';

import 'package:sqflite/sqflite.dart';

import '../models/mastery_level.dart';
import '../models/profile.dart';
import 'app_schema.dart';
import 'db_provider.dart';

class ProfileDao {
  final DbProvider _db;

  ProfileDao({DbProvider? dbProvider}) : _db = dbProvider ?? defaultDbProvider();

  Future<Database> get _d => _db();

  Map<String, dynamic> _toRow(Profile p) {
    return {
      ProfileCols.topic: p.topic,
      ProfileCols.mastery: p.mastery.wireValue,
      ProfileCols.sessionCount: p.sessionCount,
      ProfileCols.lastStudiedAt: p.lastStudiedAt?.toIso8601String(),
      ProfileCols.masteryHistory: jsonEncode(p.masteryHistory),
      ProfileCols.locked: p.locked ? 1 : 0,
    };
  }

  Profile _fromRow(Map<String, dynamic> row) {
    return Profile(
      topic: row[ProfileCols.topic] as String,
      mastery: MasteryLevelX.fromWireValue(row[ProfileCols.mastery] as String?),
      sessionCount: row[ProfileCols.sessionCount] as int? ?? 0,
      lastStudiedAt: _parseDateTime(row[ProfileCols.lastStudiedAt] as String?),
      masteryHistory: _parseHistory(row[ProfileCols.masteryHistory] as String?),
      locked: (row[ProfileCols.locked] as int? ?? 0) == 1,
    );
  }

  DateTime? _parseDateTime(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    return DateTime.tryParse(raw);
  }

  List<Map<String, dynamic>> _parseHistory(String? raw) {
    if (raw == null || raw.isEmpty) return const [];
    try {
      final list = (jsonDecode(raw) as List).cast<Map<String, dynamic>>();
      return list;
    } catch (_) {
      return const [];
    }
  }

  // ===== CRUD =====

  Future<List<Profile>> list({MasteryLevel? mastery}) async {
    final d = await _d;
    final rows = mastery == null
        ? await d.query(kProfileTable, orderBy: '${ProfileCols.topic} COLLATE NOCASE')
        : await d.query(
            kProfileTable,
            where: '${ProfileCols.mastery} = ?',
            whereArgs: [mastery.wireValue],
          );
    return rows.map(_fromRow).toList();
  }

  /// 待巩固清单:reviewing/unknown,按最近学习时间升序(最久未复习在前)
  Future<List<Profile>> listConsolidating() async {
    final d = await _d;
    final rows = await d.rawQuery('''
      SELECT * FROM $kProfileTable
      WHERE ${ProfileCols.mastery} IN ('reviewing', 'unknown')
      ORDER BY ${ProfileCols.lastStudiedAt} IS NULL, ${ProfileCols.lastStudiedAt} ASC
    ''');
    return rows.map(_fromRow).toList();
  }

  Future<Profile?> get(String topic) async {
    final d = await _d;
    final rows = await d.query(
      kProfileTable,
      where: '${ProfileCols.topic} = ?',
      whereArgs: [topic],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return _fromRow(rows.first);
  }

  Future<bool> exists(String topic) async {
    final d = await _d;
    final rows = await d.query(
      kProfileTable,
      columns: [ProfileCols.topic],
      where: '${ProfileCols.topic} = ?',
      whereArgs: [topic],
      limit: 1,
    );
    return rows.isNotEmpty;
  }

  /// 插入或整行替换(主键冲突则覆盖)
  Future<void> upsert(Profile p) async {
    final d = await _d;
    await d.insert(
      kProfileTable,
      _toRow(p),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  /// 仅更新掌握度字段,并追加历史记录
  /// [locked] 为 null 时保持数据库既有值(隐式推断不改动锁定状态)
  Future<void> updateMastery(
    String topic, {
    required MasteryLevel newMastery,
    bool? locked,
    int sessionIncrement = 0,
    DateTime? lastStudiedAt,
  }) async {
    final d = await _d;
    final current = await get(topic);
    final history = [
      ...?current?.masteryHistory,
      MasteryRecord(
        at: lastStudiedAt ?? DateTime.now().toUtc(),
        from: current?.mastery ?? MasteryLevel.unknown,
        to: newMastery,
      ).toJson(),
    ];
    await d.update(
      kProfileTable,
      {
        ProfileCols.mastery: newMastery.wireValue,
        if (locked != null) ProfileCols.locked: locked ? 1 : 0,
        ProfileCols.masteryHistory: jsonEncode(history),
        if (sessionIncrement > 0)
          ProfileCols.sessionCount:
              (current?.sessionCount ?? 0) + sessionIncrement,
        if (lastStudiedAt != null)
          ProfileCols.lastStudiedAt: lastStudiedAt.toIso8601String(),
      },
      where: '${ProfileCols.topic} = ?',
      whereArgs: [topic],
    );
  }

  Future<void> delete(String topic) async {
    final d = await _d;
    await d.delete(kProfileTable, where: '${ProfileCols.topic} = ?', whereArgs: [topic]);
  }

  Future<int> count() async {
    final d = await _d;
    final result = await d.rawQuery('SELECT COUNT(*) AS c FROM $kProfileTable');
    return (result.first['c'] as int?) ?? 0;
  }
}
