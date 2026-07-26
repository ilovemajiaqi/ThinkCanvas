// 输入栏并发控制 widget 测试(Sprint 6.6)
// 生成中:输入禁用 + 发送→停止;空闲时:空文本发送禁用、有文本可发送、有图无文可发送
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:thinkcanvas/data/services/camera_service.dart';
import 'package:thinkcanvas/data/state/camera_provider.dart';
import 'package:thinkcanvas/ui/widgets/chat/input_bar.dart';

void main() {
  Widget build({
    required bool isRunning,
    required void Function(String, List<dynamic>) onSend,
    VoidCallback? onAbort,
  }) {
    return ProviderScope(
      child: MaterialApp(
        home: Scaffold(
          body: InputBar(
            isRunning: isRunning,
            onSend: onSend,
            onAbort: onAbort ?? () {},
          ),
        ),
      ),
    );
  }

  testWidgets('空闲时:输入可用,空文本发送禁用', (tester) async {
    var sent = 0;
    await tester.pumpWidget(
      build(isRunning: false, onSend: (p, r) => sent++),
    );
    final field = tester.widget<TextField>(find.byType(TextField));
    expect(field.enabled, isTrue);
    expect(find.byIcon(Icons.send), findsOneWidget);
    expect(find.byIcon(Icons.stop), findsNothing);

    // 空文本点发送 → 不触发
    await tester.tap(find.byIcon(Icons.send));
    expect(sent, 0);

    // 输入后发送 → 触发
    await tester.enterText(find.byType(TextField), '你好');
    await tester.pump();
    await tester.tap(find.byIcon(Icons.send));
    expect(sent, 1);
  });

  testWidgets('生成中:输入禁用,发送变停止,点停止触发 onAbort', (tester) async {
    var aborted = 0;
    await tester.pumpWidget(
      build(isRunning: true, onSend: (p, r) {}, onAbort: () => aborted++),
    );
    final field = tester.widget<TextField>(find.byType(TextField));
    expect(field.enabled, isFalse);
    expect(find.byIcon(Icons.stop), findsOneWidget);
    expect(find.byIcon(Icons.send), findsNothing);

    await tester.tap(find.byIcon(Icons.stop));
    expect(aborted, 1);
  });

  testWidgets('有图片无文字 → 发送可用并携带图片(拍照提问流程)', (tester) async {
    var sent = 0;
    List<dynamic>? sentImages;
    await tester.pumpWidget(ProviderScope(
      child: MaterialApp(
        home: Scaffold(
          body: InputBar(
            isRunning: false,
            onSend: (p, r) {
              sent++;
              sentImages = r;
            },
            onAbort: () {},
          ),
        ),
      ),
    ));
    // 注入一张已选图片
    final img = ProcessedImage(
      dataUrl: 'data:image/jpeg;base64,abc',
      thumbnailBytes: Uint8List.fromList([1, 2, 3]),
    );
    ProviderScope.containerOf(tester.element(find.byType(InputBar)))
        .read(selectedImagesProvider.notifier)
        .add(img);
    await tester.pump();

    expect(find.byIcon(Icons.send), findsOneWidget);
    await tester.tap(find.byIcon(Icons.send));
    expect(sent, 1);
    expect(sentImages, isNotEmpty);
  });
}
