// FavoriteDao 错题本 DAO(PRD 6.2.5,表结构见 app_schema.dart)
// 纯数据访问,不包含业务规则
import 'package:sqflite/sqflite.dart';

import '../models/favorite_item.dart';
import 'app_schema.dart';
import 'db_provider.dart';

class FavoriteDao {
  final DbProvider _db;

  FavoriteDao({DbProvider? dbProvider}) : _db = dbProvider ?? defaultDbProvider();

  Future<Database> get _d => _db();

  Map<String, dynamic> _toRow(FavoriteItem f) {
    return {
      FavoriteCols.id: f.id,
      FavoriteCols.sessionId: f.sessionId,
      FavoriteCols.messageId: f.messageId,
      FavoriteCols.messageType: f.messageType,
      FavoriteCols.contentSnapshot: f.contentSnapshot,
      FavoriteCols.topic: f.topic,
      FavoriteCols.collectedAt: f.collectedAt.toIso8601String(),
      FavoriteCols.status: f.status,
    };
  }

  FavoriteItem _fromRow(Map<String, dynamic> row) {
    return FavoriteItem(
      id: row[FavoriteCols.id] as String,
      sessionId: row[FavoriteCols.sessionId] as String,
      messageId: row[FavoriteCols.messageId] as String,
      messageType: row[FavoriteCols.messageType] as String,
      contentSnapshot: row[FavoriteCols.contentSnapshot] as String? ?? '',
      topic: row[FavoriteCols.topic] as String?,
      collectedAt: DateTime.tryParse(row[FavoriteCols.collectedAt] as String) ??
          DateTime.fromMillisecondsSinceEpoch(0),
      status: row[FavoriteCols.status] as String? ?? 'pending',
    );
  }

  // ===== CRUD =====

  Future<void> insert(FavoriteItem f) async {
    final d = await _d;
    await d.insert(kFavoritesTable, _toRow(f));
  }

  Future<FavoriteItem?> get(String id) async {
    final d = await _d;
    final rows = await d.query(
      kFavoritesTable,
      where: '${FavoriteCols.id} = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return _fromRow(rows.first);
  }

  Future<List<FavoriteItem>> list({String? status, String? topic}) async {
    final d = await _d;
    final where = <String>[];
    final args = <Object?>[];
    if (status != null) {
      where.add('${FavoriteCols.status} = ?');
      args.add(status);
    }
    if (topic != null) {
      where.add('${FavoriteCols.topic} = ?');
      args.add(topic);
    }
    final rows = await d.query(
      kFavoritesTable,
      where: where.isEmpty ? null : where.join(' AND '),
      whereArgs: args.isEmpty ? null : args,
      orderBy: '${FavoriteCols.collectedAt} DESC',
    );
    return rows.map(_fromRow).toList();
  }

  Future<bool> exists(String id) async {
    final d = await _d;
    final rows = await d.query(
      kFavoritesTable,
      columns: [FavoriteCols.id],
      where: '${FavoriteCols.id} = ?',
      whereArgs: [id],
      limit: 1,
    );
    return rows.isNotEmpty;
  }

  /// 是否已收藏某会话内某消息(星标切换用)
  Future<bool> isCollected(String sessionId, String messageId) async {
    final d = await _d;
    final rows = await d.query(
      kFavoritesTable,
      columns: [FavoriteCols.id],
      where: '${FavoriteCols.sessionId} = ? AND ${FavoriteCols.messageId} = ?',
      whereArgs: [sessionId, messageId],
      limit: 1,
    );
    return rows.isNotEmpty;
  }

  /// 按会话+消息查找收藏记录(取消收藏需取 id)
  Future<FavoriteItem?> getByMessage(String sessionId, String messageId) async {
    final d = await _d;
    final rows = await d.query(
      kFavoritesTable,
      where: '${FavoriteCols.sessionId} = ? AND ${FavoriteCols.messageId} = ?',
      whereArgs: [sessionId, messageId],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return _fromRow(rows.first);
  }

  /// 某会话内全部已收藏消息 id(星标常驻态用)
  Future<List<String>> listMessageIdsBySession(String sessionId) async {
    final d = await _d;
    final rows = await d.query(
      kFavoritesTable,
      columns: [FavoriteCols.messageId],
      where: '${FavoriteCols.sessionId} = ?',
      whereArgs: [sessionId],
    );
    return rows.map((r) => r[FavoriteCols.messageId] as String).toList();
  }

  Future<void> updateStatus(String id, String status) async {
    final d = await _d;
    await d.update(
      kFavoritesTable,
      {FavoriteCols.status: status},
      where: '${FavoriteCols.id} = ?',
      whereArgs: [id],
    );
  }

  Future<void> updateTopic(String id, String? topic) async {
    final d = await _d;
    await d.update(
      kFavoritesTable,
      {FavoriteCols.topic: topic},
      where: '${FavoriteCols.id} = ?',
      whereArgs: [id],
    );
  }

  Future<void> delete(String id) async {
    final d = await _d;
    await d.delete(kFavoritesTable, where: '${FavoriteCols.id} = ?', whereArgs: [id]);
  }

  Future<int> count({String? status}) async {
    final d = await _d;
    final rows = status == null
        ? await d.rawQuery('SELECT COUNT(*) AS c FROM $kFavoritesTable')
        : await d.rawQuery(
            'SELECT COUNT(*) AS c FROM $kFavoritesTable WHERE ${FavoriteCols.status} = ?',
            [status],
          );
    return (rows.first['c'] as int?) ?? 0;
  }
}
