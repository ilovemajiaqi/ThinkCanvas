// ThinkCanvas 设计系统 Token(来源:.design_library/thinkcanvas/README.md + css.json)
// 与组件库 colors_and_type.css 保持同一套值,供主题与自定义组件消费
import 'package:flutter/material.dart';

class TcTokens {
  TcTokens._();

  // ===== 品牌主色(fox-orange) =====
  static const Color primary = Color(0xFFF97316); // fox-orange-500
  static const Color primaryContainer = Color(0xFFFFF7ED); // fox-orange-50
  static const Color onPrimaryContainer = Color(0xFF7C2D12); // fox-orange-900
  static const Color primary600 = Color(0xFFEA580C);
  static const Color primary400 = Color(0xFFFB923C); // 暗色模式主色

  // ===== 中性色(warm-stone) =====
  static const Color background = Color(0xFFFAFAF9); // warm-stone-50
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceContainer = Color(0xFFF5F5F4); // warm-stone-100
  static const Color outline = Color(0xFFE7E5E4); // warm-stone-200
  static const Color outlineVariant = Color(0xFFD6D3D1); // warm-stone-300
  static const Color mutedForeground = Color(0xFF78716C); // warm-stone-500
  static const Color foreground = Color(0xFF1C1917); // warm-stone-900

  // ===== 语义色 =====
  static const Color success = Color(0xFF16A34A); // success-600
  static const Color successContainer = Color(0xFFF0FDF4); // success-50
  static const Color warning = Color(0xFFF59E0B); // amber-500
  static const Color warningContainer = Color(0xFFFFFBEB); // amber-50
  static const Color onWarningContainer = Color(0xFF78350F); // amber-900
  static const Color danger = Color(0xFFE11D48); // error-600
  static const Color dangerContainer = Color(0xFFFFF1F2); // error-50
  static const Color link = Color(0xFF4F46E5); // indigo-600
  static const Color linkDark = Color(0xFF818CF8); // indigo-400(暗色)

  // ===== 暗色主题 =====
  static const Color darkBackground = Color(0xFF1C1917);
  static const Color darkSurface = Color(0xFF292524);
  static const Color darkSurfaceContainer = Color(0xFF44403C);
  static const Color darkOutline = Color(0xFF44403C);
  static const Color darkForeground = Color(0xFFFAFAF9);
  static const Color darkMutedForeground = Color(0xFFA8A29E);

  // ===== 圆角(4/8/12/16/9999) =====
  static const double radiusSm = 4;
  static const double radiusMd = 8;
  static const double radiusLg = 12;
  static const double radiusXl = 16;
  static const double radiusFull = 9999;

  // ===== 间距(4px 倍率) =====
  static const double space1 = 4;
  static const double space2 = 8;
  static const double space3 = 12;
  static const double space4 = 16;
  static const double space5 = 20;
  static const double space6 = 24;

  // ===== 控件尺寸 =====
  static const double buttonHeight = 48;
  static const double inputHeight = 44;
  static const double bottomNavHeight = 64;
  static const double chipHeightMd = 32;
  static const double chipHeightSm = 28;
}
