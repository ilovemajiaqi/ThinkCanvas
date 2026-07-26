// 知识库页 widget 测试(Sprint 5.4/5.5/5.6)
// 分组/搜索匹配数/来源跳转隐藏/长按删除/详情弹层
// 使用内存假 Repository,避免 sqflite FFI 在 FakeAsync 区内挂起
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:thinkcanvas/data/state/chat_list_provider.dart';
import 'package:thinkcanvas/data/state/knowledge_provider.dart';
import 'package:thinkcanvas/data/state/profile_provider.dart';
import 'package:thinkcanvas/ui/screens/knowledge_page.dart';

import 'fake_repositories.dart';

/// 可控会话列表(避免真实 localDb 文件库)
class _FakeChatList extends ChatListNotifier {
  _FakeChatList(List<Map<String, dynamic>> chats) {
    state = AsyncValue.data(chats);
  }

  @override
  Future<void> refresh() async {}
}

void main() {
  late FakeProfileRepository profile;
  late FakeKnowledgeRepository repo;

  setUp(() {
    profile = FakeProfileRepository();
    repo = FakeKnowledgeRepository(profile);
  });

  Future<void> seed() async {
    await repo.adoptNote(
      contentSnapshot: '二次函数图像与性质要点',
      sessionId: 's-1',
      topic: '二次函数',
    );
    await repo.adoptNote(
      contentSnapshot: '判别式与根的判断',
      sessionId: 's-2',
      topic: '一元二次方程',
    );
    await repo.adoptNote(
      contentSnapshot: '记忆技巧:三角恒等式',
      sessionId: 's-3',
    );
  }

  Future<void> pumpPage(WidgetTester tester) async {
    await tester.pumpWidget(ProviderScope(
      overrides: [
        knowledgeRepositoryProvider.overrideWithValue(repo),
        profileRepositoryProvider.overrideWithValue(profile),
        chatListProvider.overrideWith(
          (ref) => _FakeChatList([
            {'id': 's-1'},
            {'id': 's-2'},
          ]),
        ),
      ],
      child: const MaterialApp(home: KnowledgePage()),
    ));
    await tester.pumpAndSettle();
  }

  testWidgets('按知识点分组 + 未分类组 + 篇数', (tester) async {
    await seed();
    await pumpPage(tester);
    expect(find.text('二次函数'), findsOneWidget);
    expect(find.text('一元二次方程'), findsOneWidget);
    expect(find.text('未分类'), findsOneWidget);
    expect(find.text('1 篇'), findsNWidgets(3));
  });

  testWidgets('搜索实时过滤并显示组内匹配数', (tester) async {
    await seed();
    await pumpPage(tester);
    await tester.enterText(find.byType(TextField), '函数');
    await tester.pumpAndSettle();
    expect(find.text('二次函数'), findsOneWidget);
    expect(find.text('一元二次方程'), findsNothing);
    expect(find.text('未分类'), findsNothing);
    expect(find.text('匹配 1 篇'), findsOneWidget);
  });

  testWidgets('来源会话存在可跳转,已删除则隐藏入口', (tester) async {
    await seed();
    await pumpPage(tester);
    // s-1 / s-2 在会话列表中 → 显示"来自会话"
    expect(find.text('来自会话'), findsNWidgets(2));
    // s-3 会话已删除 → 显示"来源会话已删除"且不可跳转
    expect(find.text('来源会话已删除'), findsOneWidget);
  });

  testWidgets('点击卡片 → 打开详情弹层(全文 + 操作)', (tester) async {
    await seed();
    await pumpPage(tester);
    await tester.tap(find.text('记忆技巧:三角恒等式'));
    await tester.pumpAndSettle();
    expect(find.text('笔记详情'), findsOneWidget);
    expect(find.byIcon(Icons.edit_outlined), findsOneWidget);
    expect(find.byIcon(Icons.delete_outline), findsOneWidget);
    expect(find.text('未分类'), findsWidgets);
    // 来源会话已删除 → 不显示"查看来源会话"
    expect(find.text('查看来源会话'), findsNothing);
  });

  testWidgets('长按删除 → 二次确认 → 只删知识库记录', (tester) async {
    await seed();
    await pumpPage(tester);
    await tester.longPress(find.text('二次函数图像与性质要点'));
    await tester.pumpAndSettle();
    expect(find.text('删除这条笔记?'), findsOneWidget);
    await tester.tap(find.text('删除'));
    await tester.pumpAndSettle();
    expect(find.text('二次函数图像与性质要点'), findsNothing);
    expect(find.text('二次函数'), findsNothing);
    // 其余记录不受影响
    expect(find.text('判别式与根的判断'), findsOneWidget);
    expect((await repo.listNotes()).length, 2);
  });
}
