// 乐乐(小狐狸)吉祥物头像 - hero / AI 消息头像 / 我的页头像统一复用
import 'package:flutter/material.dart';

import '../../../core/think_canvas_tokens.dart';

class MascotAvatar extends StatelessWidget {
  final double size;
  final bool dark;

  const MascotAvatar({
    super.key,
    this.size = 36,
    this.dark = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: dark ? TcTokens.darkSurfaceContainer : TcTokens.primaryContainer,
      ),
      // fox.png 已按内容边界裁剪,cover 填满整个圆形,不出现留白
      child: Image.asset(
        'assets/fox.png',
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => Icon(
          Icons.smart_toy,
          size: size * 0.5,
          color: TcTokens.primary,
        ),
      ),
    );
  }
}
