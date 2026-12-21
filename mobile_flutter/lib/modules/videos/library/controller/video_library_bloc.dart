import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lingua_play/core/constants/app_enum.dart';
import 'package:lingua_play/core/repository/data_bus.dart';
import 'package:lingua_play/core/repository/models/models.dart';
import 'package:lingua_play/core/repository/repository.dart';
import 'package:lingua_play/core/repository/settings_repository.dart';

part 'video_library_event.dart';
part 'video_library_state.dart';

/// The learner's videos in the language being learned, with progress,
/// search and filters.
class VideoLibraryBloc extends Bloc<VideoLibraryEvent, VideoLibraryState> {
  VideoLibraryBloc(this._repo, this._settings, this._bus)
      : super(const VideoLibraryState()) {
    on<VideoLibraryStarted>((event, emit) => _load(emit));
    on<VideoLibraryRefreshed>((event, emit) => _load(emit, quiet: true));
    on<VideoFilterChanged>(
        (event, emit) => emit(state.copyWith(filter: event.filter)));
    on<VideoQueryChanged>((event, emit) =>
        emit(state.copyWith(query: event.query.trim().toLowerCase())));
    on<VideoDeletePressed>(_onDelete);

    _subs = [
      _settings.changes
          .map((s) => s.lang)
          .distinct()
          .skip(1)
          .listen((_) => add(const VideoLibraryStarted())),
      _bus
          .on(DataTopic.videos)
          .listen((_) => add(const VideoLibraryRefreshed())),
    ];
  }

  final Repository _repo;
  final SettingsRepository _settings;
  final DataBus _bus;
  late final List<StreamSubscription<Object>> _subs;

  /// [quiet] keeps the list on screen while it reloads.
  Future<void> _load(Emitter<VideoLibraryState> emit,
      {bool quiet = false}) async {
    if (!quiet) emit(state.copyWith(status: RequestStatus.loading, error: ''));
    try {
      final (videos, progress) = await (
        _repo.listVideos(_settings.current.lang.code),
        _repo.videoProgress(),
      ).wait;
      emit(state.copyWith(
        status: RequestStatus.success,
        videos: videos,
        progress: progress,
        myId: _repo.userId,
        error: '',
      ));
    } catch (e) {
      emit(state.copyWith(status: RequestStatus.failed, error: '$e'));
    }
  }

  Future<void> _onDelete(
      VideoDeletePressed event, Emitter<VideoLibraryState> emit) async {
    try {
      await _repo.deleteVideo(event.id);
      _bus.notify(DataTopic.videos);
    } catch (e) {
      emit(state.copyWith(error: '$e'));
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
