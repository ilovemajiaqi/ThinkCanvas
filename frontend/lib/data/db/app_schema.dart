// 本地数据库 Schema 与迁移(Sprint 0)
// 学习数据四表:chat(MVP 既有) + profile/favorites/knowledge_items(新增)
// SQL 常量与 LocalDb、单测共用,保证迁移可测
import 'package:sqflite/sqflite.dart';

/// 当前数据库版本(chat 表 = v1,学习数据表 = v2)
const int appDbVersion = 2;

// ===== 表名 =====
const String kChatTable = 'chat';
const String kProfileTable = 'profile';
const String kFavoritesTable = 'favorites';
const String kKnowledgeTable = 'knowledge_items';

// ===== chat 表(MVP 既有,保持不变) =====
const String createChatTableSql = '''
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
''';

const String createChatIndexSql =
    'CREATE INDEX idx_chat_updated ON chat(updated_at DESC)';

// ===== profile 表(PRD 6.1.5 学生档案) =====
const String createProfileTableSql = '''
  CREATE TABLE profile (
    topic TEXT PRIMARY KEY,
    mastery TEXT NOT NULL DEFAULT 'unknown',
    session_count INTEGER NOT NULL DEFAULT 0,
    last_studied_at TEXT,
    mastery_history TEXT NOT NULL DEFAULT '[]',
    locked INTEGER NOT NULL DEFAULT 0
  )
''';

// ===== favorites 表(PRD 6.2.5 错题本) =====
const String createFavoritesTableSql = '''
  CREATE TABLE favorites (
    id TEXT PRIMARY KEY,
    session_id TEXT NOT NULL,
    message_id TEXT NOT NULL,
    message_type TEXT NOT NULL,
    content_snapshot TEXT NOT NULL,
    topic TEXT,
    collected_at TEXT NOT NULL,
    status TEXT NOT NULL DEFAULT 'pending'
  )
''';

const String createFavoritesTopicIndexSql =
    'CREATE INDEX idx_favorites_topic ON favorites(topic)';
const String createFavoritesStatusIndexSql =
    'CREATE INDEX idx_favorites_status ON favorites(status)';

// ===== knowledge_items 表(PRD 6.10.5 知识库) =====
const String createKnowledgeTableSql = '''
  CREATE TABLE knowledge_items (
    id TEXT PRIMARY KEY,
    content_snapshot TEXT NOT NULL,
    session_id TEXT NOT NULL,
    topic TEXT,
    adopted_at TEXT NOT NULL
  )
''';

const String createKnowledgeTopicIndexSql =
    'CREATE INDEX idx_knowledge_topic ON knowledge_items(topic)';

// ===== 列名常量 =====
abstract final class ChatCols {
  static const id = 'id';
  static const title = 'title';
  static const createdAt = 'created_at';
  static const updatedAt = 'updated_at';
  static const pages = 'pages';
  static const messages = 'messages';
  static const context = 'context';
  static const status = 'status';
}

abstract final class ProfileCols {
  static const topic = 'topic';
  static const mastery = 'mastery';
  static const sessionCount = 'session_count';
  static const lastStudiedAt = 'last_studied_at';
  static const masteryHistory = 'mastery_history';
  static const locked = 'locked';
}

abstract final class FavoriteCols {
  static const id = 'id';
  static const sessionId = 'session_id';
  static const messageId = 'message_id';
  static const messageType = 'message_type';
  static const contentSnapshot = 'content_snapshot';
  static const topic = 'topic';
  static const collectedAt = 'collected_at';
  static const status = 'status';
}

abstract final class KnowledgeCols {
  static const id = 'id';
  static const contentSnapshot = 'content_snapshot';
  static const sessionId = 'session_id';
  static const topic = 'topic';
  static const adoptedAt = 'adopted_at';
}

// ===== 建表 =====
/// 全新安装:创建全部表(chat v1 + 学习数据 v2)
Future<void> createAllTables(Database db) async {
  await db.execute(createChatTableSql);
  await db.execute(createChatIndexSql);
  await createLearningTables(db);
}

/// 学习数据表(profile/favorites/knowledge_items + 索引)
Future<void> createLearningTables(Database db) async {
  await db.execute(createProfileTableSql);
  await db.execute(createFavoritesTableSql);
  await db.execute(createFavoritesTopicIndexSql);
  await db.execute(createFavoritesStatusIndexSql);
  await db.execute(createKnowledgeTableSql);
  await db.execute(createKnowledgeTopicIndexSql);
}

/// 迁移(onUpgrade):旧库升级到当前版本,不破坏既有 chat 表
Future<void> migrateDb(Database db, int oldVersion, int newVersion) async {
  if (oldVersion < 2 && newVersion >= 2) {
    await createLearningTables(db);
  }
}
