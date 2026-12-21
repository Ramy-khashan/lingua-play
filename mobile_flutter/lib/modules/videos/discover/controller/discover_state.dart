part of 'discover_bloc.dart';

class DiscoverState extends Equatable {
  const DiscoverState({
    required this.lang,
    required this.myLevel,
    this.level = '',
    this.shelf = -1,
    this.search = '',
    this.hits = const [],
    this.hasMore = false,
    this.loadingMore = false,
    this.status = RequestStatus.init,
    this.error = '',
  });

  final LearningLanguage lang;

  /// The learner's level (starred among the level chips).
  final String myLevel;

  /// Level picked for the "for your level" shelf; empty = [myLevel].
  final String level;

  /// Index into [shelves]; -1 is "for your level".
  final int shelf;

  /// Free search text; empty shows the shelf.
  final String search;
  final List<YoutubeHit> hits;
  final bool hasMore;
  final bool loadingMore;
  final RequestStatus status;
  final String error;

  List<DiscoverCategory> get shelves =>
      discoverShelves[lang.code] ?? discoverShelves['en']!;

  String get shownLevel => level.isEmpty ? myLevel : level;

  bool get onLevelShelf => search.isEmpty && shelf < 0;

  /// The YouTube searches behind what is shown.
  List<String> get queries {
    if (search.isNotEmpty) {
      return [search, '$search explained', '$search ${lang.englishName}'];
    }
    if (shelf >= 0) return shelves[shelf.clamp(0, shelves.length - 1)].queries;
    final byLevel = levelQueries[lang.code] ?? levelQueries['en']!;
    return byLevel[shownLevel] ?? byLevel['B1']!;
  }

  String get feedKey => '${lang.code}|${queries.join('\n')}';

  DiscoverState copyWith({
    String? level,
    int? shelf,
    String? search,
    List<YoutubeHit>? hits,
    bool? hasMore,
    bool? loadingMore,
    RequestStatus? status,
    String? error,
  }) =>
      DiscoverState(
        lang: lang,
        myLevel: myLevel,
        level: level ?? this.level,
        shelf: shelf ?? this.shelf,
        search: search ?? this.search,
        hits: hits ?? this.hits,
        hasMore: hasMore ?? this.hasMore,
        loadingMore: loadingMore ?? this.loadingMore,
        status: status ?? this.status,
        error: error ?? this.error,
      );

  @override
  List<Object> get props => [
        lang,
        myLevel,
        level,
        shelf,
        search,
        hits,
        hasMore,
        loadingMore,
        status,
        error,
      ];
}
