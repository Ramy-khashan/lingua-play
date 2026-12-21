import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lingua_play/core/components/player/player_adapter.dart';
import 'package:lingua_play/core/constants/app_constant.dart';
import 'package:lingua_play/core/constants/app_enum.dart';
import 'package:lingua_play/core/funcations/text_utils.dart';
import 'package:lingua_play/core/repository/activity_repository.dart';
import 'package:lingua_play/core/repository/ai_tutor.dart';
import 'package:lingua_play/core/repository/data_bus.dart';
import 'package:lingua_play/core/repository/models/models.dart';
import 'package:lingua_play/core/repository/repository.dart';
import 'package:lingua_play/core/repository/settings_repository.dart';

part 'player_event.dart';
part 'player_state.dart';

/// Makes the player for a video (swapped in tests).
typedef AdapterFactory = PlayerAdapter Function(
    VideoItem video, Duration start);

PlayerAdapter _defaultAdapter(VideoItem v, Duration start) =>
    v.source == VideoSource.youtube
        ? YoutubeAdapter(v.youtubeId!, start: start)
        : LocalAdapter(v.localPath!, start: start);

/// One video with its subtitles: follows the sentence being spoken, loops
/// or pauses per sentence, translates lines, and saves where the learner
/// stopped and how long they watched.
class PlayerBloc extends Bloc<PlayerEvent, PlayerState> {
  PlayerBloc(
    this.videoId,
    this._repo,
    this._activity,
    this._tutor,
    this._settings,
    this._bus, {
    AdapterFactory? adapterFor,
  })  : _adapterFor = adapterFor ?? _defaultAdapter,
        super(PlayerState(
          mode: _settings.current.subtitleMode,
          autoPause: _settings.current.autoPause,
        )) {
    on<PlayerStarted>(_onStarted);
    on<_PlayerTicked>(_onTick);
    on<PlayerCueSought>((event, emit) => _seek(event.index, emit));
    on<PlayerReplayPressed>((event, emit) => _seek(state.current, emit));
    on<PlayerLoopToggled>((event, emit) => emit(state.copyWith(
        loop: state.loop < 0 && state.current >= 0 ? state.current : -1)));
    on<PlayerRateCycled>(_onRate);
    on<PlayerModeChanged>((event, emit) {
      _settings.setSubtitleMode(event.mode);
      emit(state.copyWith(
          mode: event.mode,
          revealed: event.mode == SubtitleMode.hidden ? const {} : null));
      _prefetchNext();
    });
    on<PlayerAutoPauseToggled>((event, emit) {
      _pausedAfter = state.current;
      _settings.setAutoPause(!state.autoPause);
      emit(state.copyWith(autoPause: !state.autoPause));
    });
    on<PlayerRevealed>((event, emit) =>
        emit(state.copyWith(revealed: {...state.revealed, event.index})));
    on<PlayerTranslationNeeded>(_onTranslate);
    on<PlayerPaused>((event, emit) => _player?.pause());
    on<PlayerResumed>((event, emit) => _player?.play());
    on<PlayerCuePlayedOnce>(_onPlayOnce);
    on<_PlayerWordsChanged>((event, emit) => _loadSaved(emit));
    _wordsSub = _bus
        .on(DataTopic.words)
        .listen((_) => add(const _PlayerWordsChanged()));
  }

  final String videoId;
  final Repository _repo;
  final ActivityRepository _activity;
  final AiTutor _tutor;
  final SettingsRepository _settings;
  final DataBus _bus;
  final AdapterFactory _adapterFor;

  PlayerAdapter? _player;
  StreamSubscription<Duration>? _posSub;
  late final StreamSubscription<DataTopic> _wordsSub;
  Timer? _saveTimer;
  Duration _pos = Duration.zero;
  int _watchedMs = 0;
  bool _completed = false;
  int? _pausedAfter;

  static const rates = [0.5, 0.75, 1.0, 1.25];

  /// The video surface and transport (only after [PlayerStarted] loads).
  PlayerAdapter get player => _player!;

  List<Cue> get _cues => state.video?.cues ?? const [];

  Future<void> _onStarted(
      PlayerStarted event, Emitter<PlayerState> emit) async {
    emit(state.copyWith(status: RequestStatus.loading, error: ''));
    try {
      final v = await _repo.getVideo(videoId);
      final progress = (await _repo.videoProgress())[v.id];
      var start = Duration.zero;
      // Resume a little before where the learner stopped.
      if (progress != null &&
          !progress.completed &&
          progress.positionMs > 5000) {
        start = Duration(milliseconds: progress.positionMs - 2000);
      }
      _completed = progress?.completed ?? false;
      final p = _adapterFor(v, start);
      await p.init();
      if (isClosed) {
        p.dispose();
        return;
      }
      _player = p;
      _posSub = p.positions.listen((d) => add(_PlayerTicked(d)));
      _saveTimer =
          Timer.periodic(const Duration(seconds: 20), (_) => _saveProgress());
      emit(state.copyWith(status: RequestStatus.success, video: v));
      await _loadSaved(emit);
    } catch (e) {
      emit(state.copyWith(status: RequestStatus.failed, error: '$e'));
    }
  }

  void _onTick(_PlayerTicked event, Emitter<PlayerState> emit) {
    final p = event.position;
    final step = p - _pos;
    if (step > Duration.zero && step < const Duration(seconds: 2)) {
      _watchedMs += step.inMilliseconds;
    }
    _pos = p;
    final ms = p.inMilliseconds;
    final cues = _cues;
    if (cues.isEmpty) return;

    // Loop one sentence.
    final loop = state.loop;
    if (loop >= 0 && ms >= cues[loop].endMs) {
      _player?.seek(cues[loop].start);
      return;
    }

    // Pause after each sentence.
    final cur = state.current;
    if (state.autoPause &&
        cur >= 0 &&
        _pausedAfter != cur &&
        ms >= cues[cur].endMs) {
      _pausedAfter = cur;
      _player?.pause();
    }

    final idx = cueIndexAt(cues, ms);
    if (idx != cur) {
      emit(state.copyWith(current: idx));
      _prefetchNext();
    }

    final total = (state.video?.durationSec ?? 0) * 1000;
    if (!_completed && total > 0 && ms > total - 15000) {
      _completed = true;
      _saveProgress();
    }
  }

  /// The AI can take a few seconds, so the next line's translation is
  /// fetched while the current one plays.
  void _prefetchNext() {
    if (state.mode == SubtitleMode.targetAndArabic && state.current >= 0) {
      add(PlayerTranslationNeeded(state.current + 1));
    }
  }

  void _seek(int i, Emitter<PlayerState> emit) {
    if (i < 0 || i >= _cues.length) return;
    _pausedAfter = null;
    emit(state.copyWith(current: i, loop: state.loop >= 0 ? i : null));
    _prefetchNext();
    _player?.seek(_cues[i].start);
    _player?.play();
  }

  void _onRate(PlayerRateCycled event, Emitter<PlayerState> emit) {
    final i = rates.indexOf(state.rate);
    final next = rates[(i + 1) % rates.length];
    _player?.setRate(next);
    emit(state.copyWith(rate: next));
  }

  Future<void> _onTranslate(
      PlayerTranslationNeeded event, Emitter<PlayerState> emit) async {
    final i = event.index;
    if (i < 0 || i >= _cues.length || state.translations.containsKey(i)) {
      return;
    }
    emit(state.copyWith(translations: {...state.translations, i: ''}));
    String text;
    try {
      text = await _tutor.translate(_cues[i].text, _settings.current.lang);
    } catch (_) {
      text = '—';
    }
    emit(state.copyWith(translations: {...state.translations, i: text}));
  }

  /// Plays one sentence and stops (to hear it before repeating it).
  Future<void> _onPlayOnce(
      PlayerCuePlayedOnce event, Emitter<PlayerState> emit) async {
    final i = event.index;
    if (i < 0 || i >= _cues.length || _player == null) return;
    emit(state.copyWith(loop: -1));
    _pausedAfter = i;
    await _player!.seek(_cues[i].start);
    await _player!.play();
    await Future<void>.delayed(
        _cues[i].end - _cues[i].start + const Duration(milliseconds: 300));
    await _player?.pause();
  }

  Future<void> _loadSaved(Emitter<PlayerState> emit) async {
    try {
      final words = await _repo.listWords(_settings.current.lang.code);
      emit(state.copyWith(saved: {
        for (final w in words) ...[w.lemma.toLowerCase(), w.word.toLowerCase()]
      }));
    } catch (_) {/* underlines are a bonus */}
  }

  Future<void> _saveProgress() async {
    final v = state.video;
    if (v == null) return;
    try {
      await _repo.saveVideoProgress(v.id, _pos.inMilliseconds,
          completed: _completed);
    } catch (_) {/* saved on the next tick */}
  }

  @override
  Future<void> close() async {
    _posSub?.cancel();
    _wordsSub.cancel();
    _saveTimer?.cancel();
    _player?.dispose();
    final minutes = _watchedMs ~/ 60000;
    if (minutes > 0) {
      _activity.add(minutes: minutes, xp: minutes * Xp.perMinute);
    }
    _saveProgress().then((_) => _bus.notify(DataTopic.videos));
    return super.close();
  }
}
