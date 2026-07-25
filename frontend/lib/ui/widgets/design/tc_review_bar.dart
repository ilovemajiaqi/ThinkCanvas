// 复习条(原型 .review-bar:浅橙容器 + 主色描边 + 去复习按钮)
import 'package:flutter/material.dart';

import '../../../core/think_canvas_tokens.dart';

class TcReviewBar extends StatelessWidget {
  final String text;
  final String buttonLabel;
  final VoidCallback onReview;

  const TcReviewBar({
    super.key,
    required this.text,
    required this.buttonLabel,
    required this.onReview,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(TcTokens.space3),
      decoration: BoxDecoration(
        color: isDark ? TcTokens.darkSurfaceContainer : TcTokens.primaryContainer,
        borderRadius: BorderRadius.circular(TcTokens.radiusLg),
        border: Border.all(color: TcTokens.primary),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                height: 1.35,
                color: isDark ? TcTokens.darkForeground : TcTokens.onPrimaryContainer,
              ),
            ),
          ),
          FilledButton(
            onPressed: onReview,
            style: FilledButton.styleFrom(
              minimumSize: const Size(72, 32),
              padding: const EdgeInsets.symmetric(horizontal: 12),
            ),
            child: Text(buttonLabel, style: const TextStyle(fontSize: 13)),
          ),
        ],
      ),
    );
  }
}
