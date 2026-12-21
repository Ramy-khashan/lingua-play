import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lingua_play/modules/common/navbar/view/widget/nav_items.dart';
import 'package:lingua_play/modules/profile/profile/controller/profile_bloc.dart';

/// A tab icon inside a pill that fills in when the tab is selected.
class NavIcon extends StatelessWidget {
  const NavIcon({
    super.key,
    required this.item,
    required this.selected,
    required this.withBadge,
  });

  final NavItem item;
  final bool selected;
  final bool withBadge;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final due =
        context.select((ProfileBloc b) => withBadge ? b.state.dueCount : 0);
    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
      width: 60,
      height: 32,
      decoration: BoxDecoration(
        color: selected ? scheme.primaryContainer : Colors.transparent,
        borderRadius: BorderRadius.circular(16),
      ),
      alignment: Alignment.center,
      child: Badge(
        isLabelVisible: due > 0,
        label: Text('$due'),
        child: Icon(
          selected ? item.active : item.icon,
          size: 24,
          color: selected ? scheme.onPrimaryContainer : scheme.onSurfaceVariant,
        ),
      ),
    );
  }
}
