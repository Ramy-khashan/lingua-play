part of 'library_bloc.dart';

sealed class LibraryEvent extends Equatable {
  const LibraryEvent();

  @override
  List<Object> get props => [];
}

final class LibraryStarted extends LibraryEvent {
  const LibraryStarted();
}

final class LibraryCategorySelected extends LibraryEvent {
  const LibraryCategorySelected(this.category);
  final BookCategory category;

  @override
  List<Object> get props => [category.id];
}

/// An empty [query] goes back to the category.
final class LibrarySearched extends LibraryEvent {
  const LibrarySearched(this.query);
  final String query;

  @override
  List<Object> get props => [query];
}

final class LibraryMoreRequested extends LibraryEvent {
  const LibraryMoreRequested();
}

final class LibraryRefreshed extends LibraryEvent {
  const LibraryRefreshed();
}

/// A .txt file the learner picked.
final class LibraryImportPicked extends LibraryEvent {
  const LibraryImportPicked(this.path);
  final String path;

  @override
  List<Object> get props => [path];
}

final class _LibraryLanguageChanged extends LibraryEvent {
  const _LibraryLanguageChanged(this.lang);
  final LearningLanguage lang;

  @override
  List<Object> get props => [lang];
}

final class _LibraryShelfChanged extends LibraryEvent {
  const _LibraryShelfChanged();
}
