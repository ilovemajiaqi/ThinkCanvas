// 笔记页采纳流程 widget 测试(Sprint 5.1/5.2/5.3)
// 存入知识库按钮 → 采纳确认框 → 快照写入 → 已存入态(重复采纳去重)
// 使用内存假 Repository,避免 sqflite FFI 在 FakeAsync 区内挂起
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:thinkcanvas/data/models/client_message.dart';
import 'package:thinkcanvas/data/state/knowledge_provider.dart';
import 'package:thinkcanvas/data/state/profile_provider.dart';
import 'package:thinkcanvas/ui/widgets/notes/notes_view.dart';

import 'fake_repositories.dart';

void main() {
  late FakeProfileRepository profile;
  late FakeKnowledgeRepository repo;

  setUp(() {
    profile = FakeProfileRepository();
    repo = FakeKnowledgeRepository(profile);
  });

  Widget buildSubject() {
    return ProviderScope(
      overrides: [
        knowledgeRepositoryProvider.overrideWithValue(repo),
        profileRepositoryProvider.overrideWithValue(profile),
      ],
      child: MaterialApp(
        home: Scaffold(
          body: NotesView(
            messages: [
              DelayedMessage(
                type: MessageType.note,
                id: 'n1',
                taskId: 't1',
                running: false,
                content: '二次函数图像与性质要点',
              ),
            ],
            pages: const [],
            sessionId: 's-1',
          ),
        ),
      ),
    );
  }

  testWidgets('未采纳 → 每条笔记卡片常驻"存入知识库"按钮', (tester) async {
    await tester.pumpWidget(buildSubject());
    await tester.pumpAndSettle();
    expect(find.text('存入知识库'), findsOneWidget);
    expect(find.text('二次函数图像与性质要点'), findsOneWidget);
  });

  testWidgets('采纳流程:确认框 → 未分类写入 → 已存入态(去重)', (tester) async {
    await tester.pumpWidget(buildSubject());
    await tester.pumpAndSettle();

    // 点击"存入知识库" → 弹出采纳确认框
    await tester.tap(find.text('存入知识库'));
    await tester.pumpAndSettle();
    expect(find.text('确定'), findsOneWidget);
    expect(find.text('未分类'), findsOneWidget);

    // 默认未分类,点确定
    await tester.tap(find.text('确定'));
    await tester.pumpAndSettle();

    // 快照已写入(独立于会话,默认未分类)
    final notes = await repo.listNotes();
    expect(notes.length, 1);
    expect(notes.single.contentSnapshot, '二次函数图像与性质要点');
    expect(notes.single.sessionId, 's-1');
    expect(notes.single.topic, isNull);

    // 已存入态:按钮消失,显示"已存入知识库",重复点击不再产生记录
    expect(find.text('已存入知识库'), findsWidgets);
    expect(find.text('存入知识库'), findsNothing);
    expect((await repo.listNotes()).length, 1);
  });

  testWidgets('采纳时选择已有知识点 → 关联档案命名空间', (tester) async {
    // 档案已存在该知识点
    profile = FakeProfileRepository(seed: ['二次函数']);
    repo = FakeKnowledgeRepository(profile);
    await tester.pumpWidget(buildSubject());
    await tester.pumpAndSettle();

    await tester.tap(find.text('存入知识库'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('二次函数'));
    await tester.tap(find.text('确定'));
    await tester.pumpAndSettle();

    final note = (await repo.listNotes()).single;
    expect(note.topic, '二次函数');
    // 命名空间复用而非新建
    expect(profile.topics.length, 1);
  });

  testWidgets('采纳时新建知识点 → 同步写入档案命名空间', (tester) async {
    await tester.pumpWidget(buildSubject());
    await tester.pumpAndSettle();

    await tester.tap(find.text('存入知识库'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('新建知识点'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(1), '函数图像');
    await tester.tap(find.text('确定'));
    await tester.pumpAndSettle();

    final note = (await repo.listNotes()).single;
    expect(note.topic, '函数图像');
    expect(profile.topics.single.topic, '函数图像');
  });

  testWidgets('取消采纳 → 不写入,笔记保留', (tester) async {
    await tester.pumpWidget(buildSubject());
    await tester.pumpAndSettle();

    await tester.tap(find.text('存入知识库'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('取消'));
    await tester.pumpAndSettle();

    expect(await repo.listNotes(), isEmpty);
    expect(find.text('二次函数图像与性质要点'), findsOneWidget);
    expect(find.text('存入知识库'), findsOneWidget);
  });
}
