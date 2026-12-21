import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lingua_play/core/constants/app_constant.dart';
import 'package:lingua_play/core/constants/app_icons.dart';
import 'package:lingua_play/core/constants/app_strings.dart';
import 'package:lingua_play/core/funcations/service_locator.dart';
import 'package:lingua_play/core/funcations/translation.dart';
import 'package:lingua_play/core/repository/ai_tutor.dart';
import 'package:lingua_play/core/repository/settings_repository.dart';
import 'package:lingua_play/modules/videos/player/controller/player_bloc.dart';
import 'package:lingua_play/core/components/ai_result_sheet.dart';

/// Previous / replay / next sentence, loop, speed, explain.
class PlayerControls extends StatelessWidget {
  const PlayerControls({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final bloc = context.read<PlayerBloc>();
    final (current, looping, rate, hasCue) = context.select((PlayerBloc b) => (
          b.state.current,
          b.state.loop >= 0,
          b.state.rate,
          b.state.hasCue,
        ));
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
          IconButton(
            tooltip: AppStrings.playerPrev.trans,
            onPressed: () => bloc.add(PlayerCueSought(current - 1)),
            icon: const Icon(AppIcons.skipBack),
          ),
          IconButton(
            tooltip: AppStrings.playerReplay.trans,
            onPressed: () => bloc.add(const PlayerReplayPressed()),
            icon: const Icon(AppIcons.arrowCounterClockwise),
          ),
          IconButton(
            tooltip: AppStrings.playerNext.trans,
            onPressed: () => bloc.add(PlayerCueSought(current + 1)),
            icon: const Icon(AppIcons.skipForward),
          ),
          IconButton(
            tooltip: AppStrings.playerLoop.trans,
            onPressed: () => bloc.add(const PlayerLoopToggled()),
            isSelected: looping,
            selectedIcon: Icon(AppIcons.repeatOnceFill, color: scheme.primary),
            icon: const Icon(AppIcons.repeatOnce),
          ),
          Tooltip(
            message: AppStrings.playerSpeed.trans,
            child: TextButton(
              onPressed: () => bloc.add(const PlayerRateCycled()),
              child: Text('${rate}x',
                  style: const TextStyle(fontWeight: FontWeight.w800)),
            ),
          ),
          IconButton(
            tooltip: AppStrings.wordExplainSentence.trans,
            onPressed: !hasCue || !Env.hasAi
                ? null
                : () {
                    bloc.add(const PlayerPaused());
                    final s = sl<SettingsRepository>().current;
                    final text = bloc.state.cues[current].text;
                    showAiResultSheet(
                      context,
                      title: AppStrings.wordExplainTitle.trans,
                      task: () =>
                          sl<AiTutor>().explainSentence(text, s.lang, s.level),
                    );
                  },
            icon: const Icon(AppIcons.sparkle),
          ),
        ]),
      ),
    );
  }
}
