// ThinkCanvas - 口袋里的可视化 AI 教师
// App 入口:ProviderScope + MaterialApp + 路由
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/theme.dart';
import 'data/state/settings_provider.dart';
import 'ui/screens/chat_list_screen.dart';

void main() {
  ErrorWidget.builder = (details) {
    debugPrint('[RenderError] ${details.exception}');
    return Material(
      child: Container(
        padding: const EdgeInsets.all(8),
        color: Colors.red.withValues(alpha: 0.05),
        child: Text(
          '渲染错误: ${details.exception}',
          style: const TextStyle(fontSize: 12, color: Colors.red),
        ),
      ),
    );
  };
  FlutterError.onError = (details) {
    debugPrint('[FlutterError] ${details.exceptionAsString()}');
  };
  runApp(const ProviderScope(child: ThinkCanvasApp()));
}

class ThinkCanvasApp extends ConsumerWidget {
  const ThinkCanvasApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    return MaterialApp(
      title: 'ThinkCanvas',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeMode,
      home: const ChatListScreen(),
    );
  }
}
