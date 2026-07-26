// 聊天主视图渲染测试(修复:主对话渲染错误)
// 覆盖全部消息类型 + 长标题页面创建条(原溢出 bug)+ 长文本/公式/任务卡片
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:thinkcanvas/data/models/client_message.dart';
import 'package:thinkcanvas/data/models/page.dart' as page_model;
import 'package:thinkcanvas/ui/widgets/chat/chat_view.dart';

void main() {
  Widget subject(List<ClientMessage> messages) {
    return MaterialApp(
      home: Scaffold(
        body: ChatView(
          messages: messages,
          collectedIds: const {},
          onToggleFavorite: (_) {},
          onNavigateToBoard: (_) {},
        ),
      ),
    );
  }

  testWidgets('全部消息类型可渲染,无异常', (tester) async {
    final messages = <ClientMessage>[
      UserMessage(id: 'u1', text: '求 y=x² 的顶点坐标'),
      AgentMessage(
        id: 'a1',
        text: '**顶点公式**:\n\n\\(x = -\\frac{b}{2a}\\)\n\n- 当 \\(a>0\\) 开口向上\n- 顶点坐标为 \\((h,k)\\)',
      ),
      DelayedMessage(
        type: MessageType.plan,
        id: 't1',
        taskId: 'task-plan',
        running: true,
      ),
      DelayedMessage(
        type: MessageType.mermaid,
        id: 't2',
        taskId: 'task-mermaid',
        running: false,
        content: 'graph TD\nA-->B',
      ),
      PageCreateMessage(
        id: 'p1',
        page: page_model.Page(
          id: 'page-1',
          title: '二次函数图像与性质详解',
          type: 'mermaid',
        ),
      ),
      ErrorMessage(id: 'e1', message: '网络错误,请重试'),
      UserMessage(id: 'u2', text: '再讲一下判别式'),
      AgentMessage(id: 'a2', text: ''),
    ];
    await tester.pumpWidget(subject(messages));
    await tester.pump();
    expect(tester.takeException(), isNull);
  });

  testWidgets('长标题页面创建条不溢出(RenderFlex overflow 修复)', (tester) async {
    final longTitle = '这是一个非常非常长的白板页面标题' * 8;
    await tester.pumpWidget(subject([
      PageCreateMessage(
        id: 'p1',
        page: page_model.Page(id: 'page-1', title: longTitle, type: 'ggb'),
      ),
    ]));
    await tester.pump();
    expect(tester.takeException(), isNull);
  });

  testWidgets('长用户文本 + 公式混排不溢出', (tester) async {
    final longText = '请详细讲解二次函数 ' * 20;
    final latex = r'$$x = \frac{-b \pm \sqrt{b^2-4ac}}{2a}$$';
    await tester.pumpWidget(subject([
      UserMessage(id: 'u1', text: longText),
      AgentMessage(id: 'a1', text: '$latex\n\n${'解释如下' * 30}'),
    ]));
    await tester.pump();
    expect(tester.takeException(), isNull);
  });

  testWidgets('任务卡片展开长内容不溢出', (tester) async {
    await tester.pumpWidget(subject([
      DelayedMessage(
        type: MessageType.note,
        id: 't1',
        taskId: 'task-note',
        running: false,
        content: '笔记要点\n' * 40,
      ),
    ]));
    await tester.pump();
    // 点击展开箭头
    await tester.tap(find.byIcon(Icons.keyboard_arrow_down));
    await tester.pump();
    expect(tester.takeException(), isNull);
  });

  testWidgets('超宽公式不横向溢出(防 RenderFlex overflow)', (tester) async {
    final wideBlock = r'$$x = \frac{-b \pm \sqrt{b^2 - 4ac}}{2a} = \frac{-(-2) \pm \sqrt{4 - 4 \cdot 1 \cdot (-3)}}{2 \cdot 1} = 1$$';
    final wideInline = r'\(y = \frac{1}{2}x^2 + \frac{3}{4}x + \frac{5}{6} + \frac{7}{8}x^3\)';
    await tester.pumpWidget(subject([
      AgentMessage(id: 'a1', text: '$wideBlock\n\n$wideInline'),
    ]));
    await tester.pump();
    expect(tester.takeException(), isNull);
  });

  testWidgets('用户消息星标 + 极窄屏幕不溢出', (tester) async {
    tester.view.physicalSize = const Size(320 * 3, 640 * 3);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(subject([
      UserMessage(id: 'u1', text: '一段稍长的用户提问内容,用于验证窄屏下星标与气泡不溢出'),
      AgentMessage(id: 'a1', text: '回答内容示例,验证 AI 气泡在窄屏正常换行显示,不出现横向溢出'),
    ]));
    await tester.pump();
    expect(tester.takeException(), isNull);
  });
}
