// 工具宫格单元(原型 .tool-cell:图标块 + 标题 + 副标题)
import 'package:flutter/material.dart';

import '../../../core/think_canvas_tokens.dart';
import 'tc_card.dart';

class TcToolCell extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;

  const TcToolCell({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return TcCard(
      onTap: onTap,
      padding: const EdgeInsets.all(TcTokens.space3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: isDark ? TcTokens.darkSurfaceContainer : TcTokens.primaryContainer,
              borderRadius: BorderRadius.circular(TcTokens.radiusMd),
            ),
            child: Icon(icon, size: 18, color: TcTokens.primary),
          ),
          const SizedBox(height: 8),
          Text(
            title,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              height: 1.35,
              color: isDark ? TcTokens.darkForeground : TcTokens.foreground,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 13,
              height: 1.5,
              color: isDark ? TcTokens.darkMutedForeground : TcTokens.mutedForeground,
            ),
          ),
        ],
      ),
    );
  }
}
