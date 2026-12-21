import 'package:flutter/material.dart';

import 'package:lingua_play/config/theme/app_theme.dart';
import 'package:lingua_play/core/constants/app_strings.dart';
import 'package:lingua_play/core/funcations/translation.dart';

/// CEFR level pill: teal for A, indigo/periwinkle for B, violet for C.
class CefrBadge extends StatelessWidget {
  const CefrBadge(this.level, {super.key, this.small = false});
  final String level;
  final bool small;

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = Lp.of(context).cefr(level);
    return Semantics(
      label: AppStrings.levelLabel.transNamed({'level': level}),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: EdgeInsets.symmetric(
            horizontal: small ? 7 : 10, vertical: small ? 2 : 4),
        decoration:
            BoxDecoration(color: bg, borderRadius: BorderRadius.circular(99)),
        child: ExcludeSemantics(
          child: Text(
            level,
            textDirection: TextDirection.ltr,
            style: TextStyle(
              color: fg,
              fontWeight: FontWeight.w800,
              fontSize: small ? 11 : 13,
              height: 1.2,
              letterSpacing: 0.3,
            ),
          ),
        ),
      ),
    );
  }
}
