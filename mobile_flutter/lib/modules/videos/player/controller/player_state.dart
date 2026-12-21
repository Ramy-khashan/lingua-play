part of 'player_bloc.dart';

class PlayerState extends Equatable {
  const PlayerState({
    required this.mode,
    required this.autoPause,
    this.status = RequestStatus.init,
    this.error = '',
    this.video,
    this.current = -1,
    this.loop = -1,
    this.rate = 1.0,
    this.revealed = const {},
    this.translations = const {},
    this.saved = const {},
  });

  final RequestStatus status;
  final String error;
  final VideoItem? video;

  /// The sentence being spoken, or -1.
  final int current;

  /// The sentence on repeat, or -1.
  final int loop;
  final double rate;
  final SubtitleMode mode;
  final bool autoPause;

  /// Sentences shown during the listening challenge.
  final Set<int> revealed;

  /// Sentence → its translation ('' while loading).
  final Map<int, String> translations;

  /// Lowercase words and lemmas the learner saved.
  final Set<String> saved;

  List<Cue> get cues => video?.cues ?? const [];

  bool get hasCue => current >= 0 && current < cues.length;

  double? get progress =>
      cues.isEmpty ? null : (current < 0 ? 0 : (current + 1) / cues.length);

  /// [loop]: null keeps it.
  PlayerState copyWith({
    RequestStatus? status,
    String? error,
    VideoItem? video,
    int? current,
    int? loop,
    double? rate,
    SubtitleMode? mode,
    bool? autoPause,
    Set<int>? revealed,
    Map<int, String>? translations,
    Set<String>? saved,
  }) =>
      PlayerState(
        status: status ?? this.status,
        error: error ?? this.error,
        video: video ?? this.video,
        current: current ?? this.current,
        loop: loop ?? this.loop,
        rate: rate ?? this.rate,
        mode: mode ?? this.mode,
        autoPause: autoPause ?? this.autoPause,
        revealed: revealed ?? this.revealed,
        translations: translations ?? this.translations,
        saved: saved ?? this.saved,
      );

  @override
  List<Object?> get props => [
        status,
        error,
        video?.id,
        current,
        loop,
        rate,
        mode,
        autoPause,
        revealed,
        translations,
        identityHashCode(saved),
      ];
}
