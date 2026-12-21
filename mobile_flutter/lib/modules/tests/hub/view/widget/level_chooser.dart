import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lingua_play/core/constants/app_strings.dart';
import 'package:lingua_play/core/constants/languages.dart';
import 'package:lingua_play/core/funcations/translation.dart';
import 'package:lingua_play/modules/tests/hub/controller/tests_hub_bloc.dart';

/// Which level the practice formats open at (★ = the learner's level).
class LevelChooser extends StatelessWidget {
  const LevelChooser({super.key});

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<TestsHubBloc>();
    final (level, mine) = context
        .select((TestsHubBloc b) => (b.state.level, b.state.myLevel?.level));
    final scheme = Theme.of(context).colorScheme;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Row(children: [
        Text(AppStrings.testsPracticeLevel.trans,
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
        const Spacer(),
        if (mine != null && level != mine)
          TextButton(
              onPressed: () => bloc.add(const TestsLevelPicked('')),
              child: Text(AppStrings.testsMyLevel.trans)),
      ]),
      const SizedBox(height: 6),
      Wrap(spacing: 8, runSpacing: 8, children: [
        for (final l in cefrLevels)
          ChoiceChip(
            label: Text(l + (l == mine ? ' ★' : '')),
            selected: l == level,
            onSelected: (_) => bloc.add(TestsLevelPicked(l)),
          ),
      ]),
      const SizedBox(height: 6),
      Text('cefr_desc_${level.toLowerCase()}'.trans,
          style: TextStyle(color: scheme.onSurfaceVariant, fontSize: 12.5)),
    ]);
  }
}
