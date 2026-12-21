import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lingua_play/core/components/glass.dart';

import 'package:lingua_play/core/funcations/translation.dart';
import 'package:lingua_play/modules/common/navbar/controller/navbar_bloc.dart';
import 'package:lingua_play/modules/common/navbar/view/widget/nav_icon.dart';
import 'package:lingua_play/modules/common/navbar/view/widget/nav_items.dart';
import 'package:lingua_play/core/components/brand_loader.dart';

/// The tabs on the side when the screen is wider than tall.
class LpNavRail extends StatelessWidget {
  const LpNavRail({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final current = context.select((NavbarBloc b) => b.state.index);
    final items = SizedBox(
      width: 88,
      child: Column(
        children: [
          const SizedBox(height: 12),
          const BrandLoader(size: 36, animate: false),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i < navItems.length; i++)
                  _RailItem(
                    item: navItems[i],
                    selected: current == i,
                    withBadge: i == profileTab,
                    onTap: () =>
                        context.read<NavbarBloc>().add(NavbarTabSelected(i)),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
    // iOS: a floating glass column. Android: a frosted edge rail.
    if (isCupertino(context)) {
      return SafeArea(
        right: false,
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(12, 12, 0, 12),
          child: Glass(
            borderRadius: BorderRadius.circular(30),
            shadow: true,
            child: items,
          ),
        ),
      );
    }
    return Glass(
      border: false,
      child: DecoratedBox(
        decoration: BoxDecoration(
          border:
              BorderDirectional(end: BorderSide(color: scheme.outlineVariant)),
        ),
        child: SafeArea(right: false, child: items),
      ),
    );
  }
}

class _RailItem extends StatelessWidget {
  const _RailItem({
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
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
          child: Column(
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
      ),
    );
  }
}
