// 筛选 Chip(原型 filter-row:未选中品牌浅橙容器,选中主色实底)
import 'package:flutter/material.dart';

import '../../../core/think_canvas_tokens.dart';

class TcChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback? onTap;

  const TcChip({
    super.key,
    required this.label,
    this.selected = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(TcTokens.radiusFull),
      child: Container(
        height: TcTokens.chipHeightMd,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected
              ? TcTokens.primary
              : (isDark ? TcTokens.darkSurface : TcTokens.primaryContainer),
          borderRadius: BorderRadius.circular(TcTokens.radiusFull),
          border: selected ? null : Border.all(color: Colors.transparent),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
            color: selected
                ? Colors.white
                : (isDark
                    ? TcTokens.darkForeground
                    : TcTokens.onPrimaryContainer),
          ),
        ),
      ),
    );
  }
}
