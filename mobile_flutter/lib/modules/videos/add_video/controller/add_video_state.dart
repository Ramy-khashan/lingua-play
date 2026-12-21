part of 'add_video_bloc.dart';

class AddVideoState extends Equatable {
  const AddVideoState({
    this.busy = false,
    this.error = '',
    this.status = '',
    this.progress,
    this.draft,
    this.level = '',
    this.shared = true,
    this.videoPath = '',
    this.suggestedTitle = '',
    this.subsName = '',
    this.localCues,
    this.addedId = '',
  });

  final bool busy;
  final String error;

  /// What is happening now (translated), and how far, when known.
  final String status;
  final double? progress;

  /// A fetched YouTube video, ready to add.
  final VideoDraft? draft;

  /// CEFR level picked for the video; empty = none.
  final String level;
  final bool shared;

  /// The phone video picked, and a title made from its file name.
  final String videoPath;
  final String suggestedTitle;

  /// Subtitles picked for the phone video.
  final String subsName;
  final List<Cue>? localCues;

  /// Set once the video is saved: open it.
  final String addedId;

  bool get hasSubs => localCues != null && localCues!.isNotEmpty;

  /// The AI is working (it reports how far it got).
  bool get aiWorking => busy && progress != null;

  AddVideoState copyWith({
    bool? busy,
    String? error,
    String? status,
    double? Function()? progress,
    VideoDraft? Function()? draft,
    String? level,
    bool? shared,
    String? videoPath,
    String? suggestedTitle,
    String? subsName,
    List<Cue>? Function()? localCues,
    String? addedId,
  }) =>
      AddVideoState(
        busy: busy ?? this.busy,
        error: error ?? this.error,
        status: status ?? this.status,
        progress: progress != null ? progress() : this.progress,
        draft: draft != null ? draft() : this.draft,
        level: level ?? this.level,
        shared: shared ?? this.shared,
        videoPath: videoPath ?? this.videoPath,
        suggestedTitle: suggestedTitle ?? this.suggestedTitle,
        subsName: subsName ?? this.subsName,
        localCues: localCues != null ? localCues() : this.localCues,
        addedId: addedId ?? this.addedId,
      );

  @override
  List<Object?> get props => [
        busy,
        error,
        status,
        progress,
        draft,
        level,
        shared,
        videoPath,
        suggestedTitle,
        subsName,
        localCues,
        addedId,
      ];
}
