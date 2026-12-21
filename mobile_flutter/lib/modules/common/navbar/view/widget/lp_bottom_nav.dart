import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lingua_play/core/components/glass.dart';

import 'package:lingua_play/core/funcations/translation.dart';
import 'package:lingua_play/modules/common/navbar/controller/navbar_bloc.dart';
import 'package:lingua_play/modules/common/navbar/view/widget/nav_icon.dart';
import 'package:lingua_play/modules/common/navbar/view/widget/nav_items.dart';

class LpBottomNav extends StatelessWidget {
  const LpBottomNav({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final current = context.select((NavbarBloc b) => b.state.index);
    final row = Row(
      children: [
        for (var i = 0; i < navItems.length; i++)
          Expanded(
            child: _BottomItem(
              item: navItems[i],
              selected: current == i,
              withBadge: i == profileTab,
              onTap: () {
                if (i != current) HapticFeedback.selectionClick();
                context.read<NavbarBloc>().add(NavbarTabSelected(i));
              },
            ),
          ),
      ],
    );
    // iOS: a floating glass capsule. Android: an edge-to-edge frosted bar.
    if (isCupertino(context)) {
      return SafeArea(
        top: false,
        minimum: const EdgeInsets.only(bottom: 10),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
          child: Glass(
            borderRadius: BorderRadius.circular(34),
            shadow: true,
            child: SizedBox(height: 68, child: row),
          ),
        ),
      );
    }
    return Glass(
      border: false,
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: scheme.outlineVariant)),
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(height: 72, child: row),
        ),
      ),
    );
  }
}

class _BottomItem extends StatelessWidget {
  const _BottomItem({
    required this.item,
    required this.selected,
    required this.withBadge,
    required this.onTap,
  });

  final NavItem item;
  final bool selected;
  final bool withBadge;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final label = item.label.trans;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      child: InkResponse(
        onTap: onTap,
        highlightShape: BoxShape.rectangle,
        containedInkWell: true,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            NavIcon(item: item, selected: selected, withBadge: withBadge),
            const SizedBox(height: 4),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color: selected ? scheme.onSurface : scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
