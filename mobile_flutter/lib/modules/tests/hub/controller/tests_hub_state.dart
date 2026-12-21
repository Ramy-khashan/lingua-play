part of 'tests_hub_bloc.dart';

class TestsHubState extends Equatable {
  const TestsHubState({
    required this.settingsLevel,
    this.status = RequestStatus.init,
    this.error = '',
    this.myLevel,
    this.history = const [],
    this.picked = '',
  });

  final RequestStatus status;
  final String error;

  /// Saved level (null = no placement test yet).
  final LevelInfo? myLevel;
  final List<TestRecord> history;

  /// Chosen practice level; empty = follow the learner's level.
  final String picked;

  /// Level from onboarding, used before any test.
  final String settingsLevel;

  /// Level the practice formats open at.
  String get level =>
      picked.isNotEmpty ? picked : myLevel?.level ?? settingsLevel;

  /// Days until the weekly test (0 = due; null = no full test yet).
  int? get weeklyIn => TestsRepository.weeklyInDays(history);

  TestsHubState copyWith({
    RequestStatus? status,
    String? error,
    LevelInfo? Function()? myLevel,
    List<TestRecord>? history,
    String? picked,
    String? settingsLevel,
  }) =>
      TestsHubState(
        status: status ?? this.status,
        error: error ?? this.error,
        myLevel: myLevel != null ? myLevel() : this.myLevel,
        history: history ?? this.history,
        picked: picked ?? this.picked,
        settingsLevel: settingsLevel ?? this.settingsLevel,
      );

  @override
  List<Object?> get props => [
        status,
        error,
        myLevel?.level,
        myLevel?.score,
        history,
        picked,
        settingsLevel,
      ];
}
