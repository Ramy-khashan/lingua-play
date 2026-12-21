import 'package:equatable/equatable.dart';

/// One timed line of a song's lyrics.
class LyricLine extends Equatable {
  const LyricLine({required this.start, required this.text});
  final Duration start;
  final String text;

  @override
  List<Object?> get props => [start, text];
}

/// A song the learner can sing: who, what, and (for the catalogue) its level.
class SongRef extends Equatable {
  const SongRef({
    required this.artist,
    required this.title,
    this.level,
    this.duration,
  });
  final String artist;
  final String title;
  final String? level;
  final Duration? duration;

  /// Identity for per-song memory (case-insensitive).
  String get key => '${artist.toLowerCase()}|${title.toLowerCase()}';

  SongRef copyWith({Duration? duration}) => SongRef(
      artist: artist,
      title: title,
      level: level,
      duration: duration ?? this.duration);

  @override
  List<Object?> get props => [artist, title, level, duration];
}

/// A song's lyrics. [synced] is false when the times were made by the AI.
class SongLyrics extends Equatable {
  const SongLyrics(
      {required this.song, required this.lines, this.synced = true});
  final SongRef song;
  final List<LyricLine> lines;
  final bool synced;

  @override
  List<Object?> get props => [song, lines, synced];
}
