// Material 3 主题(对齐 ThinkCanvas 设计系统:fox-orange 品牌主色)
// 来源:.design_library/thinkcanvas colors_and_type.css
import 'package:flutter/material.dart';

import 'think_canvas_tokens.dart';

class AppTheme {
  AppTheme._();

  static ThemeData get light => _build(Brightness.light);
  static ThemeData get dark => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final scheme = ColorScheme.fromSeed(
      seedColor: TcTokens.primary,
      brightness: brightness,
      primary: TcTokens.primary,
      onPrimary: Colors.white,
      primaryContainer: TcTokens.primaryContainer,
      onPrimaryContainer: TcTokens.onPrimaryContainer,
      secondaryContainer: TcTokens.warningContainer,
      onSecondaryContainer: TcTokens.onWarningContainer,
      surface: isDark ? TcTokens.darkSurface : TcTokens.surface,
      onSurface: isDark ? TcTokens.darkForeground : TcTokens.foreground,
      surfaceContainerHighest:
          isDark ? TcTokens.darkSurfaceContainer : TcTokens.surfaceContainer,
      outline: isDark ? TcTokens.darkOutline : TcTokens.outline,
      outlineVariant:
          isDark ? TcTokens.darkOutline : TcTokens.outlineVariant,
      error: TcTokens.danger,
      errorContainer: TcTokens.dangerContainer,
    );

    final base = ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      brightness: brightness,
      scaffoldBackgroundColor: isDark ? TcTokens.darkBackground : TcTokens.background,
      appBarTheme: AppBarTheme(
        centerTitle: true,
        elevation: 0,
        scrolledUnderElevation: 1,
        backgroundColor: isDark ? TcTokens.darkBackground : TcTokens.background,
        foregroundColor: isDark ? TcTokens.darkForeground : TcTokens.foreground,
        titleTextStyle: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: isDark ? TcTokens.darkForeground : TcTokens.foreground,
        ),
      ),
      cardTheme: const CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
      ),
      dividerTheme: const DividerThemeData(
        thickness: 0.5,
        space: 0.5,
      ),
    );

    return base.copyWith(
      textTheme: base.textTheme.copyWith(
        titleMedium: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          height: 1.35,
        ),
        bodyMedium: TextStyle(
          fontSize: 16,
          height: 1.6,
          color: isDark ? TcTokens.darkForeground : TcTokens.foreground,
        ),
        bodySmall: TextStyle(
          fontSize: 13,
          height: 1.5,
          color: isDark ? TcTokens.darkMutedForeground : TcTokens.mutedForeground,
        ),
        labelLarge: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(64, TcTokens.buttonHeight),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(TcTokens.radiusMd),
          ),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(64, TcTokens.buttonHeight),
          side: BorderSide(color: scheme.outline),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(TcTokens.radiusMd),
          ),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark ? TcTokens.darkSurface : TcTokens.surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: TcTokens.space4,
          vertical: TcTokens.space3,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(TcTokens.radiusMd),
          borderSide: BorderSide(color: scheme.outline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(TcTokens.radiusMd),
          borderSide: BorderSide(color: scheme.outline),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(TcTokens.radiusMd),
          borderSide: const BorderSide(color: TcTokens.primary, width: 2),
        ),
      ),
    );
  }
}
