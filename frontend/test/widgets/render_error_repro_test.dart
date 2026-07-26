// 隔离触发空检查的具体 LaTeX 片段
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:thinkcanvas/utils/markdown_latex.dart';

void main() {
  final cases = <String, String>{
    'inline a,b,c': r'这里的 \( \relax{}a,b,c \) 是常数',
    'inline x': r'\( \relax{}x \) 是自变量',
    'inline neq': r'为什么必须要求 \( \relax{}a\neq 0 \)？',
    'block y': r'''
\[
\relax{}y=ax^2+bx+c
\]
''',
    'block neq': r'''
\[
\relax{}a\neq 0
\]
''',
    'full 定义段': r'''
## 1. 定义

一个函数如果可以写成

\[
\relax{}y=ax^2+bx+c
\]

并且满足

\[
\relax{}a\neq 0
\]

那么它就是二次函数。这里的 \( \relax{}a,b,c \) 是常数，\( \relax{}x \) 是自变量。
''',
  };

  for (final entry in cases.entries) {
    testWidgets('${entry.key} 无空检查异常', (tester) async {
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: SafeMarkdownBody(data: entry.value, selectable: false),
          ),
        ),
      ));
      await tester.pump();
      final e = tester.takeException();
      expect(e, isNull, reason: '触发: $e');
    });
  }
}
