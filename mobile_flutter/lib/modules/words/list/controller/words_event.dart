part of 'words_bloc.dart';

sealed class WordsEvent extends Equatable {
  const WordsEvent();

  @override
  List<Object> get props => [];
}

final class WordsStarted extends WordsEvent {
  const WordsStarted();
}

/// Pull to refresh, or words changed elsewhere.
final class WordsRefreshed extends WordsEvent {
  const WordsRefreshed();
}

final class WordsQueryChanged extends WordsEvent {
  const WordsQueryChanged(this.query);
  final String query;

  @override
  List<Object> get props => [query];
}

final class WordsFilterChanged extends WordsEvent {
  const WordsFilterChanged(this.filter);
  final WordFilter filter;

  @override
  List<Object> get props => [filter];
}

final class WordsDeleted extends WordsEvent {
  const WordsDeleted(this.id);
  final String id;

  @override
  List<Object> get props => [id];
}
