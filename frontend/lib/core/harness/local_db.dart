// 本地数据库(sqflite)- 单表 chat,复刻后端 models/chat.py
// D33: 表结构 1:1 复刻后端
import 'dart:convert';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';
import 'package:uuid/uuid.dart';

const _uuid = Uuid();

class LocalDb {
  static final LocalDb _instance = LocalDb._internal();
  factory LocalDb() => _instance;
  LocalDb._internal();

  Database? _db;

  Future<Database> get db async {
    if (_db != null) return _db!;
    _db = await _init();
    return _db!;
  }

  Future<Database> _init() async {
    final dir = await getApplicationDocumentsDirectory();
    final path = p.join(dir.path, 'thinkcanvas.db');
    return openDatabase(
      path,
      version: 1,
      onCreate: (db, v) async {
        await db.execute('''
          CREATE TABLE chat (
            id TEXT PRIMARY KEY,
            title TEXT NOT NULL DEFAULT 'New Chat',
            created_at TEXT NOT NULL,
            updated_at TEXT NOT NULL,
            pages TEXT NOT NULL DEFAULT '[]',
            messages TEXT NOT NULL DEFAULT '[]',
            context TEXT NOT NULL DEFAULT '{"agent":[]}',
            status TEXT NOT NULL DEFAULT 'pending'
          )
        ''');
        await db.execute(
            'CREATE INDEX idx_chat_updated ON chat(updated_at DESC)');
      },
    );
  }

  // ===== Chat CRUD =====

  Future<List<Map<String, dynamic>>> listChats() async {
    final d = await db;
    final rows = await d.query('chat', orderBy: 'updated_at DESC');
    return rows.map(_rowToMeta).toList();
  }

  Future<Map<String, dynamic>?> getChat(String id) async {
    final d = await db;
    final rows = await d.query('chat', where: 'id = ?', whereArgs: [id]);
    if (rows.isEmpty) return null;
    return _rowToFull(rows.first);
  }

  Future<Map<String, dynamic>> createChat({String title = 'New Chat'}) async {
    final d = await db;
    final now = DateTime.now().toUtc().toIso8601String();
    final id = _uuid.v4();
    final row = {
      'id': id,
      'title': title,
      'created_at': now,
      'updated_at': now,
      'pages': '[]',
      'messages': '[]',
      'context': '{"agent":[]}',
      'status': 'pending',
    };
    await d.insert('chat', row);
    return _rowToMeta(row);
  }

  Future<void> deleteChat(String id) async {
    final d = await db;
    await d.delete('chat', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> updateTitle(String id, String title) async {
    final d = await db;
    await d.update(
      'chat',
      {'title': title, 'updated_at': DateTime.now().toUtc().toIso8601String()},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> updateStatus(String id, String status) async {
    final d = await db;
    await d.update(
      'chat',
      {'status': status, 'updated_at': DateTime.now().toUtc().toIso8601String()},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// 完整更新对话(含 pages/messages/context/status)
  Future<void> updateChat(Map<String, dynamic> chat) async {
    final d = await db;
    await d.update(
      'chat',
      {
        'pages': jsonEncode(chat['pages'] ?? []),
        'messages': jsonEncode(chat['messages'] ?? []),
        'context': jsonEncode(chat['context'] ?? {'agent': []}),
        'status': chat['status'] ?? 'pending',
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      },
      where: 'id = ?',
      whereArgs: [chat['id']],
    );
  }

  // ===== 行转换 =====

  Map<String, dynamic> _rowToMeta(Map<String, dynamic> row) {
    return {
      'id': row['id'],
      'title': row['title'],
      'createdAt': row['created_at'],
      'updatedAt': row['updated_at'],
      'status': row['status'],
    };
  }

  Map<String, dynamic> _rowToFull(Map<String, dynamic> row) {
    return {
      ..._rowToMeta(row),
      'pages': jsonDecode(row['pages'] as String) as List<dynamic>,
      'messages': jsonDecode(row['messages'] as String) as List<dynamic>,
      'context': jsonDecode(row['context'] as String) as Map<String, dynamic>,
    };
  }
}

// 全局单例
final localDb = LocalDb();
