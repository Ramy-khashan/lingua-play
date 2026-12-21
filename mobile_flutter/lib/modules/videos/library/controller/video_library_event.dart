part of 'video_library_bloc.dart';

sealed class VideoLibraryEvent extends Equatable {
  const VideoLibraryEvent();

  @override
  List<Object> get props => [];
}

final class VideoLibraryStarted extends VideoLibraryEvent {
  const VideoLibraryStarted();
}

final class VideoLibraryRefreshed extends VideoLibraryEvent {
  const VideoLibraryRefreshed();
}

final class VideoFilterChanged extends VideoLibraryEvent {
  const VideoFilterChanged(this.filter);
  final VideoFilter filter;

  @override
  List<Object> get props => [filter];
}

final class VideoQueryChanged extends VideoLibraryEvent {
  const VideoQueryChanged(this.query);
  final String query;

  @override
  List<Object> get props => [query];
}

final class VideoDeletePressed extends VideoLibraryEvent {
  const VideoDeletePressed(this.id);
  final String id;

  @override
  List<Object> get props => [id];
}
