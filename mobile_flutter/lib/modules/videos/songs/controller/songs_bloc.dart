import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lingua_play/core/constants/app_strings.dart';
import 'package:lingua_play/core/constants/song_catalog.dart';
import 'package:lingua_play/core/repository/models/song.dart';
import 'package:lingua_play/core/repository/settings_repository.dart';
import 'package:lingua_play/core/repository/songs_repository.dart';

part 'songs_event.dart';
part 'songs_state.dart';

/// The Songs tab: songs for the learner's level, or a search.
class SongsBloc extends Bloc<SongsEvent, SongsState> {
  SongsBloc(this._songs, this._settings,
      {this.debounce = const Duration(milliseconds: 400)})
      : super(const SongsState()) {
    on<SongsStarted>((event, emit) => _load(emit));
    on<_SongsLanguageChanged>((event, emit) => _load(emit));
    on<SongsBestsRefreshed>(
        (event, emit) => emit(state.copyWith(bests: _bests(state))));
    on<SongsQueryChanged>(_onQuery);
    _sub = _settings.changes
        .map((s) => (s.lang, s.level))
        .distinct()
        .listen((_) => add(const _SongsLanguageChanged()));
  }

  final SongsRepository _songs;
  final SettingsRepository _settings;
  final Duration debounce;
  late final StreamSubscription<Object> _sub;

  void _load(Emitter<SongsState> emit) {
    final s = _settings.current;
    final next = state.copyWith(
        level: s.level, catalog: catalogFor(s.lang.code, s.level));
    emit(next.copyWith(bests: _bests(next)));
  }

  Map<String, int> _bests(SongsState s) => {
        for (final song in [...s.catalog, ...s.results])
          if (_songs.best(song) case final b?) song.key: b
      };

  Future<void> _onQuery(
      SongsQueryChanged event, Emitter<SongsState> emit) async {
    final q = event.query.trim();
    if (q.isEmpty) {
      emit(state.copyWith(
          query: '', results: const [], searching: false, error: ''));
      return;
    }
    emit(state.copyWith(query: q, searching: true, error: ''));
    await Future<void>.delayed(debounce);
    if (state.query != q) return; // a newer query took over
    try {
      final found = await _songs.search(q);
      if (state.query != q) return;
      final next = state.copyWith(results: found, searching: false);
      emit(next.copyWith(bests: _bests(next)));
    } catch (e) {
      if (state.query != q) return;
      emit(state.copyWith(
          searching: false,
          results: const [],
          error: songErrorText(e, AppStrings.songsSearchFailed)));
    }
  }

  @override
  Future<void> close() {
    _sub.cancel();
    return super.close();
  }
}
