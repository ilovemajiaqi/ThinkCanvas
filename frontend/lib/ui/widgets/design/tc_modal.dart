// 通用轻提示(toast,品牌主色实底)与确认弹窗
import 'package:flutter/material.dart';

import '../../../core/think_canvas_tokens.dart';

/// 品牌轻提示(主色实底,2s 自动消失)
void tcToast(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(message),
      duration: const Duration(seconds: 2),
      behavior: SnackBarBehavior.floating,
      backgroundColor: TcTokens.primary,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(TcTokens.radiusFull),
      ),
    ),
  );
}

/// 确认弹窗(危险操作用 danger 确认按钮)
Future<bool> tcConfirm(
  BuildContext context, {
  required String title,
  required String description,
  String confirmText = '确认',
  String cancelText = '取消',
  bool danger = false,
}) async {
  final isDark = Theme.of(context).brightness == Brightness.dark;
  final result = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(
        title,
        style: TextStyle(
          color: danger
              ? TcTokens.danger
              : (isDark ? TcTokens.darkForeground : TcTokens.foreground),
        ),
      ),
      content: Text(
        description,
        style: TextStyle(
          color: isDark ? TcTokens.darkMutedForeground : TcTokens.mutedForeground,
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: Text(cancelText, style: const TextStyle(color: TcTokens.mutedForeground)),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(ctx, true),
          style: danger
              ? FilledButton.styleFrom(backgroundColor: TcTokens.danger)
              : null,
          child: Text(confirmText),
        ),
      ],
    ),
  );
  return result == true;
}
