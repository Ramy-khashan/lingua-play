part of 'words_bloc.dart';

enum WordFilter { all, due, learning, mastered }

class WordsState extends Equatable {
  const WordsState({
    this.status = RequestStatus.init,
    this.error = '',
    this.words = const [],
    this.query = '',
    this.filter = WordFilter.all,
  });

  final RequestStatus status;
  final String error;
  final List<SavedWord> words;

  /// Lowercase search text.
  final String query;
  final WordFilter filter;

  int get dueCount => words.where((w) => w.isDue).length;

  List<SavedWord> get shown => words.where((w) {
        if (query.isNotEmpty &&
            !w.word.toLowerCase().contains(query) &&
            !w.lemma.toLowerCase().contains(query) &&
            !(w.meaningAr ?? '').toLowerCase().contains(query)) {
          return false;
        }
        return switch (filter) {
          WordFilter.all => true,
          WordFilter.due => w.isDue,
          WordFilter.learning => !w.isMastered,
          WordFilter.mastered => w.isMastered,
        };
      }).toList();

  WordsState copyWith({
    RequestStatus? status,
    String? error,
    List<SavedWord>? words,
    String? query,
    WordFilter? filter,
  }) =>
      WordsState(
        status: status ?? this.status,
        error: error ?? this.error,
        words: words ?? this.words,
        query: query ?? this.query,
        filter: filter ?? this.filter,
      );

  @override
  List<Object> get props => [status, error, words, query, filter];
}
