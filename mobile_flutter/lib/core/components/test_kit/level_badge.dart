import 'package:flutter/material.dart';

import 'package:lingua_play/core/constants/languages.dart';

/// Coloured CEFR badge.
class LevelBadge extends StatelessWidget {
  const LevelBadge({super.key, required this.level, this.size = 56});
  final String level;
  final double size;

  static const colors = [
    Color(0xFF43A047),
    Color(0xFF00ACC1),
    Color(0xFF1E88E5),
    Color(0xFF5E35B1),
    Color(0xFFD81B60),
    Color(0xFFF4511E),
  ];

  static Color colorOf(String level) => colors[cefrIndex(level)];

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [colorOf(level), colorOf(level).withValues(alpha: 0.7)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(size * 0.3),
        ),
        child: Text(level,
            style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w900,
                fontSize: size * 0.38)),
      );
}
