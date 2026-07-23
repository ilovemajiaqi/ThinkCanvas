// Mermaid 白板页(D12: WebView 加载 mermaid.html + 渲染)
// D49: pending 队列 - WebView 加载完前缓存 render 调用,加载完重放
// 本地打包 mermaid.min.js,无需 CDN
import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../../data/models/page.dart' as page_model;

class MermaidPage extends StatefulWidget {
  final page_model.Page page;

  const MermaidPage({super.key, required this.page});

  @override
  State<MermaidPage> createState() => _MermaidPageState();
}

class _MermaidPageState extends State<MermaidPage> {
  late final WebViewController _controller;
  bool _loaded = false;
  bool _timeout = false;
  String? _lastContent;
  String? _pendingContent;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(const Color(0xFFFAFAFA))
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageFinished: (_) {
            if (!mounted) return;
            setState(() {
              _loaded = true;
              _timeout = false;
            });
            _lastContent = null;
            if (_pendingContent != null) {
              _doRender(_pendingContent!);
              _pendingContent = null;
            } else {
              _render();
            }
          },
        ),
      )
      ..loadFlutterAsset('assets/webview/mermaid.html');
    _startTimeout();
  }

  void _startTimeout() {
    Future.delayed(const Duration(seconds: 15), () {
      if (mounted && !_loaded) {
        setState(() => _timeout = true);
      }
    });
  }

  void _retry() {
    setState(() {
      _loaded = false;
      _timeout = false;
    });
    _controller.loadFlutterAsset('assets/webview/mermaid.html');
    _startTimeout();
  }

  String? _latestContent() {
    for (var i = widget.page.steps.length - 1; i >= 0; i--) {
      final step = widget.page.steps[i];
      if (step['type'] == 'mermaid-update') {
        return step['options']?['content'] as String?;
      }
    }
    return null;
  }

  void _doRender(String content) {
    final escaped = content
        .replaceAll('\\', '\\\\')
        .replaceAll("'", "\\'")
        .replaceAll('\n', '\\n');
    _controller.runJavaScript("window.renderMermaid('$escaped')");
  }

  void _render() {
    final latest = _latestContent();
    if (latest == null || latest == _lastContent) return;
    _lastContent = latest;
    if (!_loaded) {
      _pendingContent = latest;
      return;
    }
    _doRender(latest);
  }

  @override
  void didUpdateWidget(covariant MermaidPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.page.steps != oldWidget.page.steps) {
      _render();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        WebViewWidget(controller: _controller),
        if (!_loaded)
          Center(
            child: _timeout
                ? Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.cloud_off, size: 48, color: Colors.grey),
                      const SizedBox(height: 12),
                      const Text('流程图加载失败',
                          style: TextStyle(color: Colors.grey)),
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
                      Text('加载流程图中...',
                          style: TextStyle(color: Colors.grey)),
                    ],
                  ),
          ),
        // 缩放控制按钮
        if (_loaded)
          Positioned(
            top: 8,
            right: 8,
            child: Container(
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface.withValues(alpha: 0.9),
                borderRadius: BorderRadius.circular(8),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.1),
                    blurRadius: 4,
                    offset: const Offset(0, 1),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.zoom_out, size: 20),
                    onPressed: () =>
                        _controller.runJavaScript('window.zoomMermaid(0.8)'),
                    tooltip: '缩小',
                    visualDensity: VisualDensity.compact,
                    constraints: const BoxConstraints(
                        minWidth: 32, minHeight: 32),
                  ),
                  IconButton(
                    icon: const Icon(Icons.center_focus_strong, size: 20),
                    onPressed: () =>
                        _controller.runJavaScript('window.resetMermaidZoom()'),
                    tooltip: '重置',
                    visualDensity: VisualDensity.compact,
                    constraints: const BoxConstraints(
                        minWidth: 32, minHeight: 32),
                  ),
                  IconButton(
                    icon: const Icon(Icons.zoom_in, size: 20),
                    onPressed: () =>
                        _controller.runJavaScript('window.zoomMermaid(1.25)'),
                    tooltip: '放大',
                    visualDensity: VisualDensity.compact,
                    constraints: const BoxConstraints(
                        minWidth: 32, minHeight: 32),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
