// Sprint 5 知识库采纳单测:重复采纳检测、会话过滤、编辑知识点/未分类回退
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite/sqflite.dart';

import 'package:thinkcanvas/data/db/knowledge_dao.dart';
import 'package:thinkcanvas/data/db/profile_dao.dart';
import 'package:thinkcanvas/data/repositories/knowledge_repository.dart';
import 'package:thinkcanvas/data/repositories/profile_repository.dart';

import 'test_helpers.dart';

void main() {
  late Database db;
  late ProfileRepository profileRepo;
  late KnowledgeRepository repo;

  setUpAll(initTestFfi);

  setUp(() async {
    db = await openInMemoryDb();
    profileRepo =
        ProfileRepository(dao: ProfileDao(dbProvider: providerFor(db)));
    repo = KnowledgeRepository(
      dao: KnowledgeDao(dbProvider: providerFor(db)),
      profile: profileRepo,
    );
  });

  tearDown(() => db.close());

  group('重复采纳检测 (Sprint 5.1)', () {
    test('同会话同内容 → isAdopted true', () async {
      await repo.adoptNote(contentSnapshot: '二次函数要点', sessionId: 's-1');
      expect(await repo.isAdopted('s-1', '二次函数要点'), isTrue);
    });

    test('不同会话同内容 → 不误判', () async {
      await repo.adoptNote(contentSnapshot: '二次函数要点', sessionId: 's-1');
      expect(await repo.isAdopted('s-2', '二次函数要点'), isFalse);
    });

    test('同会话不同内容 → false', () async {
      await repo.adoptNote(contentSnapshot: '二次函数要点', sessionId: 's-1');
      expect(await repo.isAdopted('s-1', '判别式'), isFalse);
    });
  });

  group('listNotesBySession (Sprint 5.1 已存入态标记)', () {
    test('只返回该会话的记录', () async {
      await repo.adoptNote(contentSnapshot: 'A', sessionId: 's-1');
      await repo.adoptNote(contentSnapshot: 'B', sessionId: 's-2');
      await repo.adoptNote(contentSnapshot: 'C', sessionId: 's-1');
      final notes = await repo.listNotesBySession('s-1');
      expect(notes, hasLength(2));
      expect(notes.map((n) => n.contentSnapshot).toSet(), {'A', 'C'});
    });
  });

  group('updateTopic (Sprint 5.6 编辑知识点)', () {
    test('重新关联知识点并写回命名空间', () async {
      final note = await repo.adoptNote(contentSnapshot: '笔记', sessionId: 's-1');
      expect(await repo.updateTopic(note!.id, '二次函数'), isTrue);
      final updated = (await repo.listNotes()).single;
      expect(updated.topic, '二次函数');
      // 命名空间联动:档案中也存在该 topic
      expect((await profileRepo.listTopics()).single.topic, '二次函数');
    });

    test('移入未分类(topic=null)', () async {
      final note = await repo.adoptNote(
          contentSnapshot: '笔记', sessionId: 's-1', topic: '二次函数');
      expect(await repo.updateTopic(note!.id, null), isTrue);
      final updated = (await repo.listNotes()).single;
      expect(updated.topic, isNull);
    });
  });
}
