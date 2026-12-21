part of 'video_library_bloc.dart';

enum VideoFilter { all, youtube, local, unfinished }

class VideoLibraryState extends Equatable {
  const VideoLibraryState({
    this.status = RequestStatus.init,
    this.error = '',
    this.videos = const [],
    this.progress = const {},
    this.filter = VideoFilter.all,
    this.query = '',
    this.myId = '',
  });

  final RequestStatus status;
  final String error;
  final List<VideoItem> videos;

  /// Video id → where the learner stopped.
  final Map<String, VideoProgress> progress;
  final VideoFilter filter;

  /// Lowercase search text.
  final String query;

  /// The signed-in learner (owners may delete their videos).
  final String myId;

  /// [videos] after the search and the filter.
  List<VideoItem> get visible => videos.where((v) {
        if (query.isNotEmpty &&
            !v.title.toLowerCase().contains(query) &&
            !(v.channel ?? '').toLowerCase().contains(query)) {
          return false;
        }
        return switch (filter) {
          VideoFilter.all => true,
          VideoFilter.youtube => v.source == VideoSource.youtube,
          VideoFilter.local => v.source == VideoSource.local,
          VideoFilter.unfinished => !(progress[v.id]?.completed ?? false),
        };
      }).toList();

  /// YouTube id → our video id, for videos already in the library.
  Map<String, String> get youtubeIds => {
        for (final v in videos)
          if (v.youtubeId != null) v.youtubeId!: v.id,
      };

  VideoLibraryState copyWith({
    RequestStatus? status,
    String? error,
    List<VideoItem>? videos,
    Map<String, VideoProgress>? progress,
    VideoFilter? filter,
    String? query,
    String? myId,
  }) =>
      VideoLibraryState(
        status: status ?? this.status,
        error: error ?? this.error,
        videos: videos ?? this.videos,
        progress: progress ?? this.progress,
        filter: filter ?? this.filter,
        query: query ?? this.query,
        myId: myId ?? this.myId,
      );

  @override
  List<Object> get props =>
      [status, error, videos, progress, filter, query, myId];
}
