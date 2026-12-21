part of 'player_bloc.dart';

sealed class PlayerEvent extends Equatable {
  const PlayerEvent();

  @override
  List<Object> get props => [];
}

final class PlayerStarted extends PlayerEvent {
  const PlayerStarted();
}

final class _PlayerTicked extends PlayerEvent {
  const _PlayerTicked(this.position);
  final Duration position;

  @override
  List<Object> get props => [position];
}

/// Jump to a sentence and play.
final class PlayerCueSought extends PlayerEvent {
  const PlayerCueSought(this.index);
  final int index;

  @override
  List<Object> get props => [index];
}

final class PlayerReplayPressed extends PlayerEvent {
  const PlayerReplayPressed();
}

final class PlayerLoopToggled extends PlayerEvent {
  const PlayerLoopToggled();
}

final class PlayerRateCycled extends PlayerEvent {
  const PlayerRateCycled();
}

final class PlayerModeChanged extends PlayerEvent {
  const PlayerModeChanged(this.mode);
  final SubtitleMode mode;

  @override
  List<Object> get props => [mode];
}

final class PlayerAutoPauseToggled extends PlayerEvent {
  const PlayerAutoPauseToggled();
}

/// Show a hidden sentence (listening challenge).
final class PlayerRevealed extends PlayerEvent {
  const PlayerRevealed(this.index);
  final int index;

  @override
  List<Object> get props => [index];
}

final class PlayerTranslationNeeded extends PlayerEvent {
  const PlayerTranslationNeeded(this.index);
  final int index;

  @override
  List<Object> get props => [index];
}

final class PlayerPaused extends PlayerEvent {
  const PlayerPaused();
}

final class PlayerResumed extends PlayerEvent {
  const PlayerResumed();
}

final class PlayerCuePlayedOnce extends PlayerEvent {
  const PlayerCuePlayedOnce(this.index);
  final int index;

  @override
  List<Object> get props => [index];
}

final class _PlayerWordsChanged extends PlayerEvent {
  const _PlayerWordsChanged();
}
