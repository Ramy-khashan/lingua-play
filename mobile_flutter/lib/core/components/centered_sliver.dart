import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'package:lingua_play/core/funcations/responsive.dart';

/// Keeps a sliver at the page's readable width, centered on wide screens.
class CenteredSliver extends StatelessWidget {
  const CenteredSliver(
      {super.key, required this.sliver, this.top = 0, this.bottom = 0});
  final Widget sliver;
  final double top;
  final double bottom;

  @override
  Widget build(BuildContext context) {
    final maxWidth = context.contentMaxWidth;
    return SliverLayoutBuilder(
      builder: (context, constraints) {
        final side =
            math.max(16.0, (constraints.crossAxisExtent - maxWidth) / 2);
        return SliverPadding(
          padding: EdgeInsets.fromLTRB(side, top, side, bottom),
          sliver: sliver,
        );
      },
    );
  }
}
