part of 'profile_bloc.dart';

/// One placement or weekly test on the level chart.
typedef LevelPoint = ({DateTime at, double score, String level});

class ProfileState extends Equatable {
  const ProfileState({
    this.status = RequestStatus.init,
    this.error = '',
    this.name = '',
    this.email = '',
    this.myId = '',
    this.stats = Stats.empty,
    this.words = const [],
    this.history = const [],
    this.myLevel,
    this.board = const [],
    this.boardError = '',
    this.lastVideo,
    this.lastVideoAt,
    this.lastBook,
  });

  final RequestStatus status;
  final String error;
  final String name;
  final String email;
  final String myId;
  final Stats stats;
  final List<SavedWord> words;

  /// Past tests, newest first.
  final List<TestRecord> history;
  final LevelInfo? myLevel;
  final List<LeaderRow> board;
  final String boardError;
  final VideoItem? lastVideo;
  final VideoProgress? lastVideoAt;
  final BookProgress? lastBook;

  int get dueCount => words.where((w) => w.isDue).length;

  int get masteredCount => words.where((w) => w.isMastered).length;

  /// One saved word per day, the same all day.
  SavedWord? wordOfDay(DateTime now) => words.isEmpty
      ? null
      : words[(now.year * 400 + now.month * 31 + now.day) % words.length];

  /// Days until the weekly test (0 = due; null = no full test yet).
  int? get weeklyIn => TestsRepository.weeklyInDays(history);

  Skill get weakest => TestsRepository.weakestSkill(history);

  bool practicedOn(DateTime day) => history.any((t) =>
      t.kind == TestKind.practice.name &&
      t.createdAt.year == day.year &&
      t.createdAt.month == day.month &&
      t.createdAt.day == day.day);

  /// Placement and weekly results, oldest first. Scores run 0..6 (A1 = 0..1);
  /// a score outside its level falls back to the middle of the level.
  List<LevelPoint> get levelPoints => [
        for (final t in history.reversed)
          if ((t.kind == TestKind.placement.name ||
                  t.kind == TestKind.weekly.name) &&
              t.level != null)
            (
              at: t.createdAt,
              score: t.score != null &&
                      t.score! >= cefrIndex(t.level!) &&
                      t.score! <= cefrIndex(t.level!) + 1
                  ? t.score!
                  : cefrIndex(t.level!) + 0.5,
              level: t.level!,
            ),
      ];

  ProfileState copyWith({
    RequestStatus? status,
    String? error,
    String? name,
    String? email,
    String? myId,
    Stats? stats,
    List<SavedWord>? words,
    List<TestRecord>? history,
    LevelInfo? Function()? myLevel,
    List<LeaderRow>? board,
    String? boardError,
    VideoItem? Function()? lastVideo,
    VideoProgress? Function()? lastVideoAt,
    BookProgress? Function()? lastBook,
  }) =>
      ProfileState(
        status: status ?? this.status,
        error: error ?? this.error,
        name: name ?? this.name,
        email: email ?? this.email,
        myId: myId ?? this.myId,
        stats: stats ?? this.stats,
        words: words ?? this.words,
        history: history ?? this.history,
        myLevel: myLevel != null ? myLevel() : this.myLevel,
        board: board ?? this.board,
        boardError: boardError ?? this.boardError,
        lastVideo: lastVideo != null ? lastVideo() : this.lastVideo,
        lastVideoAt: lastVideoAt != null ? lastVideoAt() : this.lastVideoAt,
        lastBook: lastBook != null ? lastBook() : this.lastBook,
      );

  @override
  List<Object?> get props => [
        status,
        error,
        name,
        email,
        myId,
        stats,
        words,
        history,
        myLevel?.level,
        myLevel?.score,
        board,
        boardError,
        lastVideo?.id,
        lastVideoAt?.positionMs,
        lastBook?.bookKey,
        lastBook?.paragraph,
      ];
}
