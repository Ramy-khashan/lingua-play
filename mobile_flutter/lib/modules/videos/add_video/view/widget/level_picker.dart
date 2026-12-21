import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lingua_play/core/constants/app_strings.dart';
import 'package:lingua_play/core/constants/languages.dart';
import 'package:lingua_play/core/funcations/translation.dart';
import 'package:lingua_play/modules/videos/add_video/controller/add_video_bloc.dart';

/// The video's CEFR level (optional; tap again to clear).
class LevelPicker extends StatelessWidget {
  const LevelPicker({super.key});

  @override
  Widget build(BuildContext context) {
    final level = context.select((AddVideoBloc b) => b.state.level);
    final bloc = context.read<AddVideoBloc>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(AppStrings.addLevel.trans),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final l in cefrLevels)
              ChoiceChip(
                label: Text(l),
                selected: level == l,
                onSelected: (s) => bloc.add(AddLevelPicked(s ? l : '')),
              ),
          ],
        ),
      ],
    );
  }
}
