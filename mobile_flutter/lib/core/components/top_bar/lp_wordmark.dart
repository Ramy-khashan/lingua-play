import 'package:flutter/material.dart';

import 'package:lingua_play/core/components/brand_loader.dart';

/// The logo mark + "LinguaPlay".
class LpWordmark extends StatelessWidget {
  const LpWordmark({super.key, this.size = 20});
  final double size;

  @override
  Widget build(BuildContext context) => Directionality(
        textDirection: TextDirection.ltr,
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          ExcludeSemantics(
              child: BrandLoader(size: size * 1.35, animate: false)),
          const SizedBox(width: 6),
          Text(
            'LinguaPlay',
            style: TextStyle(
              fontSize: size,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.4,
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
        ]),
      );
}
