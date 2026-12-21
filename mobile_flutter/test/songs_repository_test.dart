import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lingua_play/core/constants/app_strings.dart';
import 'package:lingua_play/core/constants/languages.dart';
import 'package:lingua_play/core/constants/song_catalog.dart';
import 'package:lingua_play/core/funcations/preference_utils.dart';
import 'package:lingua_play/core/repository/activity_repository.dart';
import 'package:lingua_play/core/repository/gemini_service.dart';
import 'package:lingua_play/core/repository/lyrics_service.dart';
import 'package:lingua_play/core/repository/models/models.dart';
import 'package:lingua_play/core/repository/models/song.dart';
import 'package:lingua_play/core/repository/settings_repository.dart';
import 'package:lingua_play/core/repository/songs_repository.dart';
import 'package:lingua_play/core/repository/transcriber.dart';
import 'package:lingua_play/core/repository/youtube_service.dart';

YoutubeHit _hit(String id, [int? seconds]) => YoutubeHit(
    id: id,
    title: id,
    channel: 'c',
    thumbnailUrl: '',
    duration: seconds == null ? null : Duration(seconds: seconds));

class _FakeLyrics implements LyricsService {
  SongLyrics? result;
  Object? error;
  @override
  Future<SongLyrics?> lyrics(SongRef song) async {
    if (error != null) throw error!;
    return result;
  }
  @override
  Future<List<SongRef>> search(String query) async => [];
  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

class _FakeYoutube implements YoutubeService {
  List<YoutubeHit> hits = [];
  int emptyFirst = 0;
  final queries = <(String, bool)>[];
  @override
  Future<List<YoutubeHit>> search(String query,
      {bool captionsOnly = true}) async {
    queries.add((query, captionsOnly));
    if (emptyFirst-- > 0) return [];
    return hits;
  }

  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

class _FakeTranscriber implements Transcriber {
  List<Cue>? cues;
  int calls = 0;
  @override
  Future<List<Cue>> youtube(String videoId, Duration? duration,
      LearningLanguage lang,
      {TranscribeProgress? onProgress}) async {
    calls++;
    if (cues == null) throw AiException('nope');
    return cues!;
  }

  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

class _FakeGemini implements GeminiService {
  String reply = '{}';
  final deleted = <String>[];
  List<Map<String, dynamic>>? sent;
  @override
  Future<GeminiFile> uploadFile(File file,
          {required String mimeType,
          void Function(double progress)? onProgress}) async =>
      GeminiFile(name: 'files/1', uri: 'u', mimeType: mimeType);
  @override
  Future<String> generate(List<Map<String, dynamic>> parts,
      {bool json = false,
      List<String>? models,
      Duration timeout = const Duration(seconds: 40),
      Map<String, dynamic> extraConfig = const {},
      Map<String, dynamic>? schema,
      bool interactive = false}) async {
    sent = parts;
    return reply;
  }

  @override
  Future<void> deleteFile(GeminiFile f) async => deleted.add(f.name);
  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

class _FakeActivity implements ActivityRepository {
  final adds = <(int, int)>[];
  @override
  Future<void> add(
      {int xp = 0, int minutes = 0, int words = 0, int reviews = 0}) async {
    adds.add((xp, minutes));
  }

  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

void main() {
  const song = SongRef(artist: 'Adele', title: 'Hello');
  late _FakeLyrics lyrics;
  late _FakeYoutube youtube;
  late _FakeTranscriber transcriber;
  late _FakeGemini gemini;
  late _FakeActivity activity;
  late SongsRepository repo;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await PreferenceUtils.init();
    await PreferenceUtils().clearAll();
    lyrics = _FakeLyrics();
    youtube = _FakeYoutube();
    transcriber = _FakeTranscriber();
    gemini = _FakeGemini();
    activity = _FakeActivity();
    repo = SongsRepository(lyrics, youtube, transcriber, gemini,
        PreferenceUtils().raw, SettingsRepository(PreferenceUtils()), activity);
  });

  test('pickInstrumental: within 20 s, else closest, else first', () {
    final hits = [_hit('a', 210), _hit('b', 245), _hit('c', 300)];
    expect(pickInstrumental(hits, const Duration(seconds: 240))!.id, 'b');
    expect(pickInstrumental(hits, const Duration(seconds: 400))!.id, 'c');
    expect(pickInstrumental([_hit('x'), _hit('y')], const Duration(seconds: 9))!.id,
        'x');
    expect(pickInstrumental(hits, null)!.id, 'a');
    expect(pickInstrumental([], const Duration(seconds: 1)), isNull);
  });

  test('catalogFor puts the level first then neighbours', () {
    final b1 = catalogFor('en', 'B1');
    expect(b1.first.level, 'B1');
    expect(b1.map((s) => s.level).toSet().containsAll({'A2', 'B2'}), isTrue);
    for (final lang in ['en', 'es', 'de', 'fr']) {
      expect(catalogFor(lang, 'A1'), isNotEmpty, reason: lang);
    }
    expect(catalogFor('xx', 'B1'), isEmpty);
  });

  test('per-song memory: video, offset, best keeps the max', () {
    expect(repo.savedVideo(song), isNull);
    repo.saveVideo(song, 'vid');
    repo.saveOffset(song, 'vid', const Duration(milliseconds: -1500));
    repo.saveBest(song, 70);
    repo.saveBest(song, 40);
    expect(repo.savedVideo(const SongRef(artist: 'ADELE', title: 'hello')),
        'vid');
    expect(repo.offset(song, 'vid'), const Duration(milliseconds: -1500));
    expect(repo.offset(song, 'other'), Duration.zero);
    expect(repo.best(song), 70);
  });

  test('instrumentals puts the saved id first, else orders by pickInstrumental',
      () async {
    youtube.hits = [_hit('a', 100), _hit('b', 295), _hit('c', 300)];
    final s = song.copyWith(duration: const Duration(seconds: 296));
    expect((await repo.instrumentals(s)).map((h) => h.id), ['b', 'a', 'c']);
    expect(youtube.queries.last, ('Adele Hello karaoke instrumental', false));
    repo.saveVideo(s, 'c');
    expect((await repo.instrumentals(s)).first.id, 'c');
  });

  test('instrumentals searches again once when YouTube returns nothing',
      () async {
    youtube.hits = [_hit('a', 100)];
    youtube.emptyFirst = 1;
    expect((await repo.instrumentals(song)).map((h) => h.id), ['a']);
    expect(youtube.queries.length, 2);
  });

  test('SongReport.fromJson clamps score 0..100 and unknown status → wrong', () {
    final r = SongReport.fromJson({
      'score': 140,
      'summary': 'ok',
      'lines': [
        {'index': 0, 'status': 'right', 'heard': 'a', 'note': ''},
        {'index': 1, 'status': 'meh'},
      ],
      'words': [
        {'word': 'hello', 'tip': 't', 'ipa': '/h/'}
      ],
    });
    expect(r.score, 100);
    expect(r.lines.map((l) => l.status), [LineStatus.right, LineStatus.wrong]);
    expect(r.words.single.word, 'hello');
    expect(SongReport.fromJson({'score': -3}).score, 0);
  });

  test('reward gives 20 + score/10 XP and the minutes sung', () async {
    await repo.reward(85, const Duration(minutes: 3, seconds: 20));
    expect(activity.adds, [(29, 3)]);
  });

  test('lyricsFor falls back to transcription; throws SongException when that fails',
      () async {
    lyrics.result = null;
    youtube.hits = [_hit('orig', 200)];
    transcriber.cues = [
      const Cue(startMs: 1000, endMs: 2000, text: 'Hello'),
      const Cue(startMs: 3000, endMs: 4000, text: 'from the other side'),
    ];
    final l = await repo.lyricsFor(song);
    expect(l.synced, isFalse);
    expect(l.lines.map((e) => (e.start.inSeconds, e.text)),
        [(1, 'Hello'), (3, 'from the other side')]);
    expect(l.song.duration, const Duration(seconds: 200));
    expect(youtube.queries.last.$1, 'Adele Hello lyrics');

    transcriber.cues = null;
    expect(repo.lyricsFor(song), throwsA(isA<SongException>()));
  });

  test('offline: lyricsFor says so instead of "no lyrics"', () async {
    lyrics.error = const SocketException('Failed host lookup');
    await expectLater(
        repo.lyricsFor(song),
        throwsA(isA<SongException>()
            .having((e) => e.message, 'message', AppStrings.noInternet)));
    expect(transcriber.calls, 0);
  });

  test('reward rounds the minutes sung', () async {
    await repo.reward(0, const Duration(minutes: 3, seconds: 55));
    expect(activity.adds, [(20, 4)]);
  });

  test('judge uploads audio/mp4, sends lyrics, deletes the file', () async {
    gemini.reply = '{"score":72,"summary":"s","lines":[],"words":[]}';
    final f = File('${Directory.systemTemp.path}/t.m4a')..writeAsBytesSync([1]);
    final r = await repo.judge(
        song,
        const [LyricLine(start: Duration(seconds: 2), text: 'Hello there')],
        const Duration(milliseconds: 500),
        f);
    expect(r.score, 72);
    expect(gemini.deleted, ['files/1']);
    expect(gemini.sent!.first['text'], contains('Hello there'));
    expect(gemini.sent!.last['fileData']['mimeType'], 'audio/mp4');
  });
}
