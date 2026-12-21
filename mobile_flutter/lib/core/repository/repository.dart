import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:lingua_play/core/funcations/text_utils.dart';
import 'package:lingua_play/core/funcations/srs.dart';
import 'package:lingua_play/core/repository/models/models.dart';

/// All Supabase reads/writes live here.
class Repository {
  Repository(this._db);
  final SupabaseClient _db;

  String get userId => _db.auth.currentUser!.id;

  // ---------------- Profile ----------------
  Future<String> myName() async {
    final row = await _db
        .from('profiles')
        .select('display_name')
        .eq('id', userId)
        .maybeSingle();
    return (row?['display_name'] as String?) ?? 'Learner';
  }

  Future<void> updateName(String name) =>
      _db.from('profiles').update({'display_name': name}).eq('id', userId);

  // ---------------- Level ----------------
  /// The user's CEFR level in [lang], or null before its placement test.
  Future<LevelInfo?> myLevel(String lang) async {
    final row = await _db
        .from('profiles')
        .select('levels, cefr_level, level_score, level_updated_at')
        .eq('id', userId)
        .maybeSingle();
    if (row == null) return null;
    final levels =
        Map<String, dynamic>.from((row['levels'] as Map?) ?? const {});
    final mine = levels[lang];
    if (mine is Map && mine['level'] is String) {
      return LevelInfo(
        level: mine['level'] as String,
        score: (mine['score'] as num?)?.toDouble() ?? 0,
        updatedAt: DateTime.tryParse('${mine['at'] ?? ''}'),
      );
    }
    // Older single-level column (English only).
    final level = row['cefr_level'] as String?;
    if (lang != 'en' || level == null) return null;
    return LevelInfo(
      level: level,
      score: (row['level_score'] as num?)?.toDouble() ?? 0,
      updatedAt: DateTime.tryParse(row['level_updated_at'] as String? ?? ''),
    );
  }

  Future<void> saveLevel(String lang, String level, double score) async {
    final row = await _db
        .from('profiles')
        .select('levels')
        .eq('id', userId)
        .maybeSingle();
    final levels =
        Map<String, dynamic>.from((row?['levels'] as Map?) ?? const {});
    final now = DateTime.now().toUtc().toIso8601String();
    levels[lang] = {'level': level, 'score': score, 'at': now};
    await _db.from('profiles').update({
      'levels': levels,
      if (lang == 'en') ...{
        'cefr_level': level,
        'level_score': score,
        'level_updated_at': now
      },
    }).eq('id', userId);
  }

  // ---------------- Tests ----------------
  Future<void> saveTestResult({
    required String lang,
    required String kind,
    String? skill,
    String? style,
    String? level,
    double? score,
    Map<String, dynamic> details = const {},
  }) =>
      _db.from('test_results').insert({
        'lang': lang,
        'kind': kind,
        'skill': skill,
        'style': style,
        'level': level,
        'score': score,
        'details': details,
      });

  Future<List<TestRecord>> testHistory(String lang,
      {List<String>? kinds, int limit = 60}) async {
    var q = _db
        .from('test_results')
        .select()
        .eq('user_id', userId)
        .eq('lang', lang);
    if (kinds != null) q = q.inFilter('kind', kinds);
    final rows = await q.order('created_at', ascending: false).limit(limit);
    return rows.map(TestRecord.fromMap).toList();
  }

  // ---------------- Question bank (shared) ----------------
  Future<List<BankRow>> bankItems({
    required String lang,
    required String skill,
    required String level,
    String style = 'general',
    int limit = 60,
  }) async {
    final rows = await _db
        .from('question_bank')
        .select('id, level, style, data')
        .eq('lang', lang)
        .eq('skill', skill)
        .eq('level', level)
        .eq('style', style)
        .order('created_at', ascending: false)
        .limit(limit);
    return rows
        .map((r) => BankRow(
              id: r['id'] as String,
              level: r['level'] as String,
              style: r['style'] as String,
              data: Map<String, dynamic>.from(r['data'] as Map),
            ))
        .toList();
  }

  Future<List<String>> addBankItems({
    required String lang,
    required String skill,
    required String level,
    required String style,
    required List<Map<String, dynamic>> items,
  }) async {
    if (items.isEmpty) return const [];
    final rows = await _db.from('question_bank').insert([
      for (final d in items)
        {
          'lang': lang,
          'skill': skill,
          'level': level,
          'style': style,
          'data': d
        }
    ]).select('id');
    return rows.map((r) => r['id'] as String).toList();
  }

  // ---------------- Videos ----------------
  static const _videoListCols =
      'id,owner_id,lang,source,youtube_id,local_path,title,channel,thumbnail_url,duration_sec,level,cue_count,is_shared,created_at';

  Future<List<VideoItem>> listVideos(String lang) async {
    final rows = await _db
        .from('videos')
        .select(_videoListCols)
        .eq('lang', lang)
        .order('created_at', ascending: false);
    return rows.map(VideoItem.fromMap).toList();
  }

  Future<VideoItem> getVideo(String id) async {
    final row = await _db.from('videos').select().eq('id', id).single();
    return VideoItem.fromMap(row);
  }

  Future<VideoItem> addVideo(VideoDraft d) async {
    final row = await _db.from('videos').insert(d.toInsert()).select().single();
    return VideoItem.fromMap(row);
  }

  Future<void> deleteVideo(String id) =>
      _db.from('videos').delete().eq('id', id);

  Future<Map<String, VideoProgress>> videoProgress() async {
    final rows = await _db
        .from('video_progress')
        .select()
        .eq('user_id', userId)
        .order('updated_at', ascending: false);
    return {
      for (final r in rows) r['video_id'] as String: VideoProgress.fromMap(r),
    };
  }

  Future<void> saveVideoProgress(String videoId, int positionMs,
          {bool completed = false}) =>
      _db.from('video_progress').upsert({
        'user_id': userId,
        'video_id': videoId,
        'position_ms': positionMs,
        'completed': completed,
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      }, onConflict: 'user_id,video_id');

  // ---------------- Words ----------------
  Future<List<SavedWord>> listWords(String lang) async {
    final rows = await _db
        .from('words')
        .select()
        .eq('lang', lang)
        .order('created_at', ascending: false);
    return rows.map(SavedWord.fromMap).toList();
  }

  Future<List<SavedWord>> dueWords(String lang, {int limit = 40}) async {
    final rows = await _db
        .from('words')
        .select()
        .eq('lang', lang)
        .lte('due_at', DateTime.now().toUtc().toIso8601String())
        .order('due_at')
        .limit(limit);
    return rows.map(SavedWord.fromMap).toList();
  }

  /// Returns false if the word was already saved.
  Future<bool> saveWord({
    required String lang,
    required WordEntry entry,
    required String context,
    required String sourceType,
    String? sourceTitle,
  }) async {
    final lemma = entry.lemma.isEmpty ? normalizeWord(entry.word) : entry.lemma;
    final existing = await _db
        .from('words')
        .select('id')
        .eq('lang', lang)
        .eq('lemma', lemma)
        .maybeSingle();
    if (existing != null) return false;
    await _db.from('words').insert({
      'lang': lang,
      'word': entry.word,
      'lemma': lemma,
      'ipa': entry.ipa,
      'pos': entry.pos,
      'meaning_ar': entry.meaningAr,
      'meaning_en': entry.meaningEn,
      'context': context,
      'source_type': sourceType,
      'source_title': sourceTitle,
    });
    return true;
  }

  Future<bool> isSaved(String lang, String lemma) async {
    final row = await _db
        .from('words')
        .select('id')
        .eq('lang', lang)
        .eq('lemma', lemma)
        .maybeSingle();
    return row != null;
  }

  Future<void> updateSrs(String wordId, SrsState s) =>
      _db.from('words').update({
        'ease': s.ease,
        'interval_days': s.intervalDays,
        'reps': s.reps,
        'lapses': s.lapses,
        'due_at': s.dueAt.toUtc().toIso8601String(),
      }).eq('id', wordId);

  Future<void> deleteWord(String id) => _db.from('words').delete().eq('id', id);

  // ---------------- Dictionary cache ----------------
  Future<Map<String, dynamic>?> cachedEntry(String lang, String key) async {
    final row = await _db
        .from('dictionary_cache')
        .select('data')
        .eq('lang', lang)
        .eq('key', key)
        .maybeSingle();
    final data = row?['data'];
    return data == null ? null : Map<String, dynamic>.from(data as Map);
  }

  Future<void> cacheEntry(String lang, String key, Map<String, dynamic> data) =>
      _db.from('dictionary_cache').upsert(
        {'lang': lang, 'key': key, 'data': data},
        onConflict: 'lang,key',
        ignoreDuplicates: true,
      );

  // ---------------- Books ----------------
  Future<List<BookProgress>> bookProgress(String lang) async {
    final rows = await _db
        .from('book_progress')
        .select()
        .eq('lang', lang)
        .order('updated_at', ascending: false);
    return rows.map(BookProgress.fromMap).toList();
  }

  Future<BookProgress?> getBookProgress(String bookKey) async {
    final row = await _db
        .from('book_progress')
        .select()
        .eq('user_id', userId)
        .eq('book_key', bookKey)
        .maybeSingle();
    return row == null ? null : BookProgress.fromMap(row);
  }

  Future<void> saveBookProgress(BookMeta b, int paragraph, int total) =>
      _db.from('book_progress').upsert({
        'user_id': userId,
        'book_key': b.key,
        'lang': b.lang,
        'title': b.title,
        'author': b.author,
        'cover_url': b.coverUrl,
        'source_url': b.textUrl,
        'paragraph': paragraph,
        'total': total,
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      }, onConflict: 'user_id,book_key');

  Future<void> deleteBookProgress(String bookKey) => _db
      .from('book_progress')
      .delete()
      .eq('user_id', userId)
      .eq('book_key', bookKey);

  // ---------------- Activity ----------------
  Future<void> addActivity(
      {int xp = 0, int minutes = 0, int words = 0, int reviews = 0}) async {
    if (xp == 0 && minutes == 0 && words == 0 && reviews == 0) return;
    await _db.rpc('add_activity', params: {
      'p_day': dayKey(DateTime.now()),
      'p_xp': xp,
      'p_minutes': minutes,
      'p_words': words,
      'p_reviews': reviews,
    });
  }

  Future<List<DayActivity>> activity({int days = 120}) async {
    final since = DateTime.now().subtract(Duration(days: days));
    final rows = await _db
        .from('daily_activity')
        .select()
        .eq('user_id', userId)
        .gte('day', dayKey(since))
        .order('day');
    return rows.map(DayActivity.fromMap).toList();
  }

  Future<List<LeaderRow>> leaderboard() async {
    final since = DateTime.now().subtract(const Duration(days: 6));
    final rows = await _db
        .rpc('get_leaderboard', params: {'p_since': dayKey(since)}) as List;
    return rows
        .map((r) => LeaderRow(
              userId: r['user_id'] as String,
              name: r['display_name'] as String,
              xp: (r['xp'] as num).toInt(),
            ))
        .toList();
  }
}
