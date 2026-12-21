import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lingua_play/core/repository/lyrics_service.dart';
import 'package:lingua_play/core/repository/models/song.dart';

http.Response _json(Object body, [int status = 200]) => http.Response(
    jsonEncode(body), status,
    headers: {'content-type': 'application/json; charset=utf-8'});

void main() {
  test('parseLrc reads lines, skips tags and blanks, sorts, handles multi-stamps',
      () {
    final l = parseLrc(
        '[ar:X]\n[00:12.50]Hello\n[00:05.00][00:20.00]Again\n[00:30.00]\n');
    expect(l.map((e) => (e.start.inMilliseconds, e.text)), [
      (5000, 'Again'),
      (12500, 'Hello'),
      (20000, 'Again'),
    ]);
  });

  test('parseLrc reads 3-digit fractions and stamps without fractions', () {
    final l = parseLrc('[01:02.345]A\n[00:03]B');
    expect(l.map((e) => e.start.inMilliseconds), [3000, 62345]);
  });

  test('search keeps synced results only, deduped', () async {
    final service = LyricsService(MockClient((req) async {
      expect(req.url.path, '/api/search');
      expect(req.url.queryParameters['q'], 'adele hello');
      return _json([
        {
          'artistName': 'Adele',
          'trackName': 'Hello',
          'duration': 295.0,
          'instrumental': false,
          'syncedLyrics': '[00:01.00]Hello'
        },
        {
          'artistName': 'adele',
          'trackName': 'hello',
          'duration': 295,
          'instrumental': false,
          'syncedLyrics': '[00:01.00]Hello'
        },
        {
          'artistName': 'Adele',
          'trackName': 'Hello (plain)',
          'instrumental': false,
          'syncedLyrics': null,
          'plainLyrics': 'Hello'
        },
        {
          'artistName': 'Adele',
          'trackName': 'Hello (Instrumental)',
          'instrumental': true,
          'syncedLyrics': ''
        },
      ]);
    }));
    final r = await service.search('adele hello');
    expect(r.map((s) => s.title), ['Hello']);
    expect(r.single.duration, const Duration(seconds: 295));
  });

  test('lyrics uses /get when it has synced lyrics', () async {
    final service = LyricsService(MockClient((req) async {
      expect(req.url.path, '/api/get');
      expect(req.url.queryParameters['artist_name'], 'Adele');
      expect(req.url.queryParameters['track_name'], 'Hello');
      return _json({
        'artistName': 'Adele',
        'trackName': 'Hello',
        'duration': 295,
        'syncedLyrics': '[00:01.00]Hello\n[00:03.00]It\'s me'
      });
    }));
    final l = await service.lyrics(const SongRef(artist: 'Adele', title: 'Hello'));
    expect(l!.synced, isTrue);
    expect(l.lines.map((e) => e.text), ['Hello', "It's me"]);
    expect(l.song.duration, const Duration(seconds: 295));
  });

  test('lyrics falls back to search when /get is 404, null if nothing synced',
      () async {
    final paths = <String>[];
    final service = LyricsService(MockClient((req) async {
      paths.add(req.url.path);
      if (req.url.path == '/api/get') return _json({'code': 404}, 404);
      return _json([
        {
          'artistName': 'Adele',
          'trackName': 'Hello',
          'syncedLyrics': '[00:02.00]Hi'
        }
      ]);
    }));
    final l = await service.lyrics(const SongRef(artist: 'Adele', title: 'Hello'));
    expect(paths, ['/api/get', '/api/search']);
    expect(l!.lines.single.text, 'Hi');

    final empty = LyricsService(MockClient((req) async =>
        req.url.path == '/api/get' ? _json({}, 404) : _json([])));
    expect(await empty.lyrics(const SongRef(artist: 'A', title: 'B')), isNull);
  });

  test('requests carry User-Agent LinguaPlay', () async {
    final agents = <String?>[];
    final service = LyricsService(MockClient((req) async {
      agents.add(req.headers['User-Agent']);
      return _json([]);
    }));
    await service.search('x');
    expect(agents, ['LinguaPlay']);
  });

  test('SongRef.key is case-insensitive', () {
    expect(const SongRef(artist: 'Adele', title: 'Hello').key,
        const SongRef(artist: 'ADELE', title: 'hello').key);
  });
}
