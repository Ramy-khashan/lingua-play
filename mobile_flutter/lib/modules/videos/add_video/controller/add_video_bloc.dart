import 'dart:io';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:path_provider/path_provider.dart';
import 'package:video_player/video_player.dart';

import 'package:lingua_play/core/constants/app_strings.dart';
import 'package:lingua_play/core/funcations/text_utils.dart';
import 'package:lingua_play/core/funcations/translation.dart';
import 'package:lingua_play/core/repository/data_bus.dart';
import 'package:lingua_play/core/repository/models/models.dart';
import 'package:lingua_play/core/repository/repository.dart';
import 'package:lingua_play/core/repository/settings_repository.dart';
import 'package:lingua_play/core/repository/transcriber.dart';
import 'package:lingua_play/core/repository/youtube_service.dart';

part 'add_video_event.dart';
part 'add_video_state.dart';

/// Adds a video: a YouTube link (with its captions, or the AI's), or a file
/// from the phone (with an .srt, or the AI's subtitles).
class AddVideoBloc extends Bloc<AddVideoEvent, AddVideoState> {
  AddVideoBloc(
      this._youtube, this._transcriber, this._repo, this._settings, this._bus)
      : super(const AddVideoState()) {
    on<AddYoutubeFetched>(_onFetch);
    on<AddLevelPicked>(
        (event, emit) => emit(state.copyWith(level: event.level)));
    on<AddSharedToggled>(
        (event, emit) => emit(state.copyWith(shared: event.shared)));
    on<AddYoutubeSaved>(_onSaveYoutube);
    on<AddVideoPicked>((event, emit) => emit(state.copyWith(
          videoPath: event.path,
          suggestedTitle: event.path
              .split(Platform.pathSeparator)
              .last
              .replaceAll(RegExp(r'\.[^.]+$'), ''),
        )));
    on<AddSubsPicked>(_onSubs);
    on<AddLocalSaved>(_onSaveLocal);
    on<_AddProgress>((event, emit) => emit(
        state.copyWith(status: event.status, progress: () => event.fraction)));
  }

  final YoutubeService _youtube;
  final Transcriber _transcriber;
  final Repository _repo;
  final SettingsRepository _settings;
  final DataBus _bus;

  void _report(String status, double? fraction) {
    if (!isClosed) add(_AddProgress(status, fraction));
  }

  Future<void> _onFetch(
      AddYoutubeFetched event, Emitter<AddVideoState> emit) async {
    emit(state.copyWith(busy: true, error: '', draft: () => null));
    try {
      final draft = await _youtube.fetch(event.url, _settings.current.lang,
          onProgress: _report);
      emit(state.copyWith(draft: () => draft));
    } catch (e) {
      emit(state.copyWith(error: '$e'));
    } finally {
      emit(state.copyWith(busy: false, status: '', progress: () => null));
    }
  }

  Future<void> _onSaveYoutube(
      AddYoutubeSaved event, Emitter<AddVideoState> emit) async {
    final d = state.draft;
    if (d == null) return;
    d
      ..level = state.level.isEmpty ? null : state.level
      ..isShared = state.shared;
    await _persist(d, emit);
  }

  Future<void> _onSubs(AddSubsPicked event, Emitter<AddVideoState> emit) async {
    try {
      final cues = parseSubtitles(await File(event.path).readAsString());
      emit(state.copyWith(
        subsName: event.name,
        localCues: () => cues,
        error: cues.isEmpty ? AppStrings.addBadSubs.trans : '',
      ));
    } catch (e) {
      emit(state.copyWith(error: '$e'));
    }
  }

  /// Copies the video into the app, makes subtitles with the AI when there
  /// is no .srt, then saves it.
  Future<void> _onSaveLocal(
      AddLocalSaved event, Emitter<AddVideoState> emit) async {
    final source = state.videoPath;
    if (source.isEmpty) return;
    emit(state.copyWith(
        busy: true, error: '', status: AppStrings.addPreparing.trans));
    File? copy;
    try {
      final lang = _settings.current.lang;
      final duration = await _durationOf(source);
      // file_picker gives a temporary cache copy on Android: keep our own.
      final dir = Directory(
          '${(await getApplicationDocumentsDirectory()).path}/videos');
      if (!await dir.exists()) await dir.create(recursive: true);
      final name = '${DateTime.now().millisecondsSinceEpoch}_'
          '${source.split(Platform.pathSeparator).last}';
      copy = await File(source).copy('${dir.path}/$name');

      final cues = state.hasSubs
          ? state.localCues!
          : await _transcriber.localFile(copy.path, duration, lang,
              onProgress: _report);
      final title = event.title.trim();
      await _persist(
        VideoDraft(
          lang: lang.code,
          source: VideoSource.local,
          title: title.isEmpty ? AppStrings.addDefaultTitle.trans : title,
          localPath: copy.path,
          cues: cues,
          durationSec: duration?.inSeconds ?? (cues.last.endMs / 1000).round(),
          level: state.level.isEmpty ? null : state.level,
          isShared: false, // the file only exists on this phone
        ),
        emit,
      );
    } catch (e) {
      try {
        await copy?.delete();
      } catch (_) {}
      emit(state.copyWith(
          busy: false, error: '$e', status: '', progress: () => null));
    }
  }

  Future<void> _persist(VideoDraft d, Emitter<AddVideoState> emit) async {
    emit(state.copyWith(busy: true));
    try {
      final v = await _repo.addVideo(d);
      _bus.notify(DataTopic.videos);
      emit(state.copyWith(busy: false, addedId: v.id));
    } catch (e) {
      emit(state.copyWith(busy: false, error: '$e'));
    }
  }

  static Future<Duration?> _durationOf(String path) async {
    final c = VideoPlayerController.file(File(path));
    try {
      await c.initialize();
      return c.value.duration > Duration.zero ? c.value.duration : null;
    } catch (_) {
      return null;
    } finally {
      await c.dispose();
    }
  }
}
