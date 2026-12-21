import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lingua_play/core/constants/app_icons.dart';
import 'package:lingua_play/core/constants/app_strings.dart';
import 'package:lingua_play/core/funcations/translation.dart';
import 'package:lingua_play/modules/videos/karaoke/controller/karaoke_bloc.dart';

/// While singing: lyrics timing, pause or resume, start over, finish.
class KaraokeControls extends StatelessWidget {
  const KaraokeControls({super.key});

  @override
  Widget build(BuildContext context) {
    final (phase, offset) =
        context.select((KaraokeBloc b) => (b.state.phase, b.state.offset));
    final bloc = context.read<KaraokeBloc>();
    final paused = phase == KaraokePhase.paused;
    final seconds = offset.inMilliseconds / 1000;
    final label = '${seconds > 0 ? '+' : ''}${seconds.toStringAsFixed(1)}';
    return Material(
      color: Theme.of(context).colorScheme.surfaceContainer,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 6, 8, 8),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          // Earlier on the left, later on the right, like a timeline,
          // in every UI language.
          Directionality(
            textDirection: TextDirection.ltr,
            child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              IconButton(
                tooltip: AppStrings.songsLyricsEarlier.trans,
                onPressed: () => bloc.add(const KaraokeOffsetNudged(-1)),
                icon: const Icon(AppIcons.skipBack),
              ),
              Text(AppStrings.songsOffset.transNamed({'value': label}),
                  style: Theme.of(context).textTheme.labelMedium),
              IconButton(
                tooltip: AppStrings.songsLyricsLater.trans,
                onPressed: () => bloc.add(const KaraokeOffsetNudged(1)),
                icon: const Icon(AppIcons.skipForward),
              ),
            ]),
          ),
          Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
            IconButton(
              tooltip: AppStrings.songsRestart.trans,
              onPressed: () => bloc.add(const KaraokeRestartPressed()),
              icon: const Icon(AppIcons.arrowCounterClockwise),
            ),
            IconButton.filled(
              iconSize: 32,
              tooltip: paused
                  ? AppStrings.songsResume.trans
                  : AppStrings.songsPause.trans,
              onPressed: () => bloc.add(paused
                  ? const KaraokeResumePressed()
                  : const KaraokePausePressed()),
              icon: Icon(paused ? AppIcons.play : AppIcons.pause),
            ),
            TextButton.icon(
              onPressed: () => bloc.add(const KaraokeStopPressed()),
              icon: const Icon(AppIcons.stop),
              label: Text(AppStrings.songsFinish.trans),
            ),
          ]),
        ]),
      ),
    );
  }
}
