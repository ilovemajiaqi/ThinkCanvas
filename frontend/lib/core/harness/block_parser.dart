// Block Parser - 流式块解析状态机(D31:逐行翻译自 Python block_parser.py)
// 解析 LLM 文本流中的特殊代码块:
// - ```mermaid[id;title] ... ``` → mermaid-update action
// - ```ggbscript[id;title] ... ``` → ggbscript-excute action
// - ```note[id] ... ``` → note-append action
// - <plan>...</plan> → plan task/complete
// 状态机: idle → awaitHead → inBlock → idle / idle → inPlan → idle

import 'package:flutter/foundation.dart';

// ===== 正则(与 Python 版完全一致) =====
const String fenceStart = '```';
final RegExp blockStartRegexp = RegExp(
    r'```\s*(mermaid|note|ggbscript|geogebra)\s*\[([^\]\s|;]+)(?:;([^\]]+))?\](?:\|([^\n`]+))?[\t ]*(?:\r?\n)?');
final RegExp blockEndRegexp = RegExp(r'```[\t ]*(?:\r?\n)?');

const String planStartTag = '<plan>';
const String planEndTag = '</plan>';

// ===== 状态枚举 =====
const String idle = 'idle';
const String awaitHead = 'await_head';
const String inBlock = 'in_block';
const String inPlan = 'in_plan';

// ===== Emitter 类型 =====
typedef Emitter = void Function(Map<String, dynamic> action);

// ===== Block Parser =====
class BlockParser {
  final List<Map<String, dynamic>> pages;
  final Emitter emit;

  // 状态
  String buffer = '';
  String state = idle;
  Map<String, dynamic>? blockMeta;
  String? currentTaskId;
  String? planTaskId;
  String planContent = '';

  BlockParser({required this.pages, required this.emit});

  void _emitText(String text) {
    if (text.isEmpty) return;
    emit({
      'type': 'text',
      'options': {'text': text},
    });
  }

  /// 输出 buffer 中的纯文本,保留可能的 fence/plan 前缀
  void _flushPlainText() {
    if (buffer.isEmpty || blockMeta != null) return;

    int keepLen = 0;
    if (state == idle) {
      if (buffer.endsWith('``')) {
        keepLen = 2;
      } else if (buffer.endsWith('`')) {
        keepLen = 1;
      } else if (buffer.endsWith('<plan')) {
        keepLen = 5;
      } else if (buffer.endsWith('<pla')) {
        keepLen = 4;
      } else if (buffer.endsWith('<pl')) {
        keepLen = 3;
      } else if (buffer.endsWith('<p')) {
        keepLen = 2;
      } else if (buffer.endsWith('<')) {
        keepLen = 1;
      }
    }

    final textToEmit = buffer.substring(0, buffer.length - keepLen);
    final keptText = keepLen > 0
        ? buffer.substring(buffer.length - keepLen)
        : '';

    if (textToEmit.isNotEmpty) {
      _emitText(textToEmit);
    }
    buffer = keptText;
  }

  /// 页面不存在则创建并 emit page-create
  Map<String, dynamic>? _ensurePage(
    String pageId,
    String? pageType,
    String? title,
  ) {
    Map<String, dynamic>? page;
    for (final p in pages) {
      if (p['id'] == pageId) {
        page = p;
        break;
      }
    }
    if (pageType == null) {
      return page;
    }
    if (page == null) {
      page = {
        'id': pageId,
        'title': title ?? 'Untitled',
        'type': pageType,
        'steps': <Map<String, dynamic>>[],
      };
      pages.add(page);
      emit({
        'type': 'page-create',
        'options': {'page': page},
      });
    }
    return page;
  }

  /// 发射 block 开始的 task action
  void _emitStartAction(String blockType, String pageId, String taskId) {
    if (blockType == 'note') {
      emit({
        'type': 'task',
        'taskId': taskId,
        'taskType': 'note',
        'options': {'content': ''},
        'page': pageId,
      });
    } else if (blockType == 'mermaid') {
      emit({
        'type': 'task',
        'taskId': taskId,
        'taskType': 'mermaid',
        'options': {'content': ''},
      });
    } else if (blockType == 'ggbscript' || blockType == 'geogebra') {
      emit({
        'type': 'task',
        'taskId': taskId,
        'taskType': 'ggb',
        'options': {'content': ''},
      });
    }
  }

  /// 发射 block 结束的 task-complete action
  void _emitEndAction(String blockType, String pageId, String taskId, String content) {
    emit({
      'type': 'task-complete',
      'taskId': taskId,
      'taskType': blockType == 'ggbscript' || blockType == 'geogebra' ? 'ggb' : blockType,
      'options': {'content': content},
      'page': pageId,
    });
  }

  /// 完成 block:调用 resolver + emit end action
  void _finishBlock(String content, String taskId) {
    if (blockMeta == null) return;
    final block = blockMeta!;
    final trimmedContent = content.trimRight();
    final blockType = block['type'] as String;
    final pageId = block['page'] as String;

    // 空块:不调用 resolver,但仍发射 task-complete(避免 DelayedMessage 永久 running)
    if (trimmedContent.isEmpty) {
      _emitEndAction(blockType, pageId, taskId, '');
      blockMeta = null;
      return;
    }

    final title = block['title'] as String?;

    // 确保页面存在 + 执行 resolver
    String? pageType;
    if (blockType == 'mermaid') {
      pageType = 'mermaid';
    } else if (blockType == 'ggbscript' || blockType == 'geogebra') {
      pageType = 'ggb';
    } else {
      pageType = null; // note 不创建页面
    }

    final page = _ensurePage(pageId, pageType, title);

    // 执行 resolver
    if (blockType == 'mermaid') {
      _mermaidResolver(page, pageId, trimmedContent);
    } else if (blockType == 'ggbscript' || blockType == 'geogebra') {
      _ggbResolver(page, pageId, trimmedContent);
    } else if (blockType == 'note') {
      _noteResolver(page, pageId, trimmedContent);
    }

    // 发射 task-complete(用 trimmedContent,与 note-append/mermaid 内容一致,避免双源去重失效)
    _emitEndAction(blockType, pageId, taskId, trimmedContent);
    blockMeta = null;
  }

  void _mermaidResolver(Map<String, dynamic>? page, String pageId, String content) {
    final action = {
      'type': 'mermaid-update',
      'options': {'content': content},
      'page': pageId,
    };
    if (page != null) {
      (page['steps'] as List).add(action);
    }
    emit(action);
  }

  void _ggbResolver(Map<String, dynamic>? page, String pageId, String content) {
    final action = {
      'type': 'ggbscript-excute',
      'options': {'content': content},
      'page': pageId,
    };
    if (page != null) {
      (page['steps'] as List).add(action);
    }
    emit(action);
  }

  void _noteResolver(Map<String, dynamic>? page, String pageId, String content) {
    final action = {
      'type': 'note-append',
      'options': {'content': content},
      'page': pageId,
    };
    if (page != null) {
      (page['steps'] as List).add(action);
    }
    emit(action);
  }

  /// 尝试解析 `<plan>...</plan>` 块
  /// 返回 true 如果解析到了(应继续循环),false 如果没解析到
  bool _tryParsePlan() {
    // 检测 <plan> 开始(idle 状态)
    final planStartIdx = buffer.indexOf(planStartTag);
    if (planStartIdx != -1 && state == idle) {
      // 输出 <plan> 之前的文本
      if (planStartIdx > 0) {
        final textBefore = buffer.substring(0, planStartIdx);
        if (textBefore.isNotEmpty) {
          _emitText(textBefore);
        }
      }
      // 移除 <plan> 标签
      buffer = buffer.substring(planStartIdx + planStartTag.length);
      state = inPlan;
      planContent = '';
      // 生成 taskId
      planTaskId = _uuid();
      // 发射 plan task action
      emit({
        'type': 'task',
        'taskId': planTaskId,
        'taskType': 'plan',
      });
      return true;
    }

    // 检测 </plan> 结束(in_plan 状态)
    if (state == inPlan) {
      final planEndIdx = buffer.indexOf(planEndTag);
      if (planEndIdx != -1) {
        // 提取 plan 内容
        planContent = buffer.substring(0, planEndIdx).trim();
        // 移除 </plan> 标签
        buffer = buffer.substring(planEndIdx + planEndTag.length);
        state = idle;
        // 发射 plan-complete
        emit({
          'type': 'task-complete',
          'taskId': planTaskId,
          'taskType': 'plan',
          'options': {'content': planContent},
        });
        planContent = '';
        planTaskId = null;
        return true;
      }
    }

    return false;
  }

  /// 尝试解析 fence 块(mermaid/note/ggbscript)
  void _tryParse() {
    if (blockMeta == null) {
      // 不在 block 内,检测 fence 开始
      final fenceIdx = buffer.indexOf(fenceStart);
      debugPrint('[BlockParser] state=$state fenceIdx=$fenceIdx bufferLen=${buffer.length} bufferTail=${buffer.length > 120 ? buffer.substring(buffer.length - 120) : buffer}');
      if (fenceIdx == -1 && state == idle) {
        _flushPlainText();
        return;
      }
      // 进入 await_head 状态
      state = awaitHead;

      // 输出 fence 之前的文本
      if (fenceIdx > 0) {
        final textBeforeFence = buffer.substring(0, fenceIdx);
        if (textBeforeFence.isNotEmpty) {
          _emitText(textBeforeFence);
        }
        buffer = buffer.substring(fenceIdx);
      }

      // 匹配 block head(必须从 buffer 开头匹配)
      final headMatch = blockStartRegexp.matchAsPrefix(buffer);
      debugPrint('[BlockParser] headMatch=${headMatch != null} bufferHead=${buffer.length > 100 ? buffer.substring(0, 100) : buffer}');
      if (headMatch == null) {
        // head 不完整,检查是否可能是 block head 前缀
        final afterFence = buffer.substring(fenceStart.length);
        const blockHeadPrefixes = ['mermaid', 'note', 'ggbscript', 'geogebra'];

        // ``` 后面有换行符,说明 ``` 单独一行,不是 block head
        if (afterFence.contains('\n') || afterFence.contains('\r')) {
          _emitText(fenceStart);
          buffer = buffer.substring(fenceStart.length);
          state = idle;
          return; // 回到主循环,重新处理剩余 buffer
        }

        // 检查是否是 block head 前缀
        final stripped = afterFence.trimLeft();
        if (stripped.isEmpty) {
          // ``` 后面没有内容,等待更多
          return;
        }
        // 修复:stripped 是 block head 关键字的前缀,或 stripped 以关键字开头但更长
        // 两种情况都算 partial,等待更多内容
        // 如 'g' 是 'ggbscript' 的前缀 → p.startsWith(stripped) = true
        // 如 'ggbscript[' 以 'ggbscript' 开头但更长 → stripped.startsWith(p) = true
        bool couldBePartial = blockHeadPrefixes.any((p) =>
            p.startsWith(stripped) || stripped.startsWith(p));

        if (couldBePartial) {
          // 可能是部分 block head,等待更多内容
          return;
        }

        // 不是 block head 前缀,将 ``` 作为文本输出
        _emitText(fenceStart);
        buffer = buffer.substring(fenceStart.length);
        state = idle;
        return; // 回到主循环,重新处理剩余 buffer
      }

      // 完整 head 匹配,进入 in_block
      state = inBlock;
      final prefix = headMatch.group(0)!;
      final blockType = headMatch.group(1)!;
      final pageId = headMatch.group(2)!;
      final title = headMatch.group(3); // 可能为 null

      // 移除已匹配的 head
      buffer = buffer.substring(prefix.length);
      blockMeta = {'type': blockType, 'page': pageId, 'title': title};

      // 确保页面存在
      String? pageType;
      if (blockType == 'mermaid') {
        pageType = 'mermaid';
      } else if (blockType == 'ggbscript' || blockType == 'geogebra') {
        pageType = 'ggb';
      } else {
        pageType = null; // note
      }
      _ensurePage(pageId, pageType, title);

      // 生成 taskId 并发射 task action
      currentTaskId = _uuid();
      _emitStartAction(blockType, pageId, currentTaskId!);
      return;
    }

    // 在 block 内,查找 end fence
    final endIdx = buffer.indexOf(fenceStart);
    if (endIdx == -1) {
      // 还没找到 end fence,等更多内容
      return;
    }

    // 找到 end fence
    final content = buffer.substring(0, endIdx);
    final tail = buffer.substring(endIdx);
    final endMatch = blockEndRegexp.matchAsPrefix(tail);
    if (endMatch == null) {
      // end fence 不完整,等更多内容
      return;
    }

    // 完整 block 匹配
    buffer = tail.substring(endMatch.end);
    _finishBlock(content, currentTaskId!);
    currentTaskId = null;
    state = idle;
  }

  /// 处理流式 action
  /// 非 text 类型的 action 直接 emit;text 类型累积到 buffer 并状态机解析
  void handle(Map<String, dynamic> action) {
    if (action['type'] != 'text') {
      emit(action);
      return;
    }

    final text = (action['options']?['text'] as String?) ?? '';
    buffer += text;
    // buffer 级标准化:~~~ → ``` (解决流式 chunk 边界切割问题)
    // buffer 是累积的,跨 chunk 的 ~~~ 在 buffer 中完整,可被替换
    buffer = buffer.replaceAll('~~~', '```');

    // 循环解析,直到 buffer 不再变化
    while (true) {
      final prev = buffer;
      // 先尝试 plan 解析
      if (_tryParsePlan()) {
        continue;
      }
      // 非 in_plan 状态才尝试 fence 解析
      if (state != inPlan) {
        _tryParse();
      }
      if (buffer == prev) {
        break;
      }
    }

    // idle 状态下 flush 剩余纯文本(保留可能的 fence 前缀)
    if (state == idle) {
      _flushPlainText();
    }
  }
}

// 简单 UUID 生成(Dart 无内置,用时间戳+随机)
String _uuid() {
  final now = DateTime.now().millisecondsSinceEpoch;
  final rand = (now * 1000 + (DateTime.now().microsecond % 1000)).toRadixString(16);
  return '$rand-${now.toRadixString(16)}';
}
