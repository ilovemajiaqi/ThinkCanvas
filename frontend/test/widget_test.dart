// 基础冒烟测试:验证 App 能构建
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:thinkcanvas/main.dart';

void main() {
  testWidgets('App 能构建并显示首页', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: ThinkCanvasApp()),
    );

    // 首页应显示 ThinkCanvas 标题
    expect(find.text('ThinkCanvas'), findsOneWidget);
  });
}
