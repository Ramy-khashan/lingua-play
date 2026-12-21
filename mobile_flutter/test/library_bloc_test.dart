import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lingua_play/core/constants/app_enum.dart';
import 'package:lingua_play/core/constants/languages.dart';
import 'package:lingua_play/core/funcations/preference_utils.dart';
import 'package:lingua_play/core/repository/books_service.dart';
import 'package:lingua_play/core/repository/data_bus.dart';
import 'package:lingua_play/core/repository/models/models.dart';
import 'package:lingua_play/core/repository/repository.dart';
import 'package:lingua_play/core/repository/settings_repository.dart';
import 'package:lingua_play/modules/books/library/controller/library_bloc.dart';

/// Answers each search after [delay], echoing the category in the title.
class _FakeBooks implements BooksService {
  _FakeBooks(this.delay);
  final Duration delay;

  @override
  Future<BookPage> search({
    required LearningLanguage lang,
    BookCategory? category,
    String? query,
    int page = 1,
  }) async {
    await Future<void>.delayed(delay);
    return BookPage([
      BookMeta(key: 'k', title: query ?? category?.id ?? '', lang: lang.code),
    ], false);
  }

  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

class _FakeRepo implements Repository {
  @override
  Future<List<BookProgress>> bookProgress(String lang) async => const [];

  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

void main() {
  late SettingsRepository settings;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await PreferenceUtils.init();
    settings = SettingsRepository(PreferenceUtils());
  });

  LibraryBloc make(Duration delay) =>
      LibraryBloc(_FakeBooks(delay), _FakeRepo(), settings, DataBus());

  Future<LibraryState> settled(LibraryBloc b) => b.stream
      .firstWhere((s) => s.status == RequestStatus.success)
      .timeout(const Duration(seconds: 2));

  test('first load finishes', () async {
    final b = make(const Duration(milliseconds: 20))
      ..add(const LibraryStarted());
    final s = await settled(b);
    expect(s.books.single.title, 'popular');
    await b.close();
  });

  test('a settings change during the first load still ends loaded', () async {
    final b = make(const Duration(milliseconds: 50))
      ..add(const LibraryStarted());
    await Future<void>.delayed(const Duration(milliseconds: 10));
    settings.setReaderTheme(ReaderTheme.night); // same language
    await Future<void>.delayed(const Duration(milliseconds: 200));
    expect(b.state.status, RequestStatus.success);
    expect(b.state.books, hasLength(1));
    await b.close();
  });

  test('switching category mid-load shows the newer category', () async {
    final b = make(const Duration(milliseconds: 40))
      ..add(const LibraryStarted());
    await Future<void>.delayed(const Duration(milliseconds: 5));
    b.add(LibraryCategorySelected(bookCategories[1]));
    await Future<void>.delayed(const Duration(milliseconds: 200));
    expect(b.state.status, RequestStatus.success);
    expect(b.state.books.single.title, bookCategories[1].id);
    await b.close();
  });
}
