// MessageBubble 星标 widget 测试(Sprint 3.1)
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:thinkcanvas/core/theme.dart';
import 'package:thinkcanvas/data/models/client_message.dart';
import 'package:thinkcanvas/ui/widgets/chat/message_bubble.dart';

void main() {
  testWidgets('未收藏 → 空心星标,点击触发回调', (tester) async {
    var tapped = 0;
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.light,
      home: Scaffold(
        body: MessageBubble(
          message: UserMessage(id: 'u1', text: '求顶点坐标'),
          collected: false,
          onToggleFavorite: () => tapped++,
        ),
      ),
    ));
    expect(find.byIcon(Icons.star_border), findsOneWidget);
    expect(find.byIcon(Icons.star), findsNothing);
    await tester.tap(find.byIcon(Icons.star_border));
    expect(tapped, 1);
  });

  testWidgets('已收藏 → 实心星标', (tester) async {
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.light,
      home: Scaffold(
        body: MessageBubble(
          message: UserMessage(id: 'u1', text: '求顶点坐标'),
          collected: true,
          onToggleFavorite: () {},
        ),
      ),
    ));
    expect(find.byIcon(Icons.star), findsOneWidget);
    expect(find.byIcon(Icons.star_border), findsNothing);
  });

  testWidgets('AI 消息不渲染星标(仅用户提问可收藏)', (tester) async {
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.light,
      home: Scaffold(
        body: MessageBubble(
          message: AgentMessage(id: 'a1', text: 'AI 讲解内容'),
          onToggleFavorite: () {},
        ),
      ),
    ));
    expect(find.byIcon(Icons.star_border), findsNothing);
    expect(find.byIcon(Icons.star), findsNothing);
  });

  testWidgets('错误消息不渲染星标', (tester) async {
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.light,
      home: Scaffold(
        body: MessageBubble(
          message: ErrorMessage(id: 'e1', message: '网络错误'),
          onToggleFavorite: () {},
        ),
      ),
    ));
    expect(find.byIcon(Icons.star_border), findsNothing);
  });

  testWidgets('onToggleFavorite 为 null → 不渲染星标(兼容旧用法)', (tester) async {
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.light,
      home: Scaffold(
        body: MessageBubble(message: UserMessage(id: 'u1', text: '你好')),
      ),
    ));
    expect(find.byIcon(Icons.star_border), findsNothing);
    expect(find.byIcon(Icons.star), findsNothing);
  });
}
