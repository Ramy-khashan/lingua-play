import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lingua_play/core/components/brand_loader.dart';
import 'package:lingua_play/core/constants/app_strings.dart';
import 'package:lingua_play/core/funcations/translation.dart';
import 'package:lingua_play/modules/videos/karaoke/controller/karaoke_bloc.dart';
import 'package:lingua_play/modules/videos/karaoke/view/widget/count_in.dart';
import 'package:lingua_play/modules/videos/karaoke/view/widget/judging_view.dart';
import 'package:lingua_play/modules/videos/karaoke/view/widget/karaoke_controls.dart';
import 'package:lingua_play/modules/videos/karaoke/view/widget/karaoke_failed.dart';
import 'package:lingua_play/modules/videos/karaoke/view/widget/karaoke_intro.dart';
import 'package:lingua_play/modules/videos/karaoke/view/widget/lyrics_view.dart';
import 'package:lingua_play/modules/videos/karaoke/view/widget/song_report_view.dart';

/// What sits under the video: the step the song is at.
class KaraokePane extends StatelessWidget {
  const KaraokePane({super.key});

  @override
  Widget build(BuildContext context) {
    final phase = context.select((KaraokeBloc b) => b.state.phase);
    final child = switch (phase) {
      KaraokePhase.loading =>
        Center(child: BrandLoader(label: AppStrings.songsLoading.trans)),
      KaraokePhase.ready => const KaraokeIntro(),
      KaraokePhase.countIn => const CountIn(),
      KaraokePhase.singing || KaraokePhase.paused => const Column(children: [
          Expanded(child: LyricsView()),
          KaraokeControls(),
        ]),
      KaraokePhase.judging => const JudgingView(),
      KaraokePhase.report => const SongReportView(),
      KaraokePhase.failed => const KaraokeFailed(),
    };
    final singing =
        phase == KaraokePhase.singing || phase == KaraokePhase.paused;
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 220),
      child: KeyedSubtree(
          key: ValueKey(singing ? KaraokePhase.singing : phase), child: child),
    );
  }
}
