import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:lingua_play/core/constants/app_strings.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lingua_play/core/constants/languages.dart';
import 'package:lingua_play/core/funcations/preference_utils.dart';
import 'package:lingua_play/core/repository/models/song.dart';
import 'package:lingua_play/core/repository/settings_repository.dart';
import 'package:lingua_play/core/repository/songs_repository.dart';
import 'package:lingua_play/modules/videos/songs/controller/songs_bloc.dart';

class _FakeSongs implements SongsRepository {
  List<SongRef> results = const [SongRef(artist: 'Adele', title: 'Hello')];
  Object? error;
  final queries = <String>[];
  @override
  Future<List<SongRef>> search(String q) async {
    queries.add(q);
    if (error != null) throw error!;
    return results;
  }

  @override
  int? best(SongRef s) => null;
  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

void main() {
  late SettingsRepository settings;
  late _FakeSongs songs;
  late SongsBloc bloc;
  const wait = Duration(milliseconds: 80);

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await PreferenceUtils.init();
    await PreferenceUtils().clearAll();
    settings = SettingsRepository(PreferenceUtils());
    songs = _FakeSongs();
    bloc = SongsBloc(songs, settings, debounce: const Duration(milliseconds: 5))
      ..add(const SongsStarted());
    await Future<void>.delayed(wait);
  });
  tearDown(() => bloc.close());

  test('the catalogue follows the settings level and language', () async {
    settings.setLang(LearningLanguage.en);
    settings.setLevel('B1');
    await Future<void>.delayed(wait);
    expect(bloc.state.level, 'B1');
    expect(bloc.state.catalog.first.level, 'B1');

    settings.setLevel('A1');
    await Future<void>.delayed(wait);
    expect(bloc.state.catalog.first.level, 'A1');

    settings.setLang(LearningLanguage.fr);
    await Future<void>.delayed(wait);
    expect(bloc.state.catalog.first.artist, isNot(contains('Pharrell')));
    expect(bloc.state.catalog.every((s) => s.level != null), isTrue);
  });

  test('a query searches (debounced), clearing returns to the catalogue',
      () async {
    bloc
      ..add(const SongsQueryChanged('ade'))
      ..add(const SongsQueryChanged('adele'));
    await Future<void>.delayed(wait);
    expect(songs.queries, ['adele']);
    expect(bloc.state.results.single.title, 'Hello');
    expect(bloc.state.searching, isFalse);

    bloc.add(const SongsQueryChanged('  '));
    await Future<void>.delayed(wait);
    expect(bloc.state.query, '');
    expect(bloc.state.results, isEmpty);
    expect(bloc.state.catalog, isNotEmpty);
  });

  test('a search error sets error and keeps the catalogue', () async {
    songs.error = const SocketException('Failed host lookup');
    bloc.add(const SongsQueryChanged('adele'));
    await Future<void>.delayed(wait);
    expect(bloc.state.error, AppStrings.noInternet);
    songs.error = StateError('boom');
    bloc.add(const SongsQueryChanged('adele 2'));
    await Future<void>.delayed(wait);
    expect(bloc.state.error, AppStrings.songsSearchFailed);
    expect(bloc.state.searching, isFalse);
    expect(bloc.state.catalog, isNotEmpty);
  });
}
