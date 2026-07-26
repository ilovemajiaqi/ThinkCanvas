// LaTeX 预处理 + flutter_markdown 集成
// D44: 强制 styleSheet(H1=18/H2=17/H3=16/正文=15)
// D45: 识别 \(...\) / \[...\] / $...$ / $$...$$ 四种定界符
// D46: 行内 16px / 块级 20px 居中
// D47: 不支持的命令等价转换 + fallback
import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:flutter_math_fork/flutter_math.dart';
import 'package:markdown/markdown.dart' as md;

// ===== 预处理:剥离不支持的命令,做等价转换 =====
// D51: aligned/align/cases 环境转 matrix,& -> 空格,\\ -> 换行
// Fix: 清理 matrix 环境中的空行和尾部 \\，防止 flutter_math 渲染时 null check 崩溃
String preprocessLatex(String md) {
  var result = md
      .replaceAll(r'\relax{}', '')
      .replaceAll(r'\relax', '')
      .replaceAll(r'\bigskip', '\n\n')
      .replaceAll(r'\medskip', '\n\n')
      .replaceAll(r'\smallskip', '\n')
      // flutter_math 不支持的环境:剥到内容
      .replaceAll(RegExp(r'\\begin\{equation\*?\}'), '')
      .replaceAll(RegExp(r'\\end\{equation\*?\}'), '')
      // aligned/align/gather/cases -> matrix(flat 多行支持)
      .replaceAll(RegExp(r'\\begin\{aligned\}'), r'\begin{matrix}')
      .replaceAll(RegExp(r'\\begin\{align\*?\}'), r'\begin{matrix}')
      .replaceAll(RegExp(r'\\begin\{gather\*?\}'), r'\begin{matrix}')
      .replaceAll(RegExp(r'\\begin\{cases\*?\}'), r'\begin{matrix}')
      .replaceAll(RegExp(r'\\end\{aligned\}'), r'\end{matrix}')
      .replaceAll(RegExp(r'\\end\{align\*?\}'), r'\end{matrix}')
      .replaceAll(RegExp(r'\\end\{gather\*?\}'), r'\end{matrix}')
      .replaceAll(RegExp(r'\\end\{cases\*?\}'), r'\end{matrix}')
      // aligned/align 内的 & 对齐符 -> 空格(用 \quad 留间距)
      .replaceAll(RegExp(r'(?<!\\)&'), ' \\quad ')
      // 等价命令转换(flutter_math 不支持的字体命令)
      .replaceAll(r'\mathbb', r'\mathbf')
      .replaceAll(r'\mathcal', r'\mathit')
      .replaceAll(r'\mathscr', r'\mathit');

  // 清理 matrix 环境中的空行和尾部 \\
  // flutter_math_fork 在渲染空行时会触发 null check 异常
  result = result.replaceAllMapped(
    RegExp(r'\\begin\{matrix\}([\s\S]*?)\\end\{matrix\}'),
    (match) {
      var content = match.group(1)!;
      // 按 \\ 分割为行
      var rows = content.split(r'\\');
      // 过滤空行(仅含空白)
      rows = rows.where((row) => row.trim().isNotEmpty).toList();
      // 重新拼接
      content = rows.join(r'\\');
      return r'\begin{matrix}' + content + r'\end{matrix}';
    },
  );

  return result;
}

// ===== InlineSyntax:匹配 \(xxx\) 或 $xxx$ =====
class LatexInlineSyntax extends md.InlineSyntax {
  // 匹配 \(xxx\) 或 $xxx$,但 $ 不能紧邻另一个 $(避免误匹配 $$...$$ 块级)
  // (?<!\$)\$([^\$\n]+)\$(?!\$) : $ 前面不是 $,后面也不是 $
  LatexInlineSyntax() : super(r'\\\((.+?)\\\)|(?<!\$)\$([^\$\n]+)\$(?!\$)');

  @override
  bool onMatch(md.InlineParser parser, Match match) {
    // 优先取 \(...\) 的组1,否则取 $...$ 的组2
    final tex = (match.group(1) ?? match.group(2) ?? '').trim();
    if (tex.isEmpty) return false;
    parser.addNode(md.Element.text('latex', tex));
    return true;
  }
}

// ===== BlockSyntax:匹配 $$...$$ 或 \[...\](支持多行) =====
class LatexBlockSyntax extends md.BlockSyntax {
  @override
  RegExp get pattern => RegExp(r'^\s*(\$\$|\\\[)');

  @override
  bool canParse(md.BlockParser parser) {
    final line = parser.current.content.trim();
    return line.startsWith(r'$$') || line.startsWith(r'\[');
  }

  @override
  md.Node? parse(md.BlockParser parser) {
    final firstLine = parser.current.content.trim();
    final isDollar = firstLine.startsWith(r'$$');
    final startDelim = isDollar ? r'$$' : r'\[';
    final endDelim = isDollar ? r'$$' : r'\]';

    final lines = <String>[];
    // 处理首行(可能是 $$ 公式 $$ 同行)
    final afterStart = firstLine.substring(startDelim.length);
    if (afterStart.trim().endsWith(endDelim)) {
      // 单行块:$$ xxx $$ 或 \[ xxx \]
      final tex = afterStart.trim();
      final content = tex.substring(0, tex.length - endDelim.length);
      parser.advance();
      return _blockElement(content.trim());
    }
    // 多行块:累积直到结束定界符
    if (afterStart.trim().isNotEmpty) {
      lines.add(afterStart);
    }
    parser.advance();
    bool foundEnd = false;
    while (!parser.isDone) {
      final line = parser.current.content;
      final lineTrim = line.trim();
      if (lineTrim.endsWith(endDelim)) {
        final before = line.substring(0, line.lastIndexOf(endDelim));
        if (before.trim().isNotEmpty) lines.add(before);
        parser.advance();
        foundEnd = true;
        break;
      }
      lines.add(line);
      parser.advance();
    }
    // 未找到闭合定界符:不创建 latex-block,回退为普通文本
    // 避免 LLM 输出孤立 $$ 时整段被吞、Math.tex 报错
    if (!foundEnd) {
      return null;
    }
    final tex = lines.join('\n').trim();
    return _blockElement(tex);
  }

  /// 块级公式作为"段落内自定义 inline"返回(p > latex-block),
  /// 复用已验证可用的行内渲染路径,避免 flutter_markdown 'section' 块触发 `_inlines` 断言
  static md.Element _blockElement(String tex) {
    return md.Element('p', [
      md.Element('latex-block', [md.Text(tex)]),
    ]);
  }
}

// ===== Builder:行内 16px / 块级 20px 居中 =====
// 使用 _SafeMathTex 包裹 Math.tex,直接传入 MathOptions 绕过
// flutter_math_fork 内部 effectiveTextStyle.fontSize!/color! 空检查
class LatexBuilder extends MarkdownElementBuilder {
  final bool isBlock;
  LatexBuilder({this.isBlock = false});

  @override
  Widget? visitElementAfterWithContext(
    BuildContext context,
    md.Element element,
    TextStyle? preferredStyle,
    TextStyle? parentStyle,
  ) {
    final tex = element.textContent.trim();
    if (tex.isEmpty) return const SizedBox.shrink();

    final fontSize = isBlock ? 20.0 : 16.0;
    final mathStyle = isBlock ? MathStyle.display : MathStyle.text;

    final mathWidget = _SafeMathTex(
      tex: tex,
      fontSize: fontSize,
      color: Colors.black87,
      mathStyle: mathStyle,
      fallback: _fallbackWidget(tex),
    );

    // 行内公式:约束最大宽度,超宽自动缩小,防止横向溢出(RenderFlex overflow)
    return _overflowSafe(context, mathWidget,
        maxFraction: 0.6, alignment: Alignment.centerLeft);
  }

  Widget _fallbackWidget(String tex) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: Colors.orange.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        tex,
        style: TextStyle(
          fontFamily: 'monospace',
          fontSize: isBlock ? 14 : 12,
          color: Colors.orange.shade900,
        ),
      ),
    );
  }
}

/// 块级公式渲染器('latex-block'):作为段落内 inline 元素渲染 display 模式居中公式
/// isBlockElement=false,避免 flutter_markdown 自定义块('section')触发 `_inlines` 断言
class LatexBlockBuilder extends MarkdownElementBuilder {
  @override
  bool isBlockElement() => false;

  @override
  Widget? visitElementAfterWithContext(
    BuildContext context,
    md.Element element,
    TextStyle? preferredStyle,
    TextStyle? parentStyle,
  ) {
    final tex = element.textContent.trim();
    if (tex.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Align(
        alignment: Alignment.center,
        child: _overflowSafe(
          context,
          _SafeMathTex(
            tex: tex,
            fontSize: 20,
            color: Colors.black87,
            mathStyle: MathStyle.display,
            fallback: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.orange.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                tex,
                style: const TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 14,
                  color: Colors.orange,
                ),
              ),
            ),
          ),
          maxFraction: 0.85,
          alignment: Alignment.center,
        ),
      ),
    );
  }
}

/// 公式防溢出:限制最大宽度,超宽用 FittedBox 等比缩小(否则长公式横向溢出)
Widget _overflowSafe(
  BuildContext context,
  Widget child, {
  required double maxFraction,
  required Alignment alignment,
}) {
  final maxW =
      (MediaQuery.maybeOf(context)?.size.width ?? 300) * maxFraction;
  return ConstrainedBox(
    constraints: BoxConstraints(maxWidth: maxW),
    child: FittedBox(
      fit: BoxFit.scaleDown,
      alignment: alignment,
      child: child,
    ),
  );
}

/// 安全的 Math.tex 包装器
/// 直接传入 MathOptions 绕过 flutter_math_fork 内部的
/// effectiveTextStyle.fontSize! / effectiveTextStyle.color! 空检查
/// (这些 ! 操作符在 try-catch 之外,onErrorFallback 无法捕获)
class _SafeMathTex extends StatelessWidget {
  final String tex;
  final double fontSize;
  final Color color;
  final MathStyle mathStyle;
  final Widget fallback;

  const _SafeMathTex({
    required this.tex,
    required this.fontSize,
    required this.color,
    required this.mathStyle,
    required this.fallback,
  });

  @override
  Widget build(BuildContext context) {
    try {
      return Math.tex(
        tex,
        mathStyle: mathStyle,
        options: MathOptions(
          style: mathStyle,
          fontSize: fontSize,
          color: color,
        ),
        onErrorFallback: (err) {
          debugPrint('[SafeMathTex] parse error: tex=$tex err=$err');
          return fallback;
        },
      );
    } catch (e) {
      debugPrint('[SafeMathTex] creation error: tex=$tex err=$e');
      return fallback;
    }
  }
}

// ===== 统一构造:配置好的 MarkdownBody(强制 styleSheet) =====
MarkdownBody buildMarkdownBody({
  required String data,
  bool selectable = false,
}) {
  final processed = preprocessLatex(data);
  return MarkdownBody(
    data: processed,
    selectable: selectable,
    shrinkWrap: true,
    extensionSet: md.ExtensionSet(
      [LatexBlockSyntax()],
      [LatexInlineSyntax()],
    ),
    builders: {
      'latex': LatexBuilder(isBlock: false),
      'latex-block': LatexBlockBuilder(),
    },
    styleSheet: MarkdownStyleSheet(
      p: const TextStyle(fontSize: 15, height: 1.5),
      h1: const TextStyle(
          fontSize: 18, fontWeight: FontWeight.bold, height: 1.4),
      h2: const TextStyle(
          fontSize: 17, fontWeight: FontWeight.bold, height: 1.4),
      h3: const TextStyle(
          fontSize: 16, fontWeight: FontWeight.w600, height: 1.4),
      h4: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
      h5: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
      h6: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
      code: TextStyle(
        fontSize: 13,
        fontFamily: 'monospace',
        backgroundColor: Colors.grey.withValues(alpha: 0.1),
      ),
      codeblockDecoration: BoxDecoration(
        color: Colors.grey.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(6),
      ),
      codeblockPadding: const EdgeInsets.all(10),
      blockquote: const TextStyle(
        fontSize: 14,
        color: Colors.black54,
        fontStyle: FontStyle.italic,
      ),
      blockquoteDecoration: BoxDecoration(
        border: Border(
          left: BorderSide(
            color: Colors.indigo.withValues(alpha: 0.4),
            width: 3,
          ),
        ),
        color: Colors.indigo.withValues(alpha: 0.04),
      ),
      blockquotePadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      listBullet: const TextStyle(fontSize: 15, height: 1.5),
      listIndent: 24,
      tableHead: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.bold,
      ),
      tableBody: const TextStyle(fontSize: 14),
      tableBorder: TableBorder.all(
        color: Colors.grey.withValues(alpha: 0.3),
        width: 0.5,
      ),
      strong: const TextStyle(fontWeight: FontWeight.bold),
      em: const TextStyle(fontStyle: FontStyle.italic),
      a: const TextStyle(color: Colors.indigo, decoration: TextDecoration.underline),
    ),
  );
}

/// 安全的 Markdown 渲染包装器
/// - 捕获 buildMarkdownBody 创建期异常(preprocessLatex / MarkdownBody 构造)
/// - 全局 ErrorWidget.builder 兜底捕获 widget build/layout 期异常
/// - 发生错误时回退显示原始文本
class SafeMarkdownBody extends StatefulWidget {
  final String data;
  final bool selectable;

  const SafeMarkdownBody({
    super.key,
    required this.data,
    this.selectable = false,
  });

  @override
  State<SafeMarkdownBody> createState() => _SafeMarkdownBodyState();
}

class _SafeMarkdownBodyState extends State<SafeMarkdownBody> {
  Widget? _body;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _tryBuild();
  }

  @override
  void didUpdateWidget(covariant SafeMarkdownBody oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.data != widget.data ||
        oldWidget.selectable != widget.selectable) {
      _tryBuild();
    }
  }

  void _tryBuild() {
    try {
      _error = null;
      _body = buildMarkdownBody(
        data: widget.data,
        selectable: widget.selectable,
      );
    } catch (e) {
      debugPrint('[SafeMarkdownBody] creation error: $e');
      _error = e;
      _body = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_error != null) {
      return Text(
        widget.data,
        style: TextStyle(
          fontSize: 14,
          color: Colors.orange.shade900,
        ),
      );
    }
    return _body ?? const SizedBox.shrink();
  }
}

// ===== 保留原 renderMath(供单独使用) =====
Widget renderMath(String tex, {TextStyle? style}) {
  final processed = preprocessLatex(tex);
  final fontSize = style?.fontSize ?? 16.0;
  final color = style?.color ?? Colors.black87;
  try {
    return Math.tex(
      processed,
      options: MathOptions(
        style: MathStyle.display,
        fontSize: fontSize,
        color: color,
      ),
      onErrorFallback: (err) {
        debugPrint('[renderMath] parse error: tex=$tex err=$err');
        return Text(tex, style: style ?? const TextStyle());
      },
    );
  } catch (e) {
    debugPrint('[renderMath] creation error: tex=$tex err=$e');
    return Text(tex, style: style);
  }
}

// ===== 判断字符串是否为数学公式块(保留原接口) =====
bool isMathBlock(String text) {
  final t = text.trim();
  return t.startsWith(r'$$') && t.endsWith(r'$$') && t.length > 4;
}
