import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lingua_play/core/constants/app_icons.dart';
import 'package:lingua_play/core/constants/app_strings.dart';
import 'package:lingua_play/core/funcations/translation.dart';
import 'package:lingua_play/modules/videos/karaoke/controller/karaoke_bloc.dart';

/// Something stopped the song: says what, and what to do next.
class KaraokeFailed extends StatelessWidget {
  const KaraokeFailed({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<KaraokeBloc>().state;
    final bloc = context.read<KaraokeBloc>();
    final scheme = Theme.of(context).colorScheme;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Icon(
                state.failure == KaraokeFailure.tooShort
                    ? AppIcons.microphone
                    : AppIcons.warningCircle,
                size: 40,
                color: scheme.error),
            const SizedBox(height: 12),
            Text(state.error,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 20),
            if (state.failure == KaraokeFailure.song)
              FilledButton.icon(
                onPressed: () => bloc.add(const KaraokeOpened()),
                icon: const Icon(AppIcons.arrowClockwise),
                label: Text(AppStrings.tryAgain.trans),
              ),
            if (state.failure == KaraokeFailure.video && state.hasOtherVersion)
              FilledButton.icon(
                onPressed: () => bloc.add(const KaraokeOtherVersionPressed()),
                icon: const Icon(AppIcons.arrowClockwise),
                label: Text(AppStrings.songsOtherVersion.trans),
              ),
            if (state.failure == KaraokeFailure.ai)
              FilledButton.icon(
                onPressed: () => bloc.add(const KaraokeRetryPressed()),
                icon: const Icon(AppIcons.arrowClockwise),
                label: Text(AppStrings.tryAgain.trans),
              ),
            if (state.failure == KaraokeFailure.tooShort ||
                state.failure == KaraokeFailure.ai)
              TextButton.icon(
                onPressed: () => bloc.add(const KaraokeRestartPressed()),
                icon: const Icon(AppIcons.arrowCounterClockwise),
                label: Text(AppStrings.songsSingAgain.trans),
              ),
            TextButton.icon(
              onPressed: () => Navigator.of(context).maybePop(),
              icon: const Icon(AppIcons.musicNotes),
              label: Text(AppStrings.songsChooseAnother.trans),
            ),
          ]),
        ),
      ),
    );
  }
}
