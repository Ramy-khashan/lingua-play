part of 'library_bloc.dart';

class LibraryState extends Equatable {
  const LibraryState({
    required this.category,
    required this.lang,
    this.query = '',
    this.books = const [],
    this.page = 1,
    this.hasMore = false,
    this.status = RequestStatus.init,
    this.error = '',
    this.shelf = const [],
    this.opened,
    this.openedCount = 0,
  });

  final BookCategory category;
  final LearningLanguage lang;

  /// Free-text search; empty shows [category].
  final String query;
  final List<BookMeta> books;
  final int page;
  final bool hasMore;
  final RequestStatus status;
  final String error;

  /// Books the learner has started ("continue reading").
  final List<BookProgress> shelf;

  /// The last imported book; [openedCount] changes each time to open it.
  final BookMeta? opened;
  final int openedCount;

  bool get searching => query.isNotEmpty;

  LibraryState copyWith({
    BookCategory? category,
    LearningLanguage? lang,
    String? query,
    List<BookMeta>? books,
    int? page,
    bool? hasMore,
    RequestStatus? status,
    String? error,
    List<BookProgress>? shelf,
    BookMeta? opened,
    int? openedCount,
  }) =>
      LibraryState(
        category: category ?? this.category,
        lang: lang ?? this.lang,
        query: query ?? this.query,
        books: books ?? this.books,
        page: page ?? this.page,
        hasMore: hasMore ?? this.hasMore,
        status: status ?? this.status,
        error: error ?? this.error,
        shelf: shelf ?? this.shelf,
        opened: opened ?? this.opened,
        openedCount: openedCount ?? this.openedCount,
      );

  @override
  List<Object?> get props => [
        category.id,
        lang,
        query,
        books,
        page,
        hasMore,
        status,
        error,
        shelf,
        opened?.key,
        openedCount,
      ];
}
