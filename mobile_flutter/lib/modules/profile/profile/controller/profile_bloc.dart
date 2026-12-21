import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lingua_play/core/constants/app_enum.dart';
import 'package:lingua_play/core/constants/languages.dart';
import 'package:lingua_play/core/funcations/stats.dart';
import 'package:lingua_play/core/repository/auth_repository.dart';
import 'package:lingua_play/core/repository/data_bus.dart';
import 'package:lingua_play/core/repository/models/assessment.dart';
import 'package:lingua_play/core/repository/models/models.dart';
import 'package:lingua_play/core/repository/repository.dart';
import 'package:lingua_play/core/repository/settings_repository.dart';
import 'package:lingua_play/core/repository/tests_repository.dart';
import 'package:lingua_play/core/repository/words_repository.dart';

part 'profile_event.dart';
part 'profile_state.dart';

/// The Profile tab: today's goal and plan, level over time, saved words,
/// stats and the weekly leaderboard. Reloads quietly when any of it changes.
class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
  ProfileBloc(
    this._repo,
    this._tests,
    this._words,
    this._auth,
    SettingsRepository settings,
    DataBus bus,
  ) : super(const ProfileState()) {
    on<ProfileStarted>((event, emit) => _load(emit));
    on<ProfileRefreshed>((event, emit) => _load(emit, quiet: true));
    on<ProfileNameChanged>(_onName);
    _subs = [
      for (final t in DataTopic.values)
        bus.on(t).listen((_) => add(const ProfileRefreshed())),
      settings.changes
          .map((s) => s.lang)
          .distinct()
          .skip(1)
          .listen((_) => add(const ProfileStarted())),
    ];
  }

  final Repository _repo;
  final TestsRepository _tests;
  final WordsRepository _words;
  final AuthRepository _auth;
  late final List<StreamSubscription<Object>> _subs;

  Future<void> _load(Emitter<ProfileState> emit, {bool quiet = false}) async {
    if (!quiet || state.status != RequestStatus.success) {
      emit(state.copyWith(status: RequestStatus.loading, error: ''));
    }
    try {
      final r = await Future.wait<Object?>([
        _repo.myName(),
        _repo.activity(),
        _words.all(),
        _tests.history(),
        _tests.myLevel(),
      ]);
      emit(state.copyWith(
        status: RequestStatus.success,
        name: r[0]! as String,
        email: _auth.email,
        myId: _auth.userId ?? '',
        stats: Stats.from(r[1]! as List<DayActivity>),
        words: r[2]! as List<SavedWord>,
        history: r[3]! as List<TestRecord>,
        myLevel: () => r[4] as LevelInfo?,
      ));
    } catch (e) {
      emit(state.copyWith(status: RequestStatus.failed, error: '$e'));
      return;
    }
    await Future.wait([_loadBoard(emit), _loadContinue(emit)]);
  }

  Future<void> _loadBoard(Emitter<ProfileState> emit) async {
    try {
      emit(state.copyWith(board: await _repo.leaderboard(), boardError: ''));
    } catch (e) {
      emit(state.copyWith(boardError: '$e'));
    }
  }

  /// The last unfinished video and the last book being read.
  Future<void> _loadContinue(Emitter<ProfileState> emit) async {
    try {
      final r = await Future.wait<Object>([
        _repo.listVideos(_tests.lang),
        _repo.videoProgress(),
        _repo.bookProgress(_tests.lang),
      ]);
      final videos = r[0] as List<VideoItem>;
      final progress = r[1] as Map<String, VideoProgress>;
      final books = r[2] as List<BookProgress>;
      VideoItem? video;
      VideoProgress? at;
      for (final p in progress.values) {
        if (p.completed) continue;
        final match = videos.where((v) => v.id == p.videoId);
        if (match.isNotEmpty) {
          video = match.first;
          at = p;
          break;
        }
      }
      emit(state.copyWith(
        lastVideo: () => video,
        lastVideoAt: () => at,
        lastBook: () => books.firstOrNull,
      ));
    } catch (_) {/* "continue" is a bonus */}
  }

  Future<void> _onName(
      ProfileNameChanged event, Emitter<ProfileState> emit) async {
    final name = event.name.trim();
    if (name.isEmpty || name == state.name) return;
    final before = state.name;
    emit(state.copyWith(name: name));
    try {
      await _repo.updateName(name);
      await _loadBoard(emit);
    } catch (_) {
      emit(state.copyWith(name: before));
    }
  }

  @override
  Future<void> close() {
    for (final s in _subs) {
      s.cancel();
    }
    return super.close();
  }
}
