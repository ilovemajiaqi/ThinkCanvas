// 数学画板页(WebView 加载 ggb.html + JS 通道 + steps 重放)
// JSXGraph 本地渲染,无需 CDN
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../../data/models/page.dart' as page_model;

class GgbPage extends StatefulWidget {
  final page_model.Page page;

  const GgbPage({super.key, required this.page});

  @override
  State<GgbPage> createState() => _GgbPageState();
}

class _GgbPageState extends State<GgbPage> {
  late final WebViewController _controller;
  bool _ready = false;
  bool _timeout = false;
  int _lastStepCount = 0;

  @override
  void initState() {
    super.initState();
    debugPrint('[GgbPage] initState pageId=${widget.page.id} steps=${widget.page.steps.length}');
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(Colors.white)
      ..addJavaScriptChannel(
        'ggbReady',
        onMessageReceived: (msg) {
          debugPrint('[GgbPage] ggbReady received: ${msg.message}');
          if (mounted) {
            setState(() => _ready = true);
            _replayAll();
          }
        },
      )
      ..addJavaScriptChannel(
        'ggbError',
        onMessageReceived: (msg) {
          // 失败命令列表回传,debugPrint 输出便于诊断
          try {
            final failed = jsonDecode(msg.message) as List;
            debugPrint('[GGBError] ${failed.length} 条命令执行失败:');
            for (final line in failed) {
              debugPrint('[GGBError]   └─ $line');
            }
          } catch (_) {
            debugPrint('[GGBError] raw=${msg.message}');
          }
        },
      )
      ..loadFlutterAsset('assets/webview/ggb.html');
    // 10 秒超时兜底(JSXGraph 本地加载,应秒级完成)
    Future.delayed(const Duration(seconds: 10), () {
      if (mounted && !_ready) {
        setState(() => _timeout = true);
      }
    });
  }

  void _retry() {
    setState(() {
      _ready = false;
      _timeout = false;
    });
    _controller.loadFlutterAsset('assets/webview/ggb.html');
    Future.delayed(const Duration(seconds: 10), () {
      if (mounted && !_ready) {
        setState(() => _timeout = true);
      }
    });
  }

  void _replayAll() {
    debugPrint('[GgbPage] _replayAll start, steps=${widget.page.steps.length}');
    if (widget.page.steps.isEmpty) return;
    final steps = widget.page.steps
        .where((s) => s['type'] == 'ggbscript-excute')
        .toList();
    debugPrint('[GgbPage] _replayAll ggbscript steps=${steps.length}');
    if (steps.isEmpty) return;
    final json = jsonEncode(steps.map((s) => {
          'type': s['type'],
          'options': s['options'],
        }).toList());
    debugPrint('[GgbPage] _replayAll json=$json');
    // 直接传 JSON 字面量(JSON 是合法 JS 字面量),避免单引号包裹导致转义问题
    _controller.runJavaScript('window.replaySteps($json)').then((_) {
      debugPrint('[GgbPage] _replayAll runJavaScript done');
    }).catchError((e) {
      debugPrint('[GgbPage] _replayAll runJavaScript error: $e');
    });
    _lastStepCount = widget.page.steps.length;
  }

  void _executeNewSteps() {
    if (!_ready) {
      // 未 ready:只记录数量,执行交给 _replayAll(ready 回调时)
      _lastStepCount = widget.page.steps.length;
      return;
    }
    // 执行自上次以来新增的 ggbscript-excute step
    for (var i = _lastStepCount; i < widget.page.steps.length; i++) {
      final step = widget.page.steps[i];
      if (step['type'] == 'ggbscript-excute') {
        final content = step['options']?['content'] as String? ?? '';
        // 转义:反斜杠、单引号、换行(GGBScript 多行命令必须转义换行)
        final escaped = content
            .replaceAll('\\', '\\\\')
            .replaceAll("'", "\\'")
            .replaceAll('\n', '\\n');
        _controller.runJavaScript("window.executeGgb('$escaped')");
      }
    }
    _lastStepCount = widget.page.steps.length;
  }

  @override
  void didUpdateWidget(covariant GgbPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.page.steps.length != oldWidget.page.steps.length) {
      _executeNewSteps();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        WebViewWidget(controller: _controller),
        if (!_ready)
          Center(
            child: _timeout
                ? Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.cloud_off,
                          size: 48, color: Colors.grey),
                      const SizedBox(height: 12),
                      const Text('画板初始化失败',
                          style: TextStyle(color: Colors.grey)),
                      const SizedBox(height: 8),
                      const Text('请重试',
                          style: TextStyle(color: Colors.grey, fontSize: 12)),
                      const SizedBox(height: 16),
                      FilledButton.icon(
                        onPressed: _retry,
                        icon: const Icon(Icons.refresh),
                        label: const Text('重试'),
                      ),
                    ],
                  )
                : const Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircularProgressIndicator(),
                      SizedBox(height: 12),
                      Text('加载画板中...',
                          style: TextStyle(color: Colors.grey)),
                    ],
                  ),
          ),
      ],
    );
  }
}
