import 'dart:async';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lingua_play/core/components/player/player_adapter.dart';
import 'package:lingua_play/core/constants/app_strings.dart';
import 'package:lingua_play/core/repository/models/song.dart';
import 'package:lingua_play/core/repository/recorder_service.dart';
import 'package:lingua_play/core/repository/songs_repository.dart';
import 'package:lingua_play/core/repository/youtube_service.dart';
import 'package:lingua_play/modules/videos/karaoke/controller/karaoke_bloc.dart';
import 'package:lingua_play/modules/videos/karaoke/view/widget/pause_when_hidden.dart';

const _song = SongRef(artist: 'Adele', title: 'Hello');
const _lines = [
  LyricLine(start: Duration(seconds: 2), text: 'one'),
  LyricLine(start: Duration(seconds: 5), text: 'two'),
  LyricLine(start: Duration(seconds: 9), text: 'three'),
];

YoutubeHit _hit(String id) => YoutubeHit(
    id: id,
    title: id,
    channel: '',
    thumbnailUrl: '',
    duration: const Duration(minutes: 4));

class _FakePlayer extends PlayerAdapter {
  _FakePlayer(this.id);
  final String id;
  final ctrl = StreamController<Duration>.broadcast();
  final seeks = <Duration>[];
  final calls = <String>[];
  int plays = 0, pauses = 0;
  bool disposed = false;
  bool playing = false;
  @override
  Stream<Duration> get positions => ctrl.stream;
  @override
  Future<void> init() async {}
  @override
  Future<void> play() async {
    plays++;
    playing = true;
  }

  @override
  Future<void> pause() async {
    calls.add('pause');
    pauses++;
    playing = false;
  }

  @override
  Future<void> seek(Duration d) async {
    calls.add('seek');
    seeks.add(d);
  }
  @override
  Future<void> setRate(double r) async {}
  @override
  bool get isPlaying => playing;
  @override
  Widget view() => const SizedBox();
  @override
  void dispose() => disposed = true;
}

class _FakeRecorder implements RecorderService {
  bool permission = true;
  bool blocked = false;
  @override
  Future<bool> isPermanentlyDenied() async => blocked;
  int starts = 0, stops = 0, cancels = 0;
  bool get recording => starts > cancels;
  @override
  Future<bool> hasPermission() async => permission;
  @override
  Future<void> start() async => starts++;
  @override
  Future<void> pause() async {}
  @override
  Future<void> resume() async {}
  @override
  Future<File?> stop() async {
    stops++;
    if (starts == 0) return null;
    return File('${Directory.systemTemp.path}/take.m4a');
  }

  @override
  Future<void> cancel() async => cancels++;
  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

class _FakeSongs implements SongsRepository {
  bool noLyrics = false;
  Object? lyricsError;
  Object judgeError = Exception('busy');
  Duration? judgedOffset;
  List<LyricLine>? judgedLines;
  int failJudges = 0;
  int judges = 0;
  final rewards = <(int, Duration)>[];
  final bests = <int>[];
  final savedVideos = <String>[];
  Duration savedOffset = const Duration(seconds: 1);
  final offsets = <String, Duration>{};
  Duration judgeDelay = Duration.zero;
  List<YoutubeHit> hits = [_hit('a'), _hit('b')];

  @override
  Future<SongLyrics> lyricsFor(SongRef s) async {
    if (lyricsError != null) throw lyricsError!;
    if (noLyrics) throw SongException(AppStrings.songsNoLyrics);
    return SongLyrics(song: s, lines: _lines);
  }

  @override
  Future<List<YoutubeHit>> instrumentals(SongRef s) async => hits;
  @override
  Duration offset(SongRef s, String videoId) =>
      offsets[videoId] ?? savedOffset;
  @override
  void saveOffset(SongRef s, String videoId, Duration d) =>
      offsets[videoId] = d;
  @override
  void saveVideo(SongRef s, String id) => savedVideos.add(id);
  @override
  int? best(SongRef s) => null;
  @override
  void saveBest(SongRef s, int score) => bests.add(score);
  @override
  Future<SongReport> judge(SongRef song, List<LyricLine> lines,
      Duration offset, File audio) async {
    judges++;
    await Future<void>.delayed(judgeDelay);
    judgedOffset = offset;
    judgedLines = lines;
    if (failJudges-- > 0) throw judgeError;
    return const SongReport(score: 80, summary: 'good');
  }

  @override
  Future<void> reward(int score, Duration sung) async =>
      rewards.add((score, sung));
  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

void main() {
  late _FakeSongs songs;
  late _FakeRecorder recorder;
  late List<_FakePlayer> players;
  late KaraokeBloc bloc;

  _FakePlayer player() => players.last;

  Future<void> pump([int ms = 30]) =>
      Future<void>.delayed(Duration(milliseconds: ms));

  Future<void> open() async {
    bloc = KaraokeBloc(_song, songs, recorder,
        playerFor: (id) {
          final p = _FakePlayer(id);
          players.add(p);
          return p;
        },
        tick: const Duration(milliseconds: 5),
        stallAfter: const Duration(milliseconds: 60))
      ..add(const KaraokeOpened());
    await pump();
  }

  Future<void> sing() async {
    bloc.add(const KaraokeStartPressed());
    await pump(80);
  }

  Future<void> at(int seconds) async {
    player().ctrl.add(Duration(seconds: seconds));
    await pump();
  }

  setUp(() {
    songs = _FakeSongs();
    recorder = _FakeRecorder();
    players = [];
  });
  tearDown(() => bloc.close());

  test('opens: lyrics + saved offset, phase ready', () async {
    await open();
    expect(bloc.state.phase, KaraokePhase.ready);
    expect(bloc.state.lyrics!.lines, _lines);
    expect(bloc.state.offset, const Duration(seconds: 1));
    expect(player().id, 'a');
  });

  test('current line follows position + offset', () async {
    songs.savedOffset = Duration.zero;
    await open();
    expect(bloc.state.current, -1);
    await sing();
    await at(5);
    expect(bloc.state.current, 1);
    bloc.add(const KaraokeOffsetNudged(2)); // lyrics 1 s later
    await pump();
    expect(bloc.state.offset, const Duration(seconds: 1));
    expect(songs.offsets['a'], const Duration(seconds: 1));
    expect(bloc.state.current, 0);
  });

  test('permission denied keeps ready with an error', () async {
    recorder.permission = false;
    await open();
    await sing();
    expect(bloc.state.phase, KaraokePhase.ready);
    expect(bloc.state.error, AppStrings.songsMicDenied);
    expect(recorder.starts, 0);
  });

  test('start: countdown 3,2,1 then singing, recorder started once', () async {
    await open();
    final counts = <int>[];
    final sub = bloc.stream
        .where((s) => s.phase == KaraokePhase.countIn)
        .listen((s) => counts.add(s.countdown));
    await sing();
    await sub.cancel();
    expect(counts, [3, 2, 1]);
    expect(bloc.state.phase, KaraokePhase.singing);
    // At least once: the "play again" guard may already have fired.
    expect(player().plays, greaterThanOrEqualTo(1));
    // The take starts when the music really moves, not when play() is sent.
    expect(recorder.starts, 0);
    await at(1);
    await at(2);
    expect(recorder.starts, 1);
  });

  test('starting to sing remembers the video in use', () async {
    await open();
    await sing();
    expect(songs.savedVideos, ['a']);
  });

  test('the video is asked to play again when it does not start', () async {
    await open();
    await sing();
    expect(player().plays, 1);
    await pump(150); // no position arrives
    expect(player().plays, greaterThan(1));
    expect(bloc.state.phase, KaraokePhase.singing);
  });

  test('a version that never plays fails with "try another version"',
      () async {
    await open();
    await sing();
    await pump(700); // every retry ignored
    expect(bloc.state.phase, KaraokePhase.failed);
    expect(bloc.state.failure, KaraokeFailure.video);
    expect(bloc.state.error, AppStrings.songsVideoWontPlay);
    expect(recorder.recording, isFalse);
  });

  test('end of song judges, saves best, rewards once', () async {
    await open();
    await sing();
    await at(10); // the take starts here
    await at(18); // past last line (9 s) + offset (1 s) + 8 s
    expect(bloc.state.phase, KaraokePhase.singing);
    await pump(150); // the player stops moving
    expect(bloc.state.phase, KaraokePhase.report);
    expect(bloc.state.report!.score, 80);
    expect(songs.bests, [80]);
    expect(songs.rewards, [(80, const Duration(seconds: 8))]);
    expect(recorder.stops, 1);
  });

  test('times sent to the AI are measured from when recording began',
      () async {
    await open(); // saved offset 1 s
    await sing();
    await at(3); // recording starts 3 s into the song
    await at(30);
    bloc.add(const KaraokeStopPressed());
    await pump();
    expect(songs.judgedOffset, const Duration(seconds: -2));
  });

  test('stopping early only sends the lines that were reached', () async {
    await open(); // lines at 2, 5, 9 s; offset 1 s
    await sing();
    await at(1);
    await at(7);
    bloc.add(const KaraokeStopPressed());
    await pump();
    expect(bloc.state.phase, KaraokePhase.report);
    expect(songs.judgedLines!.map((l) => l.text), ['one', 'two']);
  });

  test('unknown errors are shown as a friendly message', () async {
    songs.lyricsError = const SocketException('Failed host lookup');
    await open();
    expect(bloc.state.error, AppStrings.noInternet);
    await bloc.close();

    songs = _FakeSongs()
      ..failJudges = 1
      ..judgeError = StateError('boom');
    await open();
    await sing();
    await at(1);
    await at(20);
    bloc.add(const KaraokeStopPressed());
    await pump();
    expect(bloc.state.failure, KaraokeFailure.ai);
    expect(bloc.state.error, AppStrings.songsJudgeFailed);
  });

  test('leaving during the count-in never turns the mic on', () async {
    await open();
    bloc.add(const KaraokeStartPressed());
    await pump(5);
    final p = player();
    await bloc.close();
    p.ctrl.add(const Duration(seconds: 1));
    await pump(80);
    expect(recorder.recording, isFalse);
  });

  test('stop after 2 s → failed(tooShort), judge never called', () async {
    await open();
    await sing();
    await at(2);
    bloc.add(const KaraokeStopPressed());
    await pump();
    expect(bloc.state.phase, KaraokePhase.failed);
    expect(bloc.state.failure, KaraokeFailure.tooShort);
    expect(bloc.state.error, AppStrings.songsTooShort);
    expect(songs.judges, 0);
  });

  test('AI fails then Retry succeeds without re-recording', () async {
    songs.failJudges = 1;
    await open();
    await sing();
    await at(1);
    await at(30);
    bloc.add(const KaraokeStopPressed());
    await pump();
    expect(bloc.state.phase, KaraokePhase.failed);
    expect(bloc.state.failure, KaraokeFailure.ai);
    bloc.add(const KaraokeRetryPressed());
    await pump();
    expect(bloc.state.phase, KaraokePhase.report);
    expect(songs.judges, 2);
    expect(recorder.starts, 1);
    expect(recorder.stops, 1);
    expect(songs.rewards.length, 1);
  });

  test('no lyrics anywhere → failed with songsNoLyrics', () async {
    songs.noLyrics = true;
    await open();
    expect(bloc.state.phase, KaraokePhase.failed);
    expect(bloc.state.failure, KaraokeFailure.song);
    expect(bloc.state.error, AppStrings.songsNoLyrics);
  });

  test('no instrumental → failed with songsNoInstrumental', () async {
    songs.hits = [];
    await open();
    expect(bloc.state.phase, KaraokePhase.failed);
    expect(bloc.state.error, AppStrings.songsNoInstrumental);
  });

  test('other version moves to the next hit and saves it', () async {
    await open();
    final first = player();
    bloc.add(const KaraokeOtherVersionPressed());
    await pump();
    expect(first.disposed, isTrue);
    expect(player().id, 'b');
    expect(bloc.state.hitIndex, 1);
    expect(songs.savedVideos, ['b']);
    expect(bloc.state.phase, KaraokePhase.ready);
  });

  test('other version pressed twice disposes every old player', () async {
    songs.hits = [_hit('a'), _hit('b'), _hit('c')];
    await open();
    bloc
      ..add(const KaraokeOtherVersionPressed())
      ..add(const KaraokeOtherVersionPressed());
    await pump(60);
    expect(players.map((p) => p.id), ['a', 'b', 'c']);
    expect(players.where((p) => !p.disposed).map((p) => p.id), ['c']);
    expect(bloc.state.phase, KaraokePhase.ready);
  });

  test('each version keeps its own lyrics timing', () async {
    songs.offsets['b'] = const Duration(seconds: -4);
    await open();
    expect(bloc.state.offset, const Duration(seconds: 1));
    bloc.add(const KaraokeOtherVersionPressed());
    await pump();
    expect(bloc.state.offset, const Duration(seconds: -4));
  });

  test('a video shorter than the lyrics still ends the song', () async {
    songs.hits = [
      YoutubeHit(
          id: 'short',
          title: '',
          channel: '',
          thumbnailUrl: '',
          duration: const Duration(seconds: 15))
    ];
    await open(); // lyrics end mark: 9 + 1 + 8 = 18 s
    await sing();
    await at(1);
    await at(12); // the video stops here, before its listed end
    await pump(150);
    expect(bloc.state.phase, KaraokePhase.report);
  });

  test('start over is ignored while the take is being judged', () async {
    songs.judgeDelay = const Duration(milliseconds: 40);
    await open();
    await sing();
    await at(1);
    await at(30);
    bloc
      ..add(const KaraokeStopPressed())
      ..add(const KaraokeRestartPressed());
    await pump(100);
    expect(bloc.state.phase, KaraokePhase.report);
    expect(recorder.cancels, 0);
  });

  test('count-in seeks first, then pauses (a cued video must not start)',
      () async {
    await open();
    await sing();
    final p = player();
    final beforePlay = p.calls.sublist(0, p.calls.length);
    expect(beforePlay.take(2), ['seek', 'pause']);
  });

  test('leaving while the AI judges gives no XP', () async {
    songs.judgeDelay = const Duration(milliseconds: 60);
    await open();
    await sing();
    await at(1);
    await at(30);
    bloc.add(const KaraokeStopPressed());
    await pump(10);
    await bloc.close();
    await pump(100);
    expect(songs.rewards, isEmpty);
    expect(songs.bests, isEmpty);
  });

  test('mic blocked for good: the screen can offer the settings', () async {
    recorder
      ..permission = false
      ..blocked = true;
    await open();
    await sing();
    expect(bloc.state.micBlocked, isTrue);
  });

  test('restart cancels the take and seeks to 0', () async {
    await open();
    await sing();
    await at(7);
    bloc.add(const KaraokeRestartPressed());
    await pump();
    expect(bloc.state.phase, KaraokePhase.ready);
    expect(recorder.cancels, greaterThanOrEqualTo(1));
    expect(player().seeks.last, Duration.zero);
  });

  test('a late position from the player after restart is ignored', () async {
    await open();
    await sing();
    await at(40);
    bloc.add(const KaraokeRestartPressed());
    await pump();
    await at(41); // the player reports where it was before seeking
    expect(bloc.state.position, Duration.zero);
    expect(bloc.state.current, -1);
  });

  test('a line replays from its start + offset', () async {
    await open();
    bloc.add(const KaraokeLinePlayed(1));
    await pump();
    expect(player().seeks.last, const Duration(seconds: 6));
    expect(player().plays, 1);
  });

  testWidgets('going to the background pauses the song', (tester) async {
    late KaraokeBloc b;
    await tester.runAsync(() async {
      b = bloc = KaraokeBloc(_song, _FakeSongs(), _FakeRecorder(),
          playerFor: (id) => _FakePlayer(id), tick: Duration.zero);
      b.add(const KaraokeOpened());
      await pump();
      b.add(const KaraokeStartPressed());
      await pump(80);
    });
    expect(b.state.phase, KaraokePhase.singing);
    await tester.pumpWidget(BlocProvider.value(
        value: b, child: const PauseWhenHidden(child: SizedBox())));
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    await tester.runAsync(() => pump());
    expect(b.state.phase, KaraokePhase.paused);
  });
}
