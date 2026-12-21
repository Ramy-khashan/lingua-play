part of 'songs_bloc.dart';

class SongsState extends Equatable {
  const SongsState({
    this.level = '',
    this.catalog = const [],
    this.query = '',
    this.results = const [],
    this.searching = false,
    this.error = '',
    this.bests = const {},
  });

  final String level;
  final List<SongRef> catalog;
  final String query;
  final List<SongRef> results;
  final bool searching;
  final String error;

  /// Best score by [SongRef.key].
  final Map<String, int> bests;

  bool get inSearch => query.isNotEmpty;

  SongsState copyWith({
    String? level,
    List<SongRef>? catalog,
    String? query,
    List<SongRef>? results,
    bool? searching,
    String? error,
    Map<String, int>? bests,
  }) =>
      SongsState(
        level: level ?? this.level,
        catalog: catalog ?? this.catalog,
        query: query ?? this.query,
        results: results ?? this.results,
        searching: searching ?? this.searching,
        error: error ?? this.error,
        bests: bests ?? this.bests,
      );

  @override
  List<Object?> get props =>
      [level, catalog, query, results, searching, error, bests];
}
