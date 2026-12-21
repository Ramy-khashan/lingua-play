part of 'discover_bloc.dart';

sealed class DiscoverEvent extends Equatable {
  const DiscoverEvent();

  @override
  List<Object> get props => [];
}

final class DiscoverStarted extends DiscoverEvent {
  const DiscoverStarted();
}

/// -1 is "for your level".
final class DiscoverShelfSelected extends DiscoverEvent {
  const DiscoverShelfSelected(this.index);
  final int index;

  @override
  List<Object> get props => [index];
}

final class DiscoverLevelSelected extends DiscoverEvent {
  const DiscoverLevelSelected(this.level);
  final String level;

  @override
  List<Object> get props => [level];
}

/// Free search; empty goes back to the shelves.
final class DiscoverSearched extends DiscoverEvent {
  const DiscoverSearched(this.query);
  final String query;

  @override
  List<Object> get props => [query];
}

final class DiscoverMoreRequested extends DiscoverEvent {
  const DiscoverMoreRequested();
}

final class DiscoverRefreshed extends DiscoverEvent {
  const DiscoverRefreshed();
}

final class _DiscoverSettingsChanged extends DiscoverEvent {
  const _DiscoverSettingsChanged(this.lang, this.level);
  final LearningLanguage lang;
  final String level;

  @override
  List<Object> get props => [lang, level];
}
