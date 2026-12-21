import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:lingua_play/core/constants/app_strings.dart';
import 'package:lingua_play/core/funcations/translation.dart';

import 'package:lingua_play/core/constants/app_icons.dart';
import 'package:lingua_play/core/constants/languages.dart';
import 'package:lingua_play/core/funcations/text_utils.dart';
import 'package:lingua_play/core/repository/models/models.dart';
import 'package:lingua_play/core/repository/gutenberg_catalog.dart';

class BookCategory {
  const BookCategory(this.id, this.icon,
      {this.topic,
      this.search,
      this.needles = const [],
      this.excludes = const []});
  final String id;
  final IconData icon;

  /// Translation key of the category's name.
  String get labelKey => 'book_cat_$id';
  final String? topic;
  final String? search;

  /// Lowercase bits of Gutenberg subjects/bookshelves (offline catalog).
  final List<String> needles;

  /// Skip books whose tags contain any of these (e.g. novels in "business").
  final List<String> excludes;
}

/// Free public-domain books from Project Gutenberg (via gutendex.com).
const _nonFiction = [
  'fiction',
  'category: novels',
  'juvenile',
  'drama',
  'category: plays'
];

const bookCategories = <BookCategory>[
  BookCategory('popular', AppIcons.fire),
  BookCategory('business', AppIcons.briefcase,
      topic: 'business',
      needles: ['business/management', 'business', 'commerce'],
      excludes: _nonFiction),
  BookCategory('success', AppIcons.trendUp,
      topic: 'success',
      needles: ['success', 'self-culture', 'conduct of life'],
      excludes: _nonFiction),
  BookCategory('economics', AppIcons.coins,
      topic: 'economics',
      needles: ['economics', 'money', 'finance', 'wealth'],
      excludes: _nonFiction),
  BookCategory('management', AppIcons.megaphone,
      topic: 'advertising',
      needles: ['advertising', 'salesmanship', 'marketing', 'management'],
      excludes: _nonFiction),
  BookCategory('short', AppIcons.scroll,
      topic: 'short stories', needles: ['category: short stories']),
  BookCategory('fiction', AppIcons.books,
      topic: 'fiction',
      needles: ['category: novels', 'category: classics of literature']),
  BookCategory('adventure', AppIcons.compass,
      topic: 'adventure', needles: ['category: adventure']),
  BookCategory('scifi', AppIcons.rocket,
      topic: 'science fiction',
      needles: ['category: science-fiction & fantasy']),
  BookCategory('easy', AppIcons.baby,
      topic: 'children', needles: ['category: children & young adult reading']),
  BookCategory('history', AppIcons.clock,
      topic: 'biography', needles: ['category: biographies']),
  BookCategory('poetry', AppIcons.quotes,
      topic: 'poetry', needles: ['category: poetry', 'poetry']),
  BookCategory('philosophy', AppIcons.brain,
      topic: 'philosophy',
      needles: ['philosophy', 'category: philosophy & ethics']),
  BookCategory('plays', AppIcons.maskHappy,
      topic: 'drama', needles: ['drama', 'category: plays']),
];

class BookPage {
  const BookPage(this.books, this.hasMore);
  final List<BookMeta> books;
  final bool hasMore;
}

class BooksService {
  BooksService({http.Client? client}) : _http = client ?? http.Client() {
    _catalog = GutenbergCatalog(_http, _booksDir);
  }
  final http.Client _http;
  late final GutenbergCatalog _catalog;

  /// gutendex.com is a free community API that goes down now and then.
  /// After a failure we skip it for a while and use the official catalog.
  DateTime? _gutendexDownUntil;

  static const _pageSize = 32;

  /// Books for a [category] or a free-text [query].
  Future<BookPage> search({
    required LearningLanguage lang,
    BookCategory? category,
    String? query,
    int page = 1,
  }) async {
    final down = _gutendexDownUntil;
    if (down == null || DateTime.now().isAfter(down)) {
      try {
        return await _gutendex(
            lang, category?.topic, query ?? category?.search, page);
      } catch (_) {
        _gutendexDownUntil = DateTime.now().add(const Duration(minutes: 15));
      }
    }
    return _fromCatalog(lang, category, query, page);
  }

  Future<BookPage> _fromCatalog(LearningLanguage lang, BookCategory? category,
      String? query, int page) async {
    final hits = await _catalog.search(
      lang: lang.code,
      needles: category?.needles ?? const [],
      excludes: category?.excludes ?? const [],
      query: query,
    );
    final start = (page - 1) * _pageSize;
    final slice = hits.skip(start).take(_pageSize).map((b) => BookMeta(
          key: 'gutenberg:${b.id}',
          title: b.title,
          lang: lang.code,
          author: b.author,
          textUrl: b.textUrl,
          coverUrl: b.coverUrl,
        ));
    return BookPage(slice.toList(), hits.length > start + _pageSize);
  }

  Future<BookPage> _gutendex(
      LearningLanguage lang, String? topic, String? query, int page) async {
    final uri = Uri.https('gutendex.com', '/books/', {
      'languages': lang.code,
      'mime_type': 'text/plain',
      if (topic != null && topic.isNotEmpty) 'topic': topic,
      if (query != null && query.isNotEmpty) 'search': query,
      'page': '$page',
    });
    final res = await _http.get(uri).timeout(const Duration(seconds: 10));
    if (res.statusCode != 200) {
      throw Exception(
          AppStrings.booksLoadFailed.transNamed({'code': '${res.statusCode}'}));
    }
    final body = jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
    final results = (body['results'] as List).cast<Map<String, dynamic>>();
    final books = <BookMeta>[];
    for (final r in results) {
      final formats = Map<String, dynamic>.from(r['formats'] as Map);
      final textUrl = _pickText(formats);
      if (textUrl == null) continue;
      final authors = (r['authors'] as List?) ?? [];
      books.add(BookMeta(
        key: 'gutenberg:${r['id']}',
        title: (r['title'] as String).split(r'$').first.trim(),
        lang: lang.code,
        author: authors.isEmpty
            ? null
            : _prettyAuthor(authors.first['name'] as String?),
        textUrl: textUrl,
        coverUrl: formats['image/jpeg'] as String?,
        downloadCount: (r['download_count'] as num?)?.toInt() ?? 0,
        subjects:
            ((r['subjects'] as List?) ?? []).map((e) => e.toString()).toList(),
      ));
    }
    return BookPage(books, body['next'] != null);
  }

  String? _pickText(Map<String, dynamic> formats) {
    String? fallback;
    for (final e in formats.entries) {
      final url = e.value as String;
      if (!e.key.startsWith('text/plain') || url.endsWith('.zip')) continue;
      if (e.key.contains('utf-8')) return url;
      fallback ??= url;
    }
    return fallback;
  }

  String? _prettyAuthor(String? name) {
    if (name == null) return null;
    final parts = name.split(', ');
    return parts.length == 2 ? '${parts[1]} ${parts[0]}' : name;
  }

  Future<Directory> _booksDir() async {
    final dir =
        Directory('${(await getApplicationDocumentsDirectory()).path}/books');
    if (!await dir.exists()) await dir.create(recursive: true);
    return dir;
  }

  String _fileName(String key) => '${key.replaceAll(':', '_')}.txt';

  /// Returns the book's paragraphs, downloading & caching on first open.
  Future<List<String>> loadParagraphs(BookMeta book) async {
    final file = File('${(await _booksDir()).path}/${_fileName(book.key)}');
    if (await file.exists()) {
      final text = await file.readAsString();
      return book.isLocal ? splitParagraphs(text) : gutenbergParagraphs(text);
    }
    if (book.textUrl == null) throw Exception(AppStrings.bookNotOnDevice.trans);
    final res = await _http
        .get(Uri.parse(book.textUrl!))
        .timeout(const Duration(seconds: 60));
    if (res.statusCode != 200) {
      throw Exception(AppStrings.bookDownloadFailed
          .transNamed({'code': '${res.statusCode}'}));
    }
    final text = utf8.decode(res.bodyBytes, allowMalformed: true);
    await file.writeAsString(text);
    return gutenbergParagraphs(text);
  }

  /// Imports a .txt book the user already has on the phone.
  Future<BookMeta> importTxt(String path, LearningLanguage lang) async {
    final src = File(path);
    final bytes = await src.readAsBytes();
    final text = utf8.decode(bytes, allowMalformed: true);
    final key =
        'local:${stableHash(text.length > 5000 ? text.substring(0, 5000) : text)}';
    final dest = File('${(await _booksDir()).path}/${_fileName(key)}');
    await dest.writeAsString(text);
    final title = path
        .split(Platform.pathSeparator)
        .last
        .replaceAll(RegExp(r'\.txt$', caseSensitive: false), '');
    return BookMeta(key: key, title: title, lang: lang.code);
  }

  Future<void> deleteLocalCopy(String key) async {
    final f = File('${(await _booksDir()).path}/${_fileName(key)}');
    if (await f.exists()) await f.delete();
  }
}
