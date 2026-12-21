part of 'karaoke_bloc.dart';

enum KaraokePhase {
  loading,
  ready,
  countIn,
  singing,
  paused,
  judging,
  report,
  failed
}

/// Why a song failed: no lyrics or video ([song]), this version won't
/// play ([video]), too little singing ([tooShort]) or the AI ([ai], the
/// take is kept for Retry).
enum KaraokeFailure { none, song, video, tooShort, ai }

class KaraokeState extends Equatable {
  const KaraokeState({
    this.phase = KaraokePhase.loading,
    this.lyrics,
    this.hits = const [],
    this.hitIndex = 0,
    this.offset = Duration.zero,
    this.position = Duration.zero,
    this.countdown = 0,
    this.report,
    this.error = '',
    this.failure = KaraokeFailure.none,
    this.sung = Duration.zero,
    this.newBest = false,
    this.xp = 0,
    this.micBlocked = false,
  });

  final KaraokePhase phase;
  final SongLyrics? lyrics;
  final List<YoutubeHit> hits;
  final int hitIndex;

  /// Added to every line's start (positive = lyrics later).
  final Duration offset;
  final Duration position;
  final int countdown;
  final SongReport? report;
  final String error;
  final KaraokeFailure failure;
  final Duration sung;
  final bool newBest;
  final int xp;

  /// The mic was refused for good: offer the phone's settings.
  final bool micBlocked;

  List<LyricLine> get lines => lyrics?.lines ?? const [];

  /// The line being sung: the last whose start + offset has passed.
  int get current {
    var i = -1;
    for (var j = 0; j < lines.length; j++) {
      if (lines[j].start + offset <= position) i = j;
    }
    return i;
  }

  bool get hasOtherVersion => hits.length > 1;

  KaraokeState copyWith({
    KaraokePhase? phase,
    SongLyrics? lyrics,
    List<YoutubeHit>? hits,
    int? hitIndex,
    Duration? offset,
    Duration? position,
    int? countdown,
    SongReport? Function()? report,
    String? error,
    KaraokeFailure? failure,
    Duration? sung,
    bool? newBest,
    int? xp,
    bool? micBlocked,
  }) =>
      KaraokeState(
        phase: phase ?? this.phase,
        lyrics: lyrics ?? this.lyrics,
        hits: hits ?? this.hits,
        hitIndex: hitIndex ?? this.hitIndex,
        offset: offset ?? this.offset,
        position: position ?? this.position,
        countdown: countdown ?? this.countdown,
        report: report != null ? report() : this.report,
        error: error ?? this.error,
        failure: failure ?? this.failure,
        sung: sung ?? this.sung,
        newBest: newBest ?? this.newBest,
        xp: xp ?? this.xp,
        micBlocked: micBlocked ?? this.micBlocked,
      );

  @override
  List<Object?> get props => [
        phase,
        lyrics,
        hits,
        hitIndex,
        offset,
        position,
        countdown,
        report,
        error,
        failure,
        sung,
        newBest,
        xp,
      ];
}
