// LearningDataService 单测(Sprint 0.5):清空学习数据且不影响 BYOK 配置
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite/sqflite.dart';

import 'package:thinkcanvas/data/db/app_schema.dart';
import 'package:thinkcanvas/data/db/favorite_dao.dart';
import 'package:thinkcanvas/data/db/knowledge_dao.dart';
import 'package:thinkcanvas/data/db/profile_dao.dart';
import 'package:thinkcanvas/data/services/learning_data_service.dart';
import 'package:thinkcanvas/data/models/favorite_item.dart';
import 'package:thinkcanvas/data/models/knowledge_item.dart';
import 'package:thinkcanvas/data/models/profile.dart';

import 'test_helpers.dart';

void main() {
  late Database db;
  late LearningDataService service;

  setUpAll(initTestFfi);

  setUp(() async {
    db = await openInMemoryDb();
    service = LearningDataService(dbProvider: providerFor(db));
  });

  tearDown(() => db.close());

  Future<void> seedData() async {
    await db.insert('chat', {
      'id': 'chat-1',
      'title': '会话',
      'created_at': '2026-07-21T08:00:00.000Z',
      'updated_at': '2026-07-21T08:00:00.000Z',
      'pages': '[]',
      'messages': '[]',
      'context': '{"agent":[]}',
      'status': 'pending',
    });
    await ProfileDao(dbProvider: providerFor(db))
        .upsert(const Profile(topic: '二次函数'));
    await FavoriteDao(dbProvider: providerFor(db)).insert(FavoriteItem(
      id: 'f-1',
      sessionId: 'chat-1',
      messageId: 'm-1',
      messageType: 'user',
      contentSnapshot: '题目',
      collectedAt: DateTime.utc(2026, 7, 21),
    ));
    await KnowledgeDao(dbProvider: providerFor(db)).insert(KnowledgeItem(
      id: 'k-1',
      contentSnapshot: '笔记',
      sessionId: 'chat-1',
      adoptedAt: DateTime.utc(2026, 7, 21),
    ));
  }

  test('clearAll 清空四张表', () async {
    await seedData();
    final ok = await service.clearAll();
    expect(ok, isTrue);
    expect(await db.query('chat'), isEmpty);
    expect(await db.query('profile'), isEmpty);
    expect(await db.query('favorites'), isEmpty);
    expect(await db.query('knowledge_items'), isEmpty);
  });

  test('clearAll 后库仍可用(BYOK 配置在安全存储,不在此库内,不受影响)', () async {
    await seedData();
    await service.clearAll();
    // 清空后可正常再写入
    await ProfileDao(dbProvider: providerFor(db))
        .upsert(const Profile(topic: '新知识点'));
    expect(await ProfileDao(dbProvider: providerFor(db)).count(), 1);
    // 表结构完好
    expect(await db.getVersion(), appDbVersion);
  });

  test('clearLearningOnly 保留会话,仅清学习数据', () async {
    await seedData();
    final ok = await service.clearLearningOnly();
    expect(ok, isTrue);
    expect(await db.query('chat'), hasLength(1));
    expect(await db.query('profile'), isEmpty);
    expect(await db.query('favorites'), isEmpty);
    expect(await db.query('knowledge_items'), isEmpty);
  });
}
