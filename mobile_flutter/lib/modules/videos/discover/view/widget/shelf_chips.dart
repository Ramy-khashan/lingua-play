import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lingua_play/core/constants/app_icons.dart';
import 'package:lingua_play/core/constants/app_strings.dart';
import 'package:lingua_play/core/funcations/translation.dart';
import 'package:lingua_play/modules/videos/discover/controller/discover_bloc.dart';

/// "For your level" first, then the topic shelves.
class ShelfChips extends StatelessWidget {
  const ShelfChips({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<DiscoverBloc>().state;
    final shelves = state.shelves;
    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: shelves.length + 1,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, j) {
          final i = j - 1;
          return ChoiceChip(
            avatar: Icon(i < 0 ? AppIcons.sparkle : shelves[i].icon, size: 18),
            label: Text(i < 0
                ? AppStrings.discoverForLevel.trans
                : shelves[i].labelKey.trans),
            selected: state.search.isEmpty && i == state.shelf,
            onSelected: (_) =>
                context.read<DiscoverBloc>().add(DiscoverShelfSelected(i)),
          );
        },
      ),
    );
  }
}
