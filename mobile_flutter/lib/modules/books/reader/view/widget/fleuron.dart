import 'dart:math' as math;

import 'package:flutter/material.dart';

/// A small printer's ornament: three diamonds, the middle one larger.
class Fleuron extends StatelessWidget {
  const Fleuron({super.key, required this.color});
  final Color color;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        _Diamond(size: 4, color: color),
        const SizedBox(width: 9),
        _Diamond(size: 6, color: color),
        const SizedBox(width: 9),
        _Diamond(size: 4, color: color),
      ]),
    );
  }
}

class _Diamond extends StatelessWidget {
  const _Diamond({required this.size, required this.color});
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) => Transform.rotate(
        angle: math.pi / 4,
        child:
            SizedBox.square(dimension: size, child: ColoredBox(color: color)),
      );
}
