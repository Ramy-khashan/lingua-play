part of 'karaoke_bloc.dart';

sealed class KaraokeEvent extends Equatable {
  const KaraokeEvent();
  @override
  List<Object?> get props => [];
}

/// Loads the lyrics and the karaoke video.
class KaraokeOpened extends KaraokeEvent {
  const KaraokeOpened();
}

/// Mic check → 3, 2, 1 → record and play.
class KaraokeStartPressed extends KaraokeEvent {
  const KaraokeStartPressed();
}

class KaraokePausePressed extends KaraokeEvent {
  const KaraokePausePressed();
}

class KaraokeResumePressed extends KaraokeEvent {
  const KaraokeResumePressed();
}

/// Drops the take and goes back to the start.
class KaraokeRestartPressed extends KaraokeEvent {
  const KaraokeRestartPressed();
}

/// Finish now: the same as the song ending.
class KaraokeStopPressed extends KaraokeEvent {
  const KaraokeStopPressed();
}

/// Moves the lyrics by [steps] × 0.5 s (positive = later).
class KaraokeOffsetNudged extends KaraokeEvent {
  const KaraokeOffsetNudged(this.steps);
  final int steps;
  @override
  List<Object?> get props => [steps];
}

/// The next karaoke video for this song.
class KaraokeOtherVersionPressed extends KaraokeEvent {
  const KaraokeOtherVersionPressed();
}

/// Opens the phone's settings to allow the microphone.
class KaraokeMicSettingsPressed extends KaraokeEvent {
  const KaraokeMicSettingsPressed();
}

/// Sends the kept take to the AI again.
class KaraokeRetryPressed extends KaraokeEvent {
  const KaraokeRetryPressed();
}

/// Plays one line of the song again.
class KaraokeLinePlayed extends KaraokeEvent {
  const KaraokeLinePlayed(this.index);
  final int index;
  @override
  List<Object?> get props => [index];
}

class _KaraokeTicked extends KaraokeEvent {
  const _KaraokeTicked(this.position);
  final Duration position;
  @override
  List<Object?> get props => [position];
}

/// Checks whether the song has ended (the video stopped moving).
class _KaraokeWatched extends KaraokeEvent {
  const _KaraokeWatched();
}
