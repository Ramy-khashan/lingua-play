import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lingua_play/core/constants/app_strings.dart';
import 'package:lingua_play/core/funcations/translation.dart';
import 'package:lingua_play/modules/profile/settings/controller/settings_bloc.dart';

/// Daily XP goal.
class GoalSection extends StatelessWidget {
  const GoalSection({super.key});

  @override
  Widget build(BuildContext context) {
    final goal =
        context.select((SettingsBloc b) => b.state.settings.dailyGoalXp);
    return SegmentedButton<int>(
      showSelectedIcon: false,
      segments: [
        ButtonSegment(
            value: 20,
            label: Text(AppStrings.settingsGoalLight.transNamed({'xp': '20'}))),
        ButtonSegment(
            value: 50,
            label:
                Text(AppStrings.settingsGoalRegular.transNamed({'xp': '50'}))),
        ButtonSegment(
            value: 100,
            label:
                Text(AppStrings.settingsGoalIntense.transNamed({'xp': '100'}))),
      ],
      selected: {goal},
      onSelectionChanged: (v) =>
          context.read<SettingsBloc>().add(SettingsGoalChanged(v.first)),
    );
  }
}
