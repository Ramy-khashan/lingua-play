import 'dart:async';
import 'dart:io';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lingua_play/core/components/player/player_adapter.dart';
import 'package:lingua_play/core/constants/app_strings.dart';
import 'package:lingua_play/core/funcations/bloc_transformers.dart';
import 'package:lingua_play/core/funcations/translation.dart';
import 'package:lingua_play/core/repository/models/song.dart';
import 'package:lingua_play/core/repository/recorder_service.dart';
import 'package:lingua_play/core/repository/songs_repository.dart';
import 'package:lingua_play/core/repository/youtube_service.dart';

part 'karaoke_event.dart';
part 'karaoke_state.dart';

typedef KaraokePlayerFactory = PlayerAdapter Function(String youtubeId);

/// One song, from loading to the AI's report: count-in, timed lyrics over
/// the karaoke video, recording, then one judgement after the song ends.
class KaraokeBloc extends Bloc<KaraokeEvent, KaraokeState> {
  KaraokeBloc(
    this.song,
    this._songs,
    this._recorder, {
    KaraokePlayerFactory? playerFor,
    this.tick = const Duration(seconds: 1),
    this.stallAfter = const Duration(seconds: 2),
  })  : _playerFor = playerFor ?? ((id) => YoutubeAdapter(id, autoPlay: false)),
        super(const KaraokeState()) {
    on<KaraokeOpened>(_onOpened);
    on<KaraokeStartPressed>(_onStart, transformer: sequential());
    on<KaraokePausePressed>(_onPause);
    on<KaraokeResumePressed>(_onResume);
    on<KaraokeRestartPressed>(_onRestart);
    on<KaraokeStopPressed>(_onStop, transformer: sequential());
    on<KaraokeOffsetNudged>(_onNudge);
    on<KaraokeOtherVersionPressed>(_onOtherVersion, transformer: sequential());
    on<KaraokeRetryPressed>(_onRetry, transformer: sequential());
    on<KaraokeLinePlayed>(_onLine);
    on<KaraokeMicSettingsPressed>((event, emit) => _recorder.openSettings());
    on<_KaraokeTicked>(_onTick);
    on<_KaraokeWatched>(_onWatch);
  }

  final SongRef song;
  final SongsRepository _songs;
  final RecorderService _recorder;
  final KaraokePlayerFactory _playerFor;

  /// One count-in step.
  final Duration tick;

  /// After the last line, the song is over once the video stops this long.
  final Duration stallAfter;

  /// Silence after the last line before the end check starts.
  static const _tail = Duration(seconds: 8);
  static const _minSung = Duration(seconds: 5);

  PlayerAdapter? player;
  StreamSubscription<Duration>? _positions;
  Timer? _watch;
  Timer? _linePause;
  DateTime _lastMove = DateTime.now();
  File? _take;
  int _replays = 0;
  bool _closing = false;

  /// Where the song was when the recording began (null: not recording).
  /// Times sent to the AI are measured from here.
  Duration? _recFrom;
  Duration _judgeOffset = Duration.zero;
  List<LyricLine> _judgeLines = const [];

  SongRef get _song => state.lyrics?.song ?? song;

  Future<void> _onOpened(
      KaraokeOpened event, Emitter<KaraokeState> emit) async {
    emit(state.copyWith(phase: KaraokePhase.loading, error: ''));
    try {
      final lyrics = await _songs.lyricsFor(song);
      final hits = await _songs.instrumentals(lyrics.song);
      if (hits.isEmpty) {
        throw SongException(AppStrings.songsNoInstrumental.trans);
      }
      emit(state.copyWith(
          lyrics: lyrics,
          hits: hits,
          hitIndex: 0,
          offset: _songs.offset(song, hits.first.id)));
      await _usePlayer(hits.first.id);
      emit(state.copyWith(phase: KaraokePhase.ready));
    } on SongException catch (e) {
      emit(state.copyWith(
          phase: KaraokePhase.failed,
          failure: KaraokeFailure.song,
          error: e.message));
    } catch (e) {
      emit(state.copyWith(
          phase: KaraokePhase.failed,
          failure: KaraokeFailure.song,
          error: songErrorText(e, AppStrings.songsLoadFailed)));
    }
  }

  Future<void> _usePlayer(String id) async {
    await _positions?.cancel();
    player?.dispose();
    final p = player = _playerFor(id);
    await p.init();
    _positions = p.positions.listen((d) {
      if (!isClosed) add(_KaraokeTicked(d));
    });
  }

  Future<void> _onStart(
      KaraokeStartPressed event, Emitter<KaraokeState> emit) async {
    if (state.phase != KaraokePhase.ready || player == null) return;
    if (!await _recorder.hasPermission()) {
      emit(state.copyWith(
          error: AppStrings.songsMicDenied.trans,
          micBlocked: await _recorder.isPermanentlyDenied()));
      return;
    }
    _linePause?.cancel();
    // Keep this version next time, so the saved lyrics timing still fits.
    _songs.saveVideo(song, state.hits[state.hitIndex].id);
    // Seek, then pause: seeking a cued video starts it.
    await player!.seek(Duration.zero);
    await player!.pause();
    emit(state.copyWith(
        phase: KaraokePhase.countIn,
        countdown: 3,
        micBlocked: false,
        error: '',
        failure: KaraokeFailure.none,
        report: () => null,
        position: Duration.zero));
    for (var n = 3; n >= 1; n--) {
      if (n < 3) emit(state.copyWith(countdown: n));
      await Future<void>.delayed(tick);
      if (isClosed || state.phase != KaraokePhase.countIn) return;
    }
    // The take starts on the first tick that moves (see _onTick), so it
    // lines up with the music even when YouTube starts late.
    _recFrom = null;
    _replays = 0;
    await player!.play();
    _lastMove = DateTime.now();
    emit(state.copyWith(phase: KaraokePhase.singing, countdown: 0));
    _watch?.cancel();
    _watch = Timer.periodic(stallAfter ~/ 3, (_) {
      if (!isClosed) add(const _KaraokeWatched());
    });
  }

  Future<void> _onPause(
      KaraokePausePressed event, Emitter<KaraokeState> emit) async {
    if (state.phase != KaraokePhase.singing) return;
    emit(state.copyWith(phase: KaraokePhase.paused));
    await player?.pause();
    if (_recFrom != null) await _recorder.pause();
  }

  Future<void> _onResume(
      KaraokeResumePressed event, Emitter<KaraokeState> emit) async {
    if (state.phase != KaraokePhase.paused) return;
    if (_recFrom != null) await _recorder.resume();
    await player?.play();
    _lastMove = DateTime.now();
    emit(state.copyWith(phase: KaraokePhase.singing));
  }

  Future<void> _onRestart(
      KaraokeRestartPressed event, Emitter<KaraokeState> emit) async {
    // Nothing to start over while loading or while the AI is judging.
    if (state.phase == KaraokePhase.loading ||
        state.phase == KaraokePhase.judging) {
      return;
    }
    _watch?.cancel();
    _linePause?.cancel();
    _take = null;
    _recFrom = null;
    emit(state.copyWith(
        phase: KaraokePhase.ready,
        countdown: 0,
        position: Duration.zero,
        report: () => null,
        error: '',
        failure: KaraokeFailure.none,
        newBest: false));
    await _recorder.cancel();
    await player?.seek(Duration.zero);
    await player?.pause();
  }

  Future<void> _onStop(
      KaraokeStopPressed event, Emitter<KaraokeState> emit) async {
    if (state.phase == KaraokePhase.countIn) {
      emit(state.copyWith(phase: KaraokePhase.ready, countdown: 0));
      return;
    }
    if (state.phase != KaraokePhase.singing &&
        state.phase != KaraokePhase.paused) {
      return;
    }
    _watch?.cancel();
    final from = _recFrom;
    _recFrom = null;
    final at = state.position;
    final sung = from == null ? Duration.zero : at - from;
    emit(state.copyWith(phase: KaraokePhase.judging, sung: sung));
    await player?.pause();
    final take = from == null ? null : await _recorder.stop();
    if (_closing || state.phase != KaraokePhase.judging) return;
    if (take == null || sung < _minSung) {
      await _recorder.cancel();
      emit(state.copyWith(
          phase: KaraokePhase.failed,
          failure: KaraokeFailure.tooShort,
          error: AppStrings.songsTooShort.trans));
      return;
    }
    _take = take;
    // Only the lines the learner reached, timed from the start of the take.
    _judgeOffset = state.offset - from!;
    _judgeLines = [
      for (final l in state.lines)
        if (l.start + state.offset < at) l
    ];
    await _judge(emit);
  }

  Future<void> _judge(Emitter<KaraokeState> emit) async {
    final take = _take;
    if (take == null) return;
    emit(state.copyWith(
        phase: KaraokePhase.judging, error: '', failure: KaraokeFailure.none));
    try {
      final report = await _songs.judge(_song, _judgeLines, _judgeOffset, take);
      // Left the screen while waiting: nothing is awarded.
      if (_closing) return;
      final old = _songs.best(song);
      _songs.saveBest(song, report.score);
      await _songs.reward(report.score, state.sung);
      emit(state.copyWith(
        phase: KaraokePhase.report,
        report: () => report,
        newBest: old == null || report.score > old,
        xp: 20 + (report.score / 10).round(),
      ));
    } catch (e) {
      emit(state.copyWith(
          phase: KaraokePhase.failed,
          failure: KaraokeFailure.ai,
          error: songErrorText(e, AppStrings.songsJudgeFailed)));
    }
  }

  Future<void> _onRetry(
      KaraokeRetryPressed event, Emitter<KaraokeState> emit) async {
    if (state.failure != KaraokeFailure.ai) return;
    await _judge(emit);
  }

  void _onNudge(KaraokeOffsetNudged event, Emitter<KaraokeState> emit) {
    final offset = state.offset + Duration(milliseconds: 500 * event.steps);
    if (state.hits.isNotEmpty) {
      _songs.saveOffset(song, state.hits[state.hitIndex].id, offset);
    }
    emit(state.copyWith(offset: offset));
  }

  Future<void> _onOtherVersion(
      KaraokeOtherVersionPressed event, Emitter<KaraokeState> emit) async {
    if (!state.hasOtherVersion ||
        state.phase == KaraokePhase.singing ||
        state.phase == KaraokePhase.paused ||
        state.phase == KaraokePhase.countIn ||
        state.phase == KaraokePhase.judging) {
      return;
    }
    final next = (state.hitIndex + 1) % state.hits.length;
    final id = state.hits[next].id;
    emit(state.copyWith(
        phase: KaraokePhase.loading,
        hitIndex: next,
        offset: _songs.offset(song, id),
        position: Duration.zero,
        report: () => null,
        error: '',
        failure: KaraokeFailure.none));
    _songs.saveVideo(song, id);
    _take = null;
    _recFrom = null;
    try {
      await _recorder.cancel();
      await _usePlayer(id);
      emit(state.copyWith(phase: KaraokePhase.ready));
    } catch (e) {
      emit(state.copyWith(
          phase: KaraokePhase.failed,
          failure: KaraokeFailure.video,
          error: songErrorText(e, AppStrings.songsLoadFailed)));
    }
  }

  Future<void> _onLine(
      KaraokeLinePlayed event, Emitter<KaraokeState> emit) async {
    final p = player;
    final lines = state.lines;
    if (p == null || event.index < 0 || event.index >= lines.length) return;
    if (state.phase != KaraokePhase.ready &&
        state.phase != KaraokePhase.report &&
        state.phase != KaraokePhase.failed) {
      return;
    }
    final start = lines[event.index].start + state.offset;
    final end = event.index + 1 < lines.length
        ? lines[event.index + 1].start + state.offset
        : start + const Duration(seconds: 6);
    _linePause?.cancel();
    await p.seek(start < Duration.zero ? Duration.zero : start);
    await p.play();
    _linePause = Timer(end - start, () => p.pause());
  }

  Future<void> _onTick(_KaraokeTicked event, Emitter<KaraokeState> emit) async {
    // Only the song being sung moves the lyrics: when stopped, YouTube may
    // still report where it was before seeking back.
    if (state.phase != KaraokePhase.singing &&
        state.phase != KaraokePhase.paused) {
      return;
    }
    if (event.position != state.position) _lastMove = DateTime.now();
    emit(state.copyWith(position: event.position));
    // The music really started: begin the take now.
    if (state.phase == KaraokePhase.singing &&
        _recFrom == null &&
        event.position > Duration.zero &&
        !_closing) {
      _recFrom = event.position;
      await _recorder.start();
      // Left the screen meanwhile: never leave the mic on.
      if (_closing || _recFrom == null) await _recorder.cancel();
    }
    // The video reached its end.
    final length =
        state.hits.isEmpty ? null : state.hits[state.hitIndex].duration;
    if (state.phase == KaraokePhase.singing &&
        length != null &&
        event.position >= length - const Duration(seconds: 1)) {
      add(const KaraokeStopPressed());
    }
  }

  void _onWatch(_KaraokeWatched event, Emitter<KaraokeState> emit) {
    if (state.phase != KaraokePhase.singing || state.lines.isEmpty) return;
    // The video never started (the web player dropped the command): ask
    // again, a few times (about 18 s on a slow network).
    if (_recFrom == null &&
        state.position == Duration.zero &&
        DateTime.now().difference(_lastMove) >= stallAfter) {
      if (_replays < 8) {
        _replays++;
        _lastMove = DateTime.now();
        player?.play();
      } else {
        // This version won't play here (often: embedding blocked).
        _watch?.cancel();
        player?.pause();
        emit(state.copyWith(
            phase: KaraokePhase.failed,
            failure: KaraokeFailure.video,
            error: AppStrings.songsVideoWontPlay.trans));
      }
      return;
    }
    var endMark = state.lines.last.start + state.offset + _tail;
    // A video shorter than the lyrics ends first.
    final length = state.hits[state.hitIndex].duration;
    if (length != null && length - _tail < endMark) endMark = length - _tail;
    if (state.position >= endMark &&
        DateTime.now().difference(_lastMove) >= stallAfter) {
      add(const KaraokeStopPressed());
    }
  }

  @override
  Future<void> close() async {
    _closing = true;
    _watch?.cancel();
    _linePause?.cancel();
    await _positions?.cancel();
    player?.dispose();
    await _recorder.cancel();
    return super.close();
  }
}
