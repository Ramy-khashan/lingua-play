import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lingua_play/core/components/word_popover/word_popover.dart';
import 'package:lingua_play/modules/videos/player/controller/player_bloc.dart';

/// Pauses the video, shows the word's meaning, then plays on if it was
/// playing.
Future<void> openWordFromPlayer(
    BuildContext context, String word, String sentence, Rect anchor) async {
  final bloc = context.read<PlayerBloc>();
  final wasPlaying = bloc.player.isPlaying;
  bloc.add(const PlayerPaused());
  await showWordPopover(context,
      anchor: anchor,
      word: word,
      sentence: sentence,
      sourceType: 'video',
      sourceTitle: bloc.state.video?.title);
  if (wasPlaying && !bloc.isClosed) bloc.add(const PlayerResumed());
}
