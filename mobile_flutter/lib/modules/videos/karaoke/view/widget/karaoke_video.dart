import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lingua_play/modules/videos/karaoke/controller/karaoke_bloc.dart';

/// The karaoke video. The key follows the player, so turning the phone
/// moves the same video instead of reloading it; a new version gets a
/// new one. Touches are blocked while singing so the song stays in step.
class KaraokeVideo extends StatelessWidget {
  const KaraokeVideo({super.key});

  @override
  Widget build(BuildContext context) {
    final bloc = context.watch<KaraokeBloc>();
    final player = bloc.player;
    if (player == null) return const ColoredBox(color: Colors.black);
    final busy = switch (bloc.state.phase) {
      KaraokePhase.countIn ||
      KaraokePhase.singing ||
      KaraokePhase.paused =>
        true,
      _ => false,
    };
    return AbsorbPointer(
      absorbing: busy,
      child: KeyedSubtree(key: GlobalObjectKey(player), child: player.view()),
    );
  }
}
