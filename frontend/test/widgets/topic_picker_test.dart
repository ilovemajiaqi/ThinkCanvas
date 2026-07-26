// TcTopicPickerDialog widget 测试(Sprint 5.2/5.6,纯输入组件)
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:thinkcanvas/ui/widgets/design/tc_topic_picker.dart';

void main() {
  const topics = ['二次函数', '一元二次方程', '三角函数'];

  Future<void> pumpDialog(
    WidgetTester tester, {
    List<String> pickerTopics = topics,
    String? initial,
    Key navKey = const Key('nav'),
  }) async {
    await tester.pumpWidget(MaterialApp(
      key: navKey,
      home: const SizedBox(),
    ));
    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    final future = navigator.push<TopicPickerResult>(
      DialogRoute<TopicPickerResult>(
        context: navigator.context,
        builder: (_) => TcTopicPickerDialog(
          topics: pickerTopics,
          initialTopic: initial,
        ),
      ),
    );
    await tester.pumpAndSettle();
    _pending.pop = future;
  }

  testWidgets('默认选中未分类,直接确定返回 null', (tester) async {
    await pumpDialog(tester);
    await tester.tap(find.text('确定'));
    await tester.pumpAndSettle();
    expect((await _pending.pop)?.topic, isNull);
  });

  testWidgets('点击已有知识点并确定 → 返回该 topic', (tester) async {
    await pumpDialog(tester);
    await tester.tap(find.text('二次函数'));
    await tester.tap(find.text('确定'));
    await tester.pumpAndSettle();
    expect((await _pending.pop)?.topic, '二次函数');
  });

  testWidgets('搜索过滤:只显示匹配项,选中项不消失', (tester) async {
    await pumpDialog(tester, initial: '二次函数');
    expect(find.text('二次函数'), findsOneWidget);
    expect(find.text('一元二次方程'), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, '方程');
    await tester.pumpAndSettle();
    expect(find.text('一元二次方程'), findsOneWidget);
    // 当前选中项即使不匹配搜索也固定在顶部
    expect(find.text('二次函数'), findsOneWidget);
  });

  testWidgets('新建知识点并确定 → 返回规范化后的名称', (tester) async {
    await pumpDialog(tester);
    await tester.tap(find.text('新建知识点'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(1), '  几何  证明  ');
    await tester.tap(find.text('确定'));
    await tester.pumpAndSettle();
    expect((await _pending.pop)?.topic, '几何 证明');
  });

  testWidgets('新建但输入为空 → 回退为未分类', (tester) async {
    await pumpDialog(tester);
    await tester.tap(find.text('新建知识点'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('确定'));
    await tester.pumpAndSettle();
    expect((await _pending.pop)?.topic, isNull);
  });

  testWidgets('点击取消 → 返回 null(无选择)', (tester) async {
    await pumpDialog(tester);
    await tester.tap(find.text('取消'));
    await tester.pumpAndSettle();
    expect(await _pending.pop, isNull);
  });
}

class _Pending {
  Future<TopicPickerResult?>? pop;
}

final _pending = _Pending();
