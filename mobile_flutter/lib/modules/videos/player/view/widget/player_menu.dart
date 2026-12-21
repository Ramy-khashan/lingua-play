import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lingua_play/core/constants/app_enum.dart';
import 'package:lingua_play/core/constants/app_icons.dart';
import 'package:lingua_play/core/constants/app_strings.dart';
import 'package:lingua_play/core/funcations/translation.dart';
import 'package:lingua_play/modules/videos/player/controller/player_bloc.dart';

/// Subtitle mode and "pause after each sentence".
class PlayerMenu extends StatelessWidget {
  const PlayerMenu({super.key});

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<PlayerBloc>();
    return PopupMenuButton<Object>(
      tooltip: AppStrings.playerMenu.trans,
      icon: const Icon(AppIcons.slidersHorizontal),
      onSelected: (v) => bloc.add(v is SubtitleMode
          ? PlayerModeChanged(v)
          : const PlayerAutoPauseToggled()),
      itemBuilder: (_) {
        final s = bloc.state;
        return [
          for (final (mode, label) in [
            (SubtitleMode.target, AppStrings.playerModeTarget),
            (SubtitleMode.targetAndArabic, AppStrings.playerModeBoth),
            (SubtitleMode.hidden, AppStrings.playerModeHidden),
          ])
            CheckedPopupMenuItem<Object>(
                value: mode, checked: s.mode == mode, child: Text(label.trans)),
          const PopupMenuDivider(),
          CheckedPopupMenuItem<Object>(
              value: 'auto',
              checked: s.autoPause,
              child: Text(AppStrings.playerAutoPause.trans)),
        ];
      },
    );
  }
}
