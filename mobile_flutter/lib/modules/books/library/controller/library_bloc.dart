import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lingua_play/core/constants/app_enum.dart';
import 'package:lingua_play/core/constants/languages.dart';
import 'package:lingua_play/core/repository/books_service.dart';
import 'package:lingua_play/core/repository/data_bus.dart';
import 'package:lingua_play/core/repository/models/models.dart';
import 'package:lingua_play/core/repository/repository.dart';
import 'package:lingua_play/core/repository/settings_repository.dart';

part 'library_event.dart';
part 'library_state.dart';

/// The books tab: free books by category or search, and the books the
/// learner has started.
class LibraryBloc extends Bloc<LibraryEvent, LibraryState> {
  LibraryBloc(this._books, this._repo, this._settings, this._bus)
      : super(LibraryState(
            category: bookCategories.first, lang: _settings.current.lang)) {
    on<LibraryStarted>(_onStarted);
    on<LibraryCategorySelected>(_onCategory);
    on<LibrarySearched>(_onSearch);
    on<LibraryMoreRequested>((event, emit) => _fetch(emit));
    on<LibraryRefreshed>(_onRefresh);
    on<LibraryImportPicked>(_onImport);
    on<_LibraryLanguageChanged>(_onLanguage);
    on<_LibraryShelfChanged>((event, emit) => _loadShelf(emit));

    _subs = [
      _settings.changes
          .map((s) => s.lang)
          .distinct()
          .listen((lang) => add(_LibraryLanguageChanged(lang))),
      _bus.on(DataTopic.books).listen((_) => add(const _LibraryShelfChanged())),
    ];
  }

  final BooksService _books;
  final Repository _repo;
  final SettingsRepository _settings;
  final DataBus _bus;
  late final List<StreamSubscription<Object>> _subs;

  Future<void> _onStarted(
      LibraryStarted event, Emitter<LibraryState> emit) async {
    await Future.wait([_fetch(emit, reset: true), _loadShelf(emit)]);
  }

  Future<void> _onCategory(
      LibraryCategorySelected event, Emitter<LibraryState> emit) async {
    if (event.category.id == state.category.id && state.query.isEmpty) return;
    emit(state.copyWith(category: event.category, query: ''));
    await _fetch(emit, reset: true);
  }

  Future<void> _onSearch(
      LibrarySearched event, Emitter<LibraryState> emit) async {
    emit(state.copyWith(query: event.query.trim()));
    await _fetch(emit, reset: true);
  }

  Future<void> _onRefresh(
      LibraryRefreshed event, Emitter<LibraryState> emit) async {
    await Future.wait([_fetch(emit, reset: true), _loadShelf(emit)]);
  }

  Future<void> _onLanguage(
      _LibraryLanguageChanged event, Emitter<LibraryState> emit) async {
    emit(state.copyWith(lang: event.lang, query: ''));
    await Future.wait([_fetch(emit, reset: true), _loadShelf(emit)]);
  }

  Future<void> _onImport(
      LibraryImportPicked event, Emitter<LibraryState> emit) async {
    try {
      final book = await _books.importTxt(event.path, state.lang);
      emit(state.copyWith(opened: book, openedCount: state.openedCount + 1));
    } catch (e) {
      emit(state.copyWith(error: '$e'));
    }
  }

  /// One page of books; [reset] starts over from the first page.
  Future<void> _fetch(Emitter<LibraryState> emit, {bool reset = false}) async {
    if (state.status == RequestStatus.loading && !reset) return;
    final books = reset ? const <BookMeta>[] : state.books;
    final page = reset ? 1 : state.page;
    final key = '${state.lang.code}|${state.category.id}|${state.query}';
    emit(state.copyWith(
        status: RequestStatus.loading, error: '', books: books, page: page));
    try {
      final result = await _books.search(
        lang: state.lang,
        category: state.query.isEmpty ? state.category : null,
        query: state.query.isEmpty ? null : state.query,
        page: page,
      );
      // A newer category or search started while this one was loading.
      if (key != '${state.lang.code}|${state.category.id}|${state.query}') {
        return;
      }
      emit(state.copyWith(
        status: RequestStatus.success,
        books: [...books, ...result.books],
        hasMore: result.hasMore,
        page: page + 1,
      ));
    } catch (e) {
      emit(state.copyWith(status: RequestStatus.failed, error: '$e'));
    }
  }

  Future<void> _loadShelf(Emitter<LibraryState> emit) async {
    try {
      emit(state.copyWith(shelf: await _repo.bookProgress(state.lang.code)));
    } catch (_) {/* the shelf is optional */}
  }

  @override
  Future<void> close() {
    for (final s in _subs) {
      s.cancel();
    }
    return super.close();
  }
}
