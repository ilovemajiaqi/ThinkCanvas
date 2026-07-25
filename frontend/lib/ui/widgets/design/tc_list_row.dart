// 列表行(原型 .list-row:头像 + 标题 + 元信息 + 尾部/箭头)
import 'package:flutter/material.dart';

import '../../../core/think_canvas_tokens.dart';
import 'tc_card.dart';

class TcListRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final String? trailingText;
  final Widget? trailing;
  final VoidCallback? onTap;
  final Color? iconColor;

  const TcListRow({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.trailingText,
    this.trailing,
    this.onTap,
    this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return TcCard(
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: isDark ? TcTokens.darkSurfaceContainer : TcTokens.primaryContainer,
              borderRadius: BorderRadius.circular(TcTokens.radiusFull),
            ),
            child: Icon(
              icon,
              size: 18,
              color: iconColor ?? TcTokens.primary,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    height: 1.35,
                    color: isDark ? TcTokens.darkForeground : TcTokens.foreground,
                  ),
                ),
                if (subtitle != null)
                  Text(
                    subtitle!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13,
                      height: 1.5,
                      color: isDark
                          ? TcTokens.darkMutedForeground
                          : TcTokens.mutedForeground,
                    ),
                  ),
              ],
            ),
          ),
          if (trailing != null)
            trailing!
          else if (trailingText != null)
            Padding(
              padding: const EdgeInsets.only(right: 4),
              child: Text(
                trailingText!,
                style: TextStyle(
                  fontSize: 13,
                  color: isDark ? TcTokens.darkMutedForeground : TcTokens.mutedForeground,
                ),
              ),
            )
          else
            Icon(
              Icons.chevron_right,
              size: 18,
              color: isDark ? TcTokens.darkOutline : const Color(0xFFA8A29E),
            ),
        ],
      ),
    );
  }
}
