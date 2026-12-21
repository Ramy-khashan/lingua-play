import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lingua_play/core/constants/app_enum.dart';
import 'package:lingua_play/core/constants/discover_catalog.dart';
import 'package:lingua_play/core/constants/languages.dart';
import 'package:lingua_play/core/repository/settings_repository.dart';
import 'package:lingua_play/core/repository/youtube_service.dart';

part 'discover_event.dart';
part 'discover_state.dart';

/// Makes a pager for a shelf's searches (swapped in tests).
typedef PagerFactory = YoutubeSearchPager Function(List<String> queries);

/// Ready-made YouTube shelves: one for the learner's level, topic shelves,
/// and free search. Each shelf keeps its results for the session.
class DiscoverBloc extends Bloc<DiscoverEvent, DiscoverState> {
  DiscoverBloc(this._settings, {PagerFactory? pagerFor})
      : _pagerFor = pagerFor ?? YoutubeSearchPager.new,
        super(DiscoverState(
          lang: _settings.current.lang,
          myLevel: _settings.current.level,
        )) {
    on<DiscoverStarted>((event, emit) => _show(emit, state));
    on<DiscoverShelfSelected>((event, emit) =>
        _show(emit, state.copyWith(shelf: event.index, search: '')));
    on<DiscoverLevelSelected>(
        (event, emit) => _show(emit, state.copyWith(level: event.level)));
    on<DiscoverSearched>((event, emit) =>
        _show(emit, state.copyWith(search: event.query.trim())));
    on<DiscoverMoreRequested>(_onMore);
    on<DiscoverRefreshed>((event, emit) {
      _feeds.remove(state.feedKey)?.pager.close();
      return _show(emit, state);
    });
    on<_DiscoverSettingsChanged>((event, emit) {
      return _show(emit, DiscoverState(lang: event.lang, myLevel: event.level));
    });

    _sub = _settings.changes
        .map((s) => (s.lang, s.level))
        .distinct()
        .skip(1)
        .listen((v) => add(_DiscoverSettingsChanged(v.$1, v.$2)));
  }

  final SettingsRepository _settings;
  final PagerFactory _pagerFor;
  late final StreamSubscription<Object> _sub;
  final _feeds = <String, _Feed>{};

  /// Moves to [next]'s shelf in one step: straight from the session cache
  /// when it was seen, else loading (or waiting on an earlier visit's load).
  Future<void> _show(Emitter<DiscoverState> emit, DiscoverState next) async {
    final key = next.feedKey;
    var feed = _feeds[key];
    if (feed != null && feed.loaded) {
      emit(_withFeed(next, feed));
      return;
    }
    emit(next.copyWith(
        status: RequestStatus.loading, hits: const [], error: ''));
    if (feed == null) {
      final created = feed = _Feed(_pagerFor(next.queries));
      _feeds[key] = created;
      created.ready = created.pager.next().then((h) {
        created.hits = h;
        created.loaded = true;
      });
    }
    try {
      await feed.ready;
    } catch (e) {
      _feeds.remove(key)?.pager.close();
      if (key == state.feedKey) {
        emit(state.copyWith(status: RequestStatus.failed, error: '$e'));
      }
      return;
    }
    if (key != state.feedKey) return; // another shelf was picked
    emit(_withFeed(state, feed));
  }

  DiscoverState _withFeed(DiscoverState s, _Feed feed) => s.copyWith(
      status: RequestStatus.success,
      hits: feed.hits,
      hasMore: feed.pager.hasMore && feed.more,
      loadingMore: false,
      error: '');

  Future<void> _onMore(
      DiscoverMoreRequested event, Emitter<DiscoverState> emit) async {
    final key = state.feedKey;
    final feed = _feeds[key];
    if (feed == null ||
        state.status != RequestStatus.success ||
        !state.hasMore ||
        state.loadingMore) {
      return;
    }
    emit(state.copyWith(loadingMore: true));
    try {
      final more = await feed.pager.next();
      feed.hits = [...feed.hits, ...more];
      feed.more = more.isNotEmpty;
    } catch (_) {
      feed.more = false;
    }
    if (key != state.feedKey) return;
    emit(state.copyWith(
        hits: feed.hits,
        hasMore: feed.pager.hasMore && feed.more,
        loadingMore: false));
  }

  @override
  Future<void> close() {
    _sub.cancel();
    for (final f in _feeds.values) {
      f.pager.close();
    }
    return super.close();
  }
}

/// One shelf's pager and what it found so far.
class _Feed {
  _Feed(this.pager);
  final YoutubeSearchPager pager;
  late Future<void> ready;
  bool loaded = false;
  List<YoutubeHit> hits = const [];
  bool more = true;
}
