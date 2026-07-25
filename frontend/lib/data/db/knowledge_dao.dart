// KnowledgeDao 知识库 DAO(PRD 6.10.5,表结构见 app_schema.dart)
// 纯数据访问,不包含业务规则
import 'package:sqflite/sqflite.dart';

import '../models/knowledge_item.dart';
import 'app_schema.dart';
import 'db_provider.dart';

class KnowledgeDao {
  final DbProvider _db;

  KnowledgeDao({DbProvider? dbProvider})
      : _db = dbProvider ?? defaultDbProvider();

  Future<Database> get _d => _db();

  Map<String, dynamic> _toRow(KnowledgeItem k) {
    return {
      KnowledgeCols.id: k.id,
      KnowledgeCols.contentSnapshot: k.contentSnapshot,
      KnowledgeCols.sessionId: k.sessionId,
      KnowledgeCols.topic: k.topic,
      KnowledgeCols.adoptedAt: k.adoptedAt.toIso8601String(),
    };
  }

  KnowledgeItem _fromRow(Map<String, dynamic> row) {
    return KnowledgeItem(
      id: row[KnowledgeCols.id] as String,
      contentSnapshot: row[KnowledgeCols.contentSnapshot] as String? ?? '',
      sessionId: row[KnowledgeCols.sessionId] as String,
      topic: row[KnowledgeCols.topic] as String?,
      adoptedAt:
          DateTime.tryParse(row[KnowledgeCols.adoptedAt] as String) ??
              DateTime.fromMillisecondsSinceEpoch(0),
    );
  }

  // ===== CRUD =====

  Future<void> insert(KnowledgeItem k) async {
    final d = await _d;
    await d.insert(kKnowledgeTable, _toRow(k));
  }

  Future<KnowledgeItem?> get(String id) async {
    final d = await _d;
    final rows = await d.query(
      kKnowledgeTable,
      where: '${KnowledgeCols.id} = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return _fromRow(rows.first);
  }

  Future<List<KnowledgeItem>> list({String? topic}) async {
    final d = await _d;
    final rows = topic == null
        ? await d.query(kKnowledgeTable, orderBy: '${KnowledgeCols.adoptedAt} DESC')
        : await d.query(
            kKnowledgeTable,
            where: '${KnowledgeCols.topic} = ?',
            whereArgs: [topic],
            orderBy: '${KnowledgeCols.adoptedAt} DESC',
          );
    return rows.map(_fromRow).toList();
  }

  Future<bool> exists(String id) async {
    final d = await _d;
    final rows = await d.query(
      kKnowledgeTable,
      columns: [KnowledgeCols.id],
      where: '${KnowledgeCols.id} = ?',
      whereArgs: [id],
      limit: 1,
    );
    return rows.isNotEmpty;
  }

  /// 查询某会话下的全部记录(采纳去重标记用)
  Future<List<KnowledgeItem>> listBySession(String sessionId) async {
    final d = await _d;
    final rows = await d.query(
      kKnowledgeTable,
      where: '${KnowledgeCols.sessionId} = ?',
      whereArgs: [sessionId],
      orderBy: '${KnowledgeCols.adoptedAt} DESC',
    );
    return rows.map(_fromRow).toList();
  }

  /// 是否存在同会话同内容快照的记录(重复采纳检测,PRD 6.10 采纳制)
  Future<bool> existsBySnapshot(String sessionId, String contentSnapshot) async {
    final d = await _d;
    final rows = await d.query(
      kKnowledgeTable,
      columns: [KnowledgeCols.id],
      where:
          '${KnowledgeCols.sessionId} = ? AND ${KnowledgeCols.contentSnapshot} = ?',
      whereArgs: [sessionId, contentSnapshot],
      limit: 1,
    );
    return rows.isNotEmpty;
  }

  Future<void> updateTopic(String id, String? topic) async {
    final d = await _d;
    await d.update(
      kKnowledgeTable,
      {KnowledgeCols.topic: topic},
      where: '${KnowledgeCols.id} = ?',
      whereArgs: [id],
    );
  }

  Future<void> delete(String id) async {
    final d = await _d;
    await d.delete(kKnowledgeTable, where: '${KnowledgeCols.id} = ?', whereArgs: [id]);
  }

  Future<int> count() async {
    final d = await _d;
    final rows = await d.rawQuery('SELECT COUNT(*) AS c FROM $kKnowledgeTable');
    return (rows.first['c'] as int?) ?? 0;
  }
}
