import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lingua_play/core/constants/app_strings.dart';
import 'package:lingua_play/core/funcations/translation.dart';
import 'package:lingua_play/modules/profile/settings/controller/settings_bloc.dart';

/// Light, dark or following the phone.
class ThemeSection extends StatelessWidget {
  const ThemeSection({super.key});

  @override
  Widget build(BuildContext context) {
    final mode = context.select((SettingsBloc b) => b.state.settings.themeMode);
    return SegmentedButton<ThemeMode>(
      showSelectedIcon: false,
      segments: [
        ButtonSegment(
            value: ThemeMode.system,
            label: Text(AppStrings.settingsThemeSystem.trans)),
        ButtonSegment(
            value: ThemeMode.light,
            label: Text(AppStrings.settingsThemeLight.trans)),
        ButtonSegment(
            value: ThemeMode.dark,
            label: Text(AppStrings.settingsThemeDark.trans)),
      ],
      selected: {mode},
      onSelectionChanged: (v) =>
          context.read<SettingsBloc>().add(SettingsThemeChanged(v.first)),
    );
  }
}
