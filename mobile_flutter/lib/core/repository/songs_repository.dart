import 'dart:async';
import 'dart:io';

import 'package:http/http.dart' as http;

import 'package:shared_preferences/shared_preferences.dart';

import 'package:lingua_play/core/constants/app_strings.dart';
import 'package:lingua_play/core/funcations/translation.dart';
import 'package:lingua_play/core/repository/activity_repository.dart';
import 'package:lingua_play/core/repository/gemini_service.dart';
import 'package:lingua_play/core/repository/lyrics_service.dart';
import 'package:lingua_play/core/repository/models/song.dart';
import 'package:lingua_play/core/repository/settings_repository.dart';
import 'package:lingua_play/core/repository/transcriber.dart';
import 'package:lingua_play/core/repository/youtube_service.dart';

class SongException implements Exception {
  SongException(this.message);
  final String message;
  @override
  String toString() => message;
}

bool _isNetwork(Object e) =>
    e is SocketException ||
    e is TimeoutException ||
    e is http.ClientException ||
    e is HandshakeException;

/// What to tell the learner about [e]: our own messages as they are, no
/// connection as such, anything else as [fallbackKey].
String songErrorText(Object e, String fallbackKey) {
  if (e is SongException) return e.message;
  if (e is AiException) return e.message;
  if (_isNetwork(e)) return AppStrings.noInternet.trans;
  return fallbackKey.trans;
}

/// The karaoke video closest to the lyrics' length: the first within
/// ±20 s, else the closest one, else the first.
YoutubeHit? pickInstrumental(List<YoutubeHit> hits, Duration? target) {
  if (hits.isEmpty) return null;
  if (target == null) return hits.first;
  int gap(YoutubeHit h) => (h.duration! - target).inSeconds.abs();
  final timed = hits.where((h) => h.duration != null).toList();
  if (timed.isEmpty) return hits.first;
  for (final h in timed) {
    if (gap(h) <= 20) return h;
  }
  timed.sort((a, b) => gap(a).compareTo(gap(b)));
  return timed.first;
}

enum LineStatus { right, missed, wrong }

class LineResult {
  const LineResult(
      {required this.index,
      required this.status,
      this.heard = '',
      this.note = ''});
  final int index;
  final LineStatus status;
  final String heard;
  final String note;

  factory LineResult.fromJson(Map<String, dynamic> j) => LineResult(
        index: (j['index'] as num?)?.toInt() ?? -1,
        status: LineStatus.values.firstWhere((s) => s.name == j['status'],
            orElse: () => LineStatus.wrong),
        heard: j['heard'] as String? ?? '',
        note: j['note'] as String? ?? '',
      );
}

class WordTip {
  const WordTip({required this.word, this.tip = '', this.ipa = ''});
  final String word;
  final String tip;
  final String ipa;

  factory WordTip.fromJson(Map<String, dynamic> j) => WordTip(
        word: j['word'] as String? ?? '',
        tip: j['tip'] as String? ?? '',
        ipa: j['ipa'] as String? ?? '',
      );
}

/// The AI's one report after a song: words and pronunciation only.
class SongReport {
  const SongReport(
      {required this.score,
      required this.summary,
      this.lines = const [],
      this.words = const []});
  final int score;
  final String summary;
  final List<LineResult> lines;
  final List<WordTip> words;

  factory SongReport.fromJson(Map<String, dynamic> j) => SongReport(
        score: ((j['score'] as num?)?.round() ?? 0).clamp(0, 100),
        summary: j['summary'] as String? ?? '',
        lines: [
          for (final l in (j['lines'] as List? ?? const []))
            LineResult.fromJson(l as Map<String, dynamic>)
        ],
        words: [
          for (final w in (j['words'] as List? ?? const []))
            if ((w as Map<String, dynamic>)['word'] is String)
              WordTip.fromJson(w)
        ],
      );
}

/// Songs: lyrics, karaoke videos, per-song memory and the AI report.
/// Nothing here goes to Supabase; per-song data lives on the phone.
class SongsRepository {
  SongsRepository(this._lyrics, this._youtube, this._transcriber, this._ai,
      this._prefs, this._settings, this._activity);

  final LyricsService _lyrics;
  final YoutubeService _youtube;
  final Transcriber _transcriber;
  final GeminiService _ai;
  final SharedPreferences _prefs;
  final SettingsRepository _settings;
  final ActivityRepository _activity;

  Future<List<SongRef>> search(String q) => _lyrics.search(q);

  /// LRCLIB's synced lyrics; else the AI transcribes the original song.
  Future<SongLyrics> lyricsFor(SongRef s) async {
    try {
      final found = await _lyrics.lyrics(s);
      if (found != null) return found;
    } catch (e) {
      // Offline: say so, rather than "no lyrics".
      if (_isNetwork(e)) throw SongException(AppStrings.noInternet.trans);
      // LRCLIB itself failed: fall back to the AI.
    }
    try {
      final hits = await _youtube.search('${s.artist} ${s.title} lyrics',
          captionsOnly: false);
      final hit = pickInstrumental(hits, s.duration);
      if (hit == null) throw SongException(AppStrings.songsNoLyrics.trans);
      final cues =
          await _transcriber.youtube(hit.id, hit.duration, _settings.current.lang);
      final lines = [
        for (final c in cues)
          if (c.text.trim().isNotEmpty)
            LyricLine(start: c.start, text: c.text.trim())
      ];
      if (lines.isEmpty) throw SongException(AppStrings.songsNoLyrics.trans);
      return SongLyrics(
          song: s.copyWith(duration: s.duration ?? hit.duration),
          lines: lines,
          synced: false);
    } on SongException {
      rethrow;
    } catch (_) {
      throw SongException(AppStrings.songsNoLyrics.trans);
    }
  }

  /// Karaoke videos, best first (the one the learner kept, if any).
  Future<List<YoutubeHit>> instrumentals(SongRef s) async {
    final query = '${s.artist} ${s.title} karaoke instrumental';
    var hits = await _youtube.search(query, captionsOnly: false);
    // YouTube's search page sometimes comes back empty: ask once more.
    if (hits.isEmpty) hits = await _youtube.search(query, captionsOnly: false);
    final first = hits
            .where((h) => h.id == savedVideo(s))
            .cast<YoutubeHit?>()
            .firstOrNull ??
        pickInstrumental(hits, s.duration);
    if (first == null) return hits;
    return [first, ...hits.where((h) => h.id != first.id)];
  }

  String? savedVideo(SongRef s) => _prefs.getString('song_video_${s.key}');
  void saveVideo(SongRef s, String id) =>
      _prefs.setString('song_video_${s.key}', id);

  /// Lyrics timing for one version of the song (each video has its own
  /// intro, so the timing belongs to the video).
  Duration offset(SongRef s, String videoId) => Duration(
      milliseconds: _prefs.getInt('song_offset_${s.key}|$videoId') ?? 0);
  void saveOffset(SongRef s, String videoId, Duration d) =>
      _prefs.setInt('song_offset_${s.key}|$videoId', d.inMilliseconds);

  int? best(SongRef s) => _prefs.getInt('song_best_${s.key}');

  /// Keeps the highest score.
  void saveBest(SongRef s, int score) {
    final old = best(s);
    if (old == null || score > old) {
      _prefs.setInt('song_best_${s.key}', score);
    }
  }

  static const _str = {'type': 'STRING'};
  static const _schema = {
    'type': 'OBJECT',
    'properties': {
      'score': {'type': 'INTEGER'},
      'summary': _str,
      'lines': {
        'type': 'ARRAY',
        'items': {
          'type': 'OBJECT',
          'properties': {
            'index': {'type': 'INTEGER'},
            'status': {
              'type': 'STRING',
              'enum': ['right', 'missed', 'wrong']
            },
            'heard': _str,
            'note': _str,
          },
          'required': ['index', 'status'],
        },
      },
      'words': {
        'type': 'ARRAY',
        'items': {
          'type': 'OBJECT',
          'properties': {'word': _str, 'tip': _str, 'ipa': _str},
          'required': ['word', 'tip'],
        },
      },
    },
    'required': ['score', 'summary', 'lines', 'words'],
  };

  static String _time(Duration d) {
    final ms = d.inMilliseconds < 0 ? 0 : d.inMilliseconds;
    final m = ms ~/ 60000, s = (ms % 60000) / 1000;
    return '$m:${s.toStringAsFixed(1).padLeft(4, '0')}';
  }

  /// Uploads the take, asks for one report, then deletes the upload.
  Future<SongReport> judge(SongRef song, List<LyricLine> lines,
      Duration offset, File audio) async {
    final st = _settings.current;
    final native = st.native.promptName;
    final numbered = [
      for (var i = 0; i < lines.length; i++)
        '$i [${_time(lines[i].start + offset)}] ${lines[i].text}'
    ].join('\n');
    final prompt = '''
Learner level ${st.level}; native language $native; language ${st.lang.englishName}.
Song: "${song.title}" by ${song.artist}.
Numbered lyric lines with start times in the recording:
$numbered

The audio is the learner singing these lyrics over music. Ignore the music and singing quality, pitch and rhythm. Judge only whether each line's words were sung and how they were pronounced.
Give every line above a result: "right" (words sung and understandable), "missed" (not sung), or "wrong" (sung with wrong words or unclear pronunciation). In "heard" write what you heard for wrong lines.
"score" is 0-100 for words and pronunciation. List up to 8 "words" the learner should practise, with an IPA transcription.
Write `summary`, `note` and `tip` in $native. Be specific and encouraging.''';

    final file = await _ai.uploadFile(audio, mimeType: 'audio/mp4');
    try {
      final raw = await _ai.generate([
        {'text': prompt},
        {
          'fileData': {'fileUri': file.uri, 'mimeType': file.mimeType}
        },
      ], json: true, schema: _schema, timeout: const Duration(seconds: 90));
      return SongReport.fromJson(GeminiService.decodeJsonObject(raw));
    } finally {
      _ai.deleteFile(file);
    }
  }

  /// 20 XP for finishing + up to 10 for the score, and the minutes sung.
  Future<void> reward(int score, Duration sung) => _activity.add(
      xp: 20 + (score / 10).round(), minutes: (sung.inSeconds / 60).round());
}
