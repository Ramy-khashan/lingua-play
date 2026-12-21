import 'package:lingua_play/core/funcations/text_utils.dart';

/// One subtitle line.
class Cue {
  const Cue({required this.startMs, required this.endMs, required this.text});

  final int startMs;
  final int endMs;
  final String text;

  Duration get start => Duration(milliseconds: startMs);
  Duration get end => Duration(milliseconds: endMs);

  Map<String, dynamic> toJson() => {'s': startMs, 'e': endMs, 't': text};

  factory Cue.fromJson(Map<String, dynamic> j) => Cue(
        startMs: (j['s'] as num).toInt(),
        endMs: (j['e'] as num).toInt(),
        text: j['t'] as String,
      );
}

enum VideoSource { youtube, local }

class VideoItem {
  const VideoItem({
    required this.id,
    required this.ownerId,
    required this.lang,
    required this.source,
    required this.title,
    this.youtubeId,
    this.localPath,
    this.channel,
    this.thumbnailUrl,
    this.durationSec,
    this.level,
    this.cueCount = 0,
    this.cues = const [],
    this.isShared = true,
    this.createdAt,
  });

  final String id;
  final String ownerId;
  final String lang;
  final VideoSource source;
  final String title;
  final String? youtubeId;
  final String? localPath;
  final String? channel;
  final String? thumbnailUrl;
  final int? durationSec;
  final String? level;
  final int cueCount;
  final List<Cue> cues;
  final bool isShared;
  final DateTime? createdAt;

  factory VideoItem.fromMap(Map<String, dynamic> m) => VideoItem(
        id: m['id'] as String,
        ownerId: m['owner_id'] as String,
        lang: m['lang'] as String? ?? 'en',
        source:
            m['source'] == 'local' ? VideoSource.local : VideoSource.youtube,
        title: m['title'] as String,
        youtubeId: m['youtube_id'] as String?,
        localPath: m['local_path'] as String?,
        channel: m['channel'] as String?,
        thumbnailUrl: m['thumbnail_url'] as String?,
        durationSec: (m['duration_sec'] as num?)?.toInt(),
        level: m['level'] as String?,
        cueCount: (m['cue_count'] as num?)?.toInt() ?? 0,
        cues: _readCues(m),
        isShared: m['is_shared'] as bool? ?? true,
        createdAt: DateTime.tryParse(m['created_at'] as String? ?? ''),
      );

  /// YouTube videos saved before the sentence fix have run-on cues;
  /// re-split them on load. Movie subtitles (.srt) are left as-is.
  static List<Cue> _readCues(Map<String, dynamic> m) {
    final raw = (m['cues'] as List?)
            ?.map((e) => Cue.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList() ??
        const <Cue>[];
    return m['source'] == 'youtube' && raw.isNotEmpty ? mergeCues(raw) : raw;
  }
}

/// Data needed to create a video row.
class VideoDraft {
  VideoDraft({
    required this.lang,
    required this.source,
    required this.title,
    required this.cues,
    this.youtubeId,
    this.localPath,
    this.channel,
    this.thumbnailUrl,
    this.durationSec,
    this.level,
    this.isShared = true,
    this.aiCaptions = false,
  });

  final String lang;
  final VideoSource source;

  /// Subtitles were written by the AI (video had none). Not stored.
  final bool aiCaptions;
  String title;
  final List<Cue> cues;
  final String? youtubeId;
  final String? localPath;
  final String? channel;
  final String? thumbnailUrl;
  final int? durationSec;
  String? level;
  bool isShared;

  Map<String, dynamic> toInsert() => {
        'lang': lang,
        'source': source.name,
        'title': title,
        'youtube_id': youtubeId,
        'local_path': localPath,
        'channel': channel,
        'thumbnail_url': thumbnailUrl,
        'duration_sec': durationSec,
        'level': level,
        'cues': cues.map((c) => c.toJson()).toList(),
        'cue_count': cues.length,
        'is_shared': isShared,
      };
}

class VideoProgress {
  const VideoProgress(
      {required this.videoId,
      required this.positionMs,
      required this.completed,
      this.updatedAt});
  final String videoId;
  final int positionMs;
  final bool completed;
  final DateTime? updatedAt;

  factory VideoProgress.fromMap(Map<String, dynamic> m) => VideoProgress(
        videoId: m['video_id'] as String,
        positionMs: (m['position_ms'] as num?)?.toInt() ?? 0,
        completed: m['completed'] as bool? ?? false,
        updatedAt: DateTime.tryParse(m['updated_at'] as String? ?? ''),
      );
}

/// AI dictionary result for a word in a given sentence.
class WordEntry {
  const WordEntry({
    required this.word,
    required this.lemma,
    this.ipa,
    this.pos,
    this.meaningAr = '',
    this.meaningEn = '',
    this.contextNoteAr,
    this.example,
    this.exampleAr,
    this.synonyms = const [],
    this.cefr,
  });

  final String word;
  final String lemma;

  /// CEFR level at which learners usually meet this word (A1..C2), if known.
  final String? cefr;
  final String? ipa;
  final String? pos;
  final String meaningAr;
  final String meaningEn;
  final String? contextNoteAr;
  final String? example;
  final String? exampleAr;
  final List<String> synonyms;

  factory WordEntry.fromJson(Map<String, dynamic> j) => WordEntry(
        word: (j['word'] ?? '') as String,
        lemma: ((j['lemma'] ?? j['word'] ?? '') as String).toLowerCase(),
        ipa: j['ipa'] as String?,
        pos: j['pos'] as String?,
        meaningAr: (j['meaning_ar'] ?? '') as String,
        meaningEn: (j['meaning_en'] ?? '') as String,
        contextNoteAr: j['context_note_ar'] as String?,
        example: j['example'] as String?,
        exampleAr: j['example_ar'] as String?,
        synonyms:
            (j['synonyms'] as List?)?.map((e) => e.toString()).toList() ?? [],
        cefr: switch ((j['cefr'] as String?)?.trim().toUpperCase()) {
          final c? when RegExp(r'^[ABC][12]$').hasMatch(c) => c,
          _ => null,
        },
      );

  Map<String, dynamic> toJson() => {
        'word': word,
        'cefr': cefr,
        'lemma': lemma,
        'ipa': ipa,
        'pos': pos,
        'meaning_ar': meaningAr,
        'meaning_en': meaningEn,
        'context_note_ar': contextNoteAr,
        'example': example,
        'example_ar': exampleAr,
        'synonyms': synonyms,
      };
}

class SavedWord {
  const SavedWord({
    required this.id,
    required this.lang,
    required this.word,
    required this.lemma,
    this.ipa,
    this.pos,
    this.meaningAr,
    this.meaningEn,
    this.context,
    this.sourceType,
    this.sourceTitle,
    this.ease = 2.5,
    this.intervalDays = 0,
    this.reps = 0,
    this.lapses = 0,
    required this.dueAt,
    this.createdAt,
  });

  final String id;
  final String lang;
  final String word;
  final String lemma;
  final String? ipa;
  final String? pos;
  final String? meaningAr;
  final String? meaningEn;
  final String? context;
  final String? sourceType;
  final String? sourceTitle;
  final double ease;
  final int intervalDays;
  final int reps;
  final int lapses;
  final DateTime dueAt;
  final DateTime? createdAt;

  bool get isDue => !dueAt.isAfter(DateTime.now());
  bool get isMastered => intervalDays >= 21;
  bool get isNew => reps == 0;

  factory SavedWord.fromMap(Map<String, dynamic> m) => SavedWord(
        id: m['id'] as String,
        lang: m['lang'] as String? ?? 'en',
        word: m['word'] as String,
        lemma: m['lemma'] as String,
        ipa: m['ipa'] as String?,
        pos: m['pos'] as String?,
        meaningAr: m['meaning_ar'] as String?,
        meaningEn: m['meaning_en'] as String?,
        context: m['context'] as String?,
        sourceType: m['source_type'] as String?,
        sourceTitle: m['source_title'] as String?,
        ease: (m['ease'] as num?)?.toDouble() ?? 2.5,
        intervalDays: (m['interval_days'] as num?)?.toInt() ?? 0,
        reps: (m['reps'] as num?)?.toInt() ?? 0,
        lapses: (m['lapses'] as num?)?.toInt() ?? 0,
        dueAt: DateTime.tryParse(m['due_at'] as String? ?? '')?.toLocal() ??
            DateTime.now(),
        createdAt: DateTime.tryParse(m['created_at'] as String? ?? ''),
      );
}

class BookMeta {
  const BookMeta({
    required this.key,
    required this.title,
    required this.lang,
    this.author,
    this.textUrl,
    this.coverUrl,
    this.downloadCount = 0,
    this.subjects = const [],
  });

  /// 'gutenberg:1234' or 'local:<hash>'
  final String key;
  final String title;
  final String lang;
  final String? author;
  final String? textUrl;
  final String? coverUrl;
  final int downloadCount;
  final List<String> subjects;

  bool get isLocal => key.startsWith('local:');
}

class BookProgress {
  const BookProgress({
    required this.bookKey,
    required this.title,
    required this.lang,
    this.author,
    this.coverUrl,
    this.sourceUrl,
    this.paragraph = 0,
    this.total = 0,
    this.updatedAt,
  });

  final String bookKey;
  final String title;
  final String lang;
  final String? author;
  final String? coverUrl;
  final String? sourceUrl;
  final int paragraph;
  final int total;
  final DateTime? updatedAt;

  double get percent => total == 0 ? 0 : (paragraph + 1) / total;

  BookMeta toMeta() => BookMeta(
        key: bookKey,
        title: title,
        lang: lang,
        author: author,
        coverUrl: coverUrl,
        textUrl: sourceUrl,
      );

  factory BookProgress.fromMap(Map<String, dynamic> m) => BookProgress(
        bookKey: m['book_key'] as String,
        title: m['title'] as String,
        lang: m['lang'] as String? ?? 'en',
        author: m['author'] as String?,
        coverUrl: m['cover_url'] as String?,
        sourceUrl: m['source_url'] as String?,
        paragraph: (m['paragraph'] as num?)?.toInt() ?? 0,
        total: (m['total'] as num?)?.toInt() ?? 0,
        updatedAt: DateTime.tryParse(m['updated_at'] as String? ?? ''),
      );
}

class DayActivity {
  const DayActivity({
    required this.day,
    this.xp = 0,
    this.minutes = 0,
    this.wordsAdded = 0,
    this.reviews = 0,
  });

  final DateTime day;
  final int xp;
  final int minutes;
  final int wordsAdded;
  final int reviews;

  factory DayActivity.fromMap(Map<String, dynamic> m) => DayActivity(
        day: DateTime.parse(m['day'] as String),
        xp: (m['xp'] as num?)?.toInt() ?? 0,
        minutes: (m['minutes'] as num?)?.toInt() ?? 0,
        wordsAdded: (m['words_added'] as num?)?.toInt() ?? 0,
        reviews: (m['reviews'] as num?)?.toInt() ?? 0,
      );
}

class LeaderRow {
  const LeaderRow({required this.userId, required this.name, required this.xp});
  final String userId;
  final String name;
  final int xp;
}

/// The user's current CEFR level.
class LevelInfo {
  const LevelInfo({required this.level, required this.score, this.updatedAt});
  final String level;
  final double score; // 0..6
  final DateTime? updatedAt;
}

/// One saved test (placement / weekly / practice).
class TestRecord {
  const TestRecord({
    required this.id,
    required this.kind,
    required this.createdAt,
    this.skill,
    this.style,
    this.level,
    this.score,
    this.details = const {},
  });

  final String id;
  final String kind;
  final String? skill;
  final String? style;
  final String? level;
  final double? score;
  final Map<String, dynamic> details;
  final DateTime createdAt;

  factory TestRecord.fromMap(Map<String, dynamic> m) => TestRecord(
        id: m['id'] as String,
        kind: m['kind'] as String,
        skill: m['skill'] as String?,
        style: m['style'] as String?,
        level: m['level'] as String?,
        score: (m['score'] as num?)?.toDouble(),
        details: Map<String, dynamic>.from((m['details'] as Map?) ?? const {}),
        createdAt: DateTime.parse(m['created_at'] as String).toLocal(),
      );
}

/// A shared question-bank row.
class BankRow {
  const BankRow(
      {required this.id,
      required this.level,
      required this.style,
      required this.data});
  final String id;
  final String level;
  final String style;
  final Map<String, dynamic> data;
}
