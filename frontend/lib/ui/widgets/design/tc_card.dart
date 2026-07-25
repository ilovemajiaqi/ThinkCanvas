// 通用卡片(list-row/ncard/mcard 视觉基线:白卡 + 12px 圆角 + 1px 描边)
import 'package:flutter/material.dart';

import '../../../core/think_canvas_tokens.dart';

class TcCard extends StatelessWidget {
  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final EdgeInsetsGeometry padding;
  final Color? color;

  const TcCard({
    super.key,
    required this.child,
    this.onTap,
    this.onLongPress,
    this.padding = const EdgeInsets.all(TcTokens.space3),
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = color ?? (isDark ? TcTokens.darkSurface : TcTokens.surface);
    return Material(
      color: bg,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(TcTokens.radiusLg),
        side: BorderSide(color: isDark ? TcTokens.darkOutline : TcTokens.outline),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}
