// 掌握度标签(原型 .mastery-pill:已掌握绿/待巩固琥珀/未掌握灰)
import 'package:flutter/material.dart';

import '../../../core/think_canvas_tokens.dart';
import '../../../data/models/mastery_level.dart';

class TcMasteryPill extends StatelessWidget {
  final MasteryLevel mastery;

  const TcMasteryPill({super.key, required this.mastery});

  String get _label => switch (mastery) {
        MasteryLevel.mastered => '已掌握',
        MasteryLevel.reviewing => '待巩固',
        MasteryLevel.unknown => '未掌握',
      };

  Color get _fg => switch (mastery) {
        MasteryLevel.mastered => TcTokens.success,
        MasteryLevel.reviewing => TcTokens.warning,
        MasteryLevel.unknown => TcTokens.mutedForeground,
      };

  Color get _bg => switch (mastery) {
        MasteryLevel.mastered => TcTokens.successContainer,
        MasteryLevel.reviewing => TcTokens.warningContainer,
        MasteryLevel.unknown => TcTokens.surfaceContainer,
      };

  Color get _border => switch (mastery) {
        MasteryLevel.mastered => TcTokens.success,
        MasteryLevel.reviewing => TcTokens.warning,
        MasteryLevel.unknown => TcTokens.outline,
      };

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
      decoration: BoxDecoration(
        color: _bg,
        borderRadius: BorderRadius.circular(TcTokens.radiusFull),
        border: Border.all(color: _border),
      ),
      child: Text(
        _label,
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          height: 1.5,
          color: _fg,
        ),
      ),
    );
  }
}
