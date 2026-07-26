// 迁移测试(Sprint 0.1):v1(仅 chat)升到 v2,chat 数据完好 + 新表可用
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

import 'package:thinkcanvas/data/db/profile_dao.dart';
import 'package:thinkcanvas/data/db/favorite_dao.dart';
import 'package:thinkcanvas/data/db/knowledge_dao.dart';
import 'package:thinkcanvas/data/models/favorite_item.dart';
import 'package:thinkcanvas/data/models/knowledge_item.dart';
import 'package:thinkcanvas/data/models/profile.dart';

import 'test_helpers.dart';

void main() {
  late Directory tempDir;
  late String dbPath;

  setUpAll(initTestFfi);

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('tc_migration_');
    dbPath = p.join(tempDir.path, 'migration_test.db');
  });

  tearDown(() async {
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  test('v1 库含 chat 数据 → 迁移 v2:chat 数据完好,新表可用', () async {
    // 1. 以 v1 建库并写入 chat 数据
    final v1 = await openV1Db(dbPath);
    final now = DateTime.utc(2026, 7, 21, 8, 0).toIso8601String();
    await v1.insert('chat', {
      'id': 'chat-1',
      'title': '二次函数图像与性质',
      'created_at': now,
      'updated_at': now,
      'pages': '[{"id":"p1","type":"mermaid","title":"t","steps":[]}]',
      'messages': '[{"type":"user","id":"m1","text":"你好"}]',
      'context': '{"agent":[]}',
      'status': 'pending',
    });
    await v1.close();

    // 2. 以 v2 打开,触发 onUpgrade
    final v2 = await openV2Db(dbPath);

    // chat 数据完好
    final rows = await v2.query('chat');
    expect(rows, hasLength(1));
    expect(rows.first['id'], 'chat-1');
    expect(rows.first['title'], '二次函数图像与性质');
    expect(rows.first['status'], 'pending');

    // 新表全部可用
    final profileDao = ProfileDao(dbProvider: providerFor(v2));
    await profileDao.upsert(_profile('二次函数'));
    expect((await profileDao.list()).length, 1);

    final favoriteDao = FavoriteDao(dbProvider: providerFor(v2));
    await favoriteDao.insert(_favorite());
    expect(await favoriteDao.count(), 1);

    final knowledgeDao = KnowledgeDao(dbProvider: providerFor(v2));
    await knowledgeDao.insert(_knowledge());
    expect(await knowledgeDao.count(), 1);

    await v2.close();
  });

  test('全新 v2 安装创建全部表', () async {
    final db = await openInMemoryDb();
    expect(await db.query('chat'), isEmpty);
    expect(await db.query('profile'), isEmpty);
    expect(await db.query('favorites'), isEmpty);
    expect(await db.query('knowledge_items'), isEmpty);
    await db.close();
  });
}

Profile _profile(String topic) => Profile(topic: topic);

FavoriteItem _favorite() => FavoriteItem(
      id: 'f-1',
      sessionId: 'chat-1',
      messageId: 'm-1',
      messageType: 'user',
      contentSnapshot: '题目',
      collectedAt: DateTime.utc(2026, 7, 21),
    );

KnowledgeItem _knowledge() => KnowledgeItem(
      id: 'k-1',
      contentSnapshot: '笔记',
      sessionId: 'chat-1',
      adoptedAt: DateTime.utc(2026, 7, 21),
    );
