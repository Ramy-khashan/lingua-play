import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lingua_play/core/constants/app_enum.dart';
import 'package:lingua_play/core/constants/app_strings.dart';
import 'package:lingua_play/core/funcations/translation.dart';
import 'package:lingua_play/modules/profile/settings/controller/settings_bloc.dart';

/// Default subtitles and pausing after each sentence.
class VideoSection extends StatelessWidget {
  const VideoSection({super.key});

  static const _modes = {
    SubtitleMode.target: AppStrings.playerModeTarget,
    SubtitleMode.targetAndArabic: AppStrings.playerModeBoth,
    SubtitleMode.hidden: AppStrings.playerModeHidden,
  };

  @override
  Widget build(BuildContext context) {
    final (mode, autoPause) = context.select((SettingsBloc b) =>
        (b.state.settings.subtitleMode, b.state.settings.autoPause));
    final bloc = context.read<SettingsBloc>();
    return Card(
      child: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
          child: DropdownButtonFormField<SubtitleMode>(
            initialValue: mode,
            isExpanded: true,
            decoration:
                InputDecoration(labelText: AppStrings.settingsSubtitles.trans),
            onChanged: (v) {
              if (v != null) bloc.add(SettingsSubtitleModeChanged(v));
            },
            items: [
              for (final e in _modes.entries)
                DropdownMenuItem(
                  value: e.key,
                  child: Text(e.value.trans,
                      maxLines: 1, overflow: TextOverflow.ellipsis),
                ),
            ],
          ),
        ),
        SwitchListTile(
          value: autoPause,
          onChanged: (v) => bloc.add(SettingsAutoPauseChanged(v)),
          title: Text(AppStrings.playerAutoPause.trans),
          subtitle: Text(AppStrings.settingsAutoPauseSub.trans),
        ),
      ]),
    );
  }
}
