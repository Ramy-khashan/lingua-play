import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lingua_play/core/constants/app_enum.dart';
import 'package:lingua_play/core/funcations/preference_utils.dart';
import 'package:lingua_play/core/repository/settings_repository.dart';
import 'package:lingua_play/core/repository/youtube_service.dart';
import 'package:lingua_play/modules/videos/discover/controller/discover_bloc.dart';

/// Gives two pages per shelf, each hit named after the shelf's first query.
class _FakePager implements YoutubeSearchPager {
  _FakePager(this.queries, this.delay);
  @override
  final List<String> queries;
  final Duration delay;
  int pages = 0;
  static int made = 0;

  @override
  bool get hasMore => pages < 2;

  @override
  Future<List<YoutubeHit>> next() async {
    await Future<void>.delayed(delay);
    pages++;
    return [
      YoutubeHit(
          id: '${queries.first}#$pages',
          title: queries.first,
          channel: 'c',
          thumbnailUrl: ''),
    ];
  }

  @override
  void close() {}

  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

void main() {
  late SettingsRepository settings;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await PreferenceUtils.init();
    settings = SettingsRepository(PreferenceUtils());
    _FakePager.made = 0;
  });

  DiscoverBloc make([int ms = 20]) => DiscoverBloc(settings, pagerFor: (q) {
        _FakePager.made++;
        return _FakePager(q, Duration(milliseconds: ms));
      });

  Future<DiscoverState> settled(DiscoverBloc b) =>
      b.stream.firstWhere((s) => s.status == RequestStatus.success);

  test('first shelf loads for the learner level', () async {
    final b = make()..add(const DiscoverStarted());
    final s = await settled(b);
    expect(s.onLevelShelf, isTrue);
    expect(s.hits, hasLength(1));
    expect(s.hasMore, isTrue);
    await b.close();
  });

  test('more appends, and stops when the pager is done', () async {
    final b = make()..add(const DiscoverStarted());
    await settled(b);
    b.add(const DiscoverMoreRequested());
    final s = await b.stream.firstWhere((s) => s.hits.length == 2);
    expect(s.hasMore, isFalse);
    await b.close();
  });

  test('a revisited shelf comes from the cache', () async {
    final b = make()..add(const DiscoverStarted());
    await settled(b);
    b.add(const DiscoverShelfSelected(0));
    final shelf = await b.stream
        .firstWhere((s) => s.shelf == 0 && s.status == RequestStatus.success);
    expect(shelf.hits.single.title, shelf.shelves[0].queries.first);
    b.add(const DiscoverShelfSelected(-1));
    final back = await b.stream
        .firstWhere((s) => s.shelf == -1 && s.status == RequestStatus.success);
    expect(back.onLevelShelf, isTrue);
    expect(_FakePager.made, 2);
    await b.close();
  });

  test('switching shelf mid-load shows the newer shelf', () async {
    final b = make(60)..add(const DiscoverStarted());
    await Future<void>.delayed(const Duration(milliseconds: 10));
    b.add(const DiscoverShelfSelected(1));
    await Future<void>.delayed(const Duration(milliseconds: 200));
    expect(b.state.shelf, 1);
    expect(b.state.status, RequestStatus.success);
    expect(b.state.hits.single.title, b.state.shelves[1].queries.first);
    await b.close();
  });

  test('search replaces the shelf and clears with an empty query', () async {
    final b = make()..add(const DiscoverStarted());
    await settled(b);
    b.add(const DiscoverSearched('  cooking '));
    final s = await b.stream.firstWhere(
        (s) => s.search == 'cooking' && s.status == RequestStatus.success);
    expect(s.hits.single.title, 'cooking');
    b.add(const DiscoverSearched(''));
    final back = await b.stream.firstWhere(
        (s) => s.search.isEmpty && s.status == RequestStatus.success);
    expect(back.onLevelShelf, isTrue);
    await b.close();
  });
}
