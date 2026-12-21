part of 'songs_bloc.dart';

sealed class SongsEvent extends Equatable {
  const SongsEvent();
  @override
  List<Object?> get props => [];
}

class SongsStarted extends SongsEvent {
  const SongsStarted();
}

/// Back from a song: best scores may have changed.
class SongsBestsRefreshed extends SongsEvent {
  const SongsBestsRefreshed();
}

/// Debounced; an empty query shows the catalogue again.
class SongsQueryChanged extends SongsEvent {
  const SongsQueryChanged(this.query);
  final String query;
  @override
  List<Object?> get props => [query];
}

class _SongsLanguageChanged extends SongsEvent {
  const _SongsLanguageChanged();
}
