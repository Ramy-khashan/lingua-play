import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:http/http.dart' as http;
import 'package:lingua_play/core/constants/app_strings.dart';
import 'package:lingua_play/core/funcations/translation.dart';

/// One row of Project Gutenberg's official catalog.
class CatalogBook {
  const CatalogBook({
    required this.id,
    required this.title,
    required this.author,
    required this.langs,
    required this.tags,
  });
  final int id;
  final String title;
  final String? author; // "Jane Austen"
  final List<String> langs;
  final String tags; // lowercase subjects + bookshelves, for matching

  String get textUrl => 'https://www.gutenberg.org/cache/epub/$id/pg$id.txt';
  String get coverUrl =>
      'https://www.gutenberg.org/cache/epub/$id/pg$id.cover.medium.jpg';
}

/// Offline-capable book search over Gutenberg's daily catalog CSV
/// (~5.6 MB gzip). Used when the gutendex.com API is down.
class GutenbergCatalog {
  GutenbergCatalog(this._http, this._dir);
  final http.Client _http;
  final Future<Directory> Function() _dir;

  static const _csvUrl =
      'https://www.gutenberg.org/cache/epub/feeds/pg_catalog.csv.gz';
  static const _topUrl = 'https://www.gutenberg.org/browse/scores/top';
  static const _maxAge = Duration(days: 14);

  Future<List<CatalogBook>>? _books;
  Future<Map<int, int>>? _rank;

  Future<List<CatalogBook>> books() =>
      _books ??= _load().catchError((Object e) {
        _books = null; // allow retry
        throw e;
      });

  /// Gutenberg id → position in the "top 100 last 30 days" list.
  Future<Map<int, int>> popularity() => _rank ??= _loadTop();

  Future<List<CatalogBook>> _load() async {
    final file = File('${(await _dir()).path}/pg_catalog.csv.gz');
    final fresh = await file.exists() &&
        DateTime.now().difference(await file.lastModified()) < _maxAge;
    if (!fresh) {
      try {
        final res = await _http
            .get(Uri.parse(_csvUrl))
            .timeout(const Duration(minutes: 2));
        if (res.statusCode != 200) throw Exception('${res.statusCode}');
        await file.writeAsBytes(res.bodyBytes, flush: true);
      } catch (e) {
        if (!await file.exists()) {
          throw Exception(AppStrings.booksCatalogFailed.trans);
        }
        // Old copy is better than nothing.
      }
    }
    final bytes = await file.readAsBytes();
    return Isolate.run(() =>
        parseCatalog(utf8.decode(gzip.decode(bytes), allowMalformed: true)));
  }

  Future<Map<int, int>> _loadTop() async {
    try {
      final res = await _http
          .get(Uri.parse(_topUrl))
          .timeout(const Duration(seconds: 15));
      if (res.statusCode != 200) return const {};
      final ids = RegExp(r'href="/ebooks/(\d+)"')
          .allMatches(res.body)
          .map((m) => int.parse(m.group(1)!));
      final rank = <int, int>{};
      for (final id in ids) {
        rank.putIfAbsent(id, () => rank.length);
      }
      return rank;
    } catch (_) {
      return const {};
    }
  }

  /// Books in [lang] matching any of [needles] (category) or [query]
  /// (title/author), most popular first.
  Future<List<CatalogBook>> search({
    required String lang,
    List<String> needles = const [],
    List<String> excludes = const [],
    String? query,
  }) async {
    final all = await books();
    final rank = await popularity();
    final words = (query ?? '')
        .toLowerCase()
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .toList();

    final hits = all.where((b) {
      if (!b.langs.contains(lang)) return false;
      if (words.isNotEmpty) {
        final hay = '${b.title} ${b.author ?? ''}'.toLowerCase();
        return words.every(hay.contains);
      }
      if (excludes.any(b.tags.contains)) return false;
      return needles.isEmpty || needles.any(b.tags.contains);
    }).toList();

    // Top-100 first, then older ids (the classics) before newer ones.
    int score(CatalogBook b) => rank[b.id] ?? (1000 + b.id);
    hits.sort((a, b) => score(a).compareTo(score(b)));
    return hits;
  }
}

/// Parses pg_catalog.csv (RFC 4180: quoted fields may hold commas,
/// newlines and "" escapes). Keeps text books only.
List<CatalogBook> parseCatalog(String csv) {
  final out = <CatalogBook>[];
  final row = <String>[];
  final field = StringBuffer();
  var inQuotes = false;
  var header = true;

  void endRow() {
    row.add(field.toString());
    field.clear();
    if (header) {
      header = false;
    } else if (row.length >= 9 && row[1] == 'Text') {
      final id = int.tryParse(row[0]);
      if (id != null) {
        out.add(CatalogBook(
          id: id,
          title: row[3].split('\n').first.trim(),
          author: prettyAuthor(row[5]),
          langs: row[4].split('; '),
          tags: '${row[6]} ${row[8]}'.toLowerCase(),
        ));
      }
    }
    row.clear();
  }

  for (var i = 0; i < csv.length; i++) {
    final ch = csv.codeUnitAt(i);
    if (inQuotes) {
      if (ch == 0x22) {
        if (i + 1 < csv.length && csv.codeUnitAt(i + 1) == 0x22) {
          field.writeCharCode(0x22);
          i++;
        } else {
          inQuotes = false;
        }
      } else {
        field.writeCharCode(ch);
      }
    } else if (ch == 0x22) {
      inQuotes = true;
    } else if (ch == 0x2C) {
      row.add(field.toString());
      field.clear();
    } else if (ch == 0x0A) {
      endRow();
    } else if (ch != 0x0D) {
      field.writeCharCode(ch);
    }
  }
  if (field.isNotEmpty || row.isNotEmpty) endRow();
  return out;
}

/// "Austen, Jane, 1775-1817; Other, A." → "Jane Austen"
String? prettyAuthor(String raw) {
  final first = raw.split('; ').first.trim();
  if (first.isEmpty) return null;
  final parts = first
      .split(', ')
      .where((p) =>
          !RegExp(r'^\d|^-?\d{3,4}\??-').hasMatch(p) && !p.contains('BCE'))
      .toList();
  if (parts.length >= 2) {
    return '${parts[1]} ${parts[0]}'
        .replaceAll(RegExp(r'\s*\[.*?\]'), '')
        .trim();
  }
  return parts.isEmpty
      ? null
      : parts.first.replaceAll(RegExp(r'\s*\[.*?\]'), '').trim();
}
