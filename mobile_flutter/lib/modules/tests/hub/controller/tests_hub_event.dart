part of 'tests_hub_bloc.dart';

sealed class TestsHubEvent extends Equatable {
  const TestsHubEvent();

  @override
  List<Object> get props => [];
}

final class TestsHubStarted extends TestsHubEvent {
  const TestsHubStarted();
}

/// Pull to refresh, or a test was saved.
final class TestsHubRefreshed extends TestsHubEvent {
  const TestsHubRefreshed();
}

/// Practice level; empty = follow the learner's level.
final class TestsLevelPicked extends TestsHubEvent {
  const TestsLevelPicked(this.level);
  final String level;

  @override
  List<Object> get props => [level];
}

final class _TestsHubLanguageChanged extends TestsHubEvent {
  const _TestsHubLanguageChanged();
}
