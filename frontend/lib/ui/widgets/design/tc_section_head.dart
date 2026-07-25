// 区块标题 + 可选"查看全部"链接
import 'package:flutter/material.dart';

import '../../../core/think_canvas_tokens.dart';

class TcSectionHead extends StatelessWidget {
  final String title;
  final String? linkText;
  final VoidCallback? onLink;
  final Widget? trailing;

  const TcSectionHead({
    super.key,
    required this.title,
    this.linkText,
    this.onLink,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Expanded(
          child: Text(
            title,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              height: 1.4,
              color: isDark ? TcTokens.darkForeground : TcTokens.foreground,
            ),
          ),
        ),
        ?trailing,
        if (linkText != null)
          InkWell(
            onTap: onLink,
            child: Padding(
              padding: const EdgeInsets.all(4),
              child: Text(
                linkText!,
                style: const TextStyle(
                  fontSize: 13,
                  color: TcTokens.link,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
