import 'dart:convert';

import 'package:http/http.dart' as http;

import 'package:lingua_play/core/repository/models/song.dart';

final _stamp = RegExp(r'\[(\d+):(\d{1,2})(?:[.:](\d{1,3}))?\]');

/// Reads LRC text into lines sorted by time. Tags like `[ar:…]`, blank
/// lines and empty lyrics are skipped; a line with several stamps repeats.
List<LyricLine> parseLrc(String lrc) {
  final out = <LyricLine>[];
  for (final raw in const LineSplitter().convert(lrc)) {
    final stamps = <Duration>[];
    var rest = raw.trim();
    while (true) {
      final m = _stamp.matchAsPrefix(rest);
      if (m == null) break;
      final frac = m.group(3) ?? '0';
      stamps.add(Duration(
        minutes: int.parse(m.group(1)!),
        seconds: int.parse(m.group(2)!),
        milliseconds: int.parse(frac.padRight(3, '0')),
      ));
      rest = rest.substring(m.end).trimLeft();
    }
    if (stamps.isEmpty || rest.isEmpty) continue;
    for (final s in stamps) {
      out.add(LyricLine(start: s, text: rest));
    }
  }
  out.sort((a, b) => a.start.compareTo(b.start));
  return out;
}

/// Timed lyrics from LRCLIB (free, no key). Sends no personal data.
class LyricsService {
  LyricsService(this._http);
  final http.Client _http;

  static const _base = 'https://lrclib.net/api';
  static const _headers = {'User-Agent': 'LinguaPlay'};

  Future<List<SongRef>> search(String query) async {
    final seen = <String>{};
    final out = <SongRef>[];
    for (final e in await _search({'q': query})) {
      final song = _song(e);
      if (!_synced(e) || !seen.add(song.key)) continue;
      out.add(song);
      if (out.length == 20) break;
    }
    return out;
  }

  /// The synced lyrics of [song], or null when LRCLIB has none.
  Future<SongLyrics?> lyrics(SongRef song) async {
    final res = await _http.get(
        Uri.parse('$_base/get').replace(queryParameters: {
          'artist_name': song.artist,
          'track_name': song.title,
        }),
        headers: _headers);
    Map<String, dynamic>? hit;
    if (res.statusCode == 200) {
      final e = jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
      if (_synced(e)) hit = e;
    } else if (res.statusCode != 404) {
      throw http.ClientException('LRCLIB ${res.statusCode}', res.request?.url);
    }
    if (hit == null) {
      final found = await _search(
          {'track_name': song.title, 'artist_name': song.artist});
      hit = found.cast<Map<String, dynamic>?>().firstWhere(
          (e) => _synced(e!),
          orElse: () => null);
    }
    if (hit == null) return null;
    final lines = parseLrc(hit['syncedLyrics'] as String);
    if (lines.isEmpty) return null;
    final duration = _duration(hit);
    return SongLyrics(
        song: duration == null ? song : song.copyWith(duration: duration),
        lines: lines);
  }

  Future<List<Map<String, dynamic>>> _search(Map<String, String> q) async {
    final res = await _http.get(
        Uri.parse('$_base/search').replace(queryParameters: q),
        headers: _headers);
    if (res.statusCode != 200) {
      throw http.ClientException('LRCLIB ${res.statusCode}', res.request?.url);
    }
    return (jsonDecode(utf8.decode(res.bodyBytes)) as List)
        .cast<Map<String, dynamic>>();
  }

  static bool _synced(Map<String, dynamic> e) =>
      e['instrumental'] != true &&
      ((e['syncedLyrics'] as String?)?.trim().isNotEmpty ?? false);

  static Duration? _duration(Map<String, dynamic> e) {
    final d = e['duration'] as num?;
    return d == null ? null : Duration(milliseconds: (d * 1000).round());
  }

  static SongRef _song(Map<String, dynamic> e) => SongRef(
        artist: (e['artistName'] as String? ?? '').trim(),
        title: (e['trackName'] as String? ?? '').trim(),
        duration: _duration(e),
      );
}
