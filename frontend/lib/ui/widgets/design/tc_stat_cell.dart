// 统计格(三格:数字主色 tabular-nums + 标签)
import 'package:flutter/material.dart';

import '../../../core/think_canvas_tokens.dart';

class TcStatCell extends StatelessWidget {
  final String value;
  final String label;
  final Color? valueColor;

  const TcStatCell({
    super.key,
    required this.value,
    required this.label,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(TcTokens.space3),
      decoration: BoxDecoration(
        color: isDark ? TcTokens.darkSurface : TcTokens.surface,
        borderRadius: BorderRadius.circular(TcTokens.radiusLg),
        border: Border.all(
          color: isDark ? TcTokens.darkOutline : TcTokens.outline,
        ),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              height: 1.2,
              color: valueColor ?? TcTokens.primary,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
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
