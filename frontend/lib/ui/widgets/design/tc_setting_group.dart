// 设置分组(原型 .setting-group:行列表,可带值与箭头,危险行红色)
import 'package:flutter/material.dart';

import '../../../core/think_canvas_tokens.dart';

class TcSettingGroup extends StatelessWidget {
  final List<Widget> rows;

  const TcSettingGroup({super.key, required this.rows});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      decoration: BoxDecoration(
        color: isDark ? TcTokens.darkSurface : TcTokens.surface,
        borderRadius: BorderRadius.circular(TcTokens.radiusLg),
        border: Border.all(
          color: isDark ? TcTokens.darkOutline : TcTokens.outline,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (var i = 0; i < rows.length; i++) ...[
            if (i > 0)
              Divider(
                height: 1,
                thickness: 0.5,
                color: isDark ? TcTokens.darkOutline : TcTokens.outline,
              ),
            rows[i],
          ],
        ],
      ),
    );
  }
}

class TcSettingRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String? value;
  final bool danger;
  final VoidCallback? onTap;
  final Color? valueColor;

  const TcSettingRow({
    super.key,
    required this.icon,
    required this.label,
    this.value,
    this.danger = false,
    this.onTap,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final fg = danger ? TcTokens.danger : (isDark ? TcTokens.darkForeground : TcTokens.foreground);
    return InkWell(
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 48),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Icon(icon, size: 18, color: danger ? TcTokens.danger : TcTokens.primary),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 16,
                  height: 1.35,
                  color: fg,
                ),
              ),
            ),
            if (value != null)
              Padding(
                padding: const EdgeInsets.only(right: 4),
                child: Text(
                  value!,
                  style: TextStyle(
                    fontSize: 13,
                    color: valueColor ??
                        (isDark
                            ? TcTokens.darkMutedForeground
                            : TcTokens.mutedForeground),
                  ),
                ),
              ),
            if (onTap != null)
              Icon(
                Icons.chevron_right,
                size: 16,
                color: isDark ? TcTokens.darkOutline : const Color(0xFFA8A29E),
              ),
          ],
        ),
      ),
    );
  }
}
