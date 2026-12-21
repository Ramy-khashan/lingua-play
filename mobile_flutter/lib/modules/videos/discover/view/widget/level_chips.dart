import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lingua_play/core/constants/languages.dart';
import 'package:lingua_play/modules/videos/discover/controller/discover_bloc.dart';

/// CEFR levels for the "for your level" shelf; the learner's own is
/// starred.
class LevelChips extends StatelessWidget {
  const LevelChips({super.key});

  @override
  Widget build(BuildContext context) {
    final (show, shown, mine) = context.select((DiscoverBloc b) =>
        (b.state.onLevelShelf, b.state.shownLevel, b.state.myLevel));
    if (!show) return const SizedBox.shrink();
    return SizedBox(
      height: 40,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
        children: [
          for (final l in cefrLevels)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 6),
              child: ChoiceChip(
                visualDensity: VisualDensity.compact,
                label: Text(l + (l == mine ? ' ★' : '')),
                selected: l == shown,
                onSelected: (_) =>
                    context.read<DiscoverBloc>().add(DiscoverLevelSelected(l)),
              ),
            ),
        ],
      ),
    );
  }
}
