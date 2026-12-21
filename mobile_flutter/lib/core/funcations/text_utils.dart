import 'package:lingua_play/core/repository/models/models.dart';

/// Latin letters incl. accents (ready for Spanish/German) + inner apostrophes.
final RegExp wordRegex =
    RegExp(r"[A-Za-zÀ-ÖØ-öø-ÿ]+(?:['’][A-Za-zÀ-ÖØ-öø-ÿ]+)*");

class TextToken {
  const TextToken(this.text, this.isWord);
  final String text;
  final bool isWord;
}

/// Splits text into words and the stuff between them, keeping everything.
List<TextToken> tokenize(String text) {
  final tokens = <TextToken>[];
  var last = 0;
  for (final m in wordRegex.allMatches(text)) {
    if (m.start > last) {
      tokens.add(TextToken(text.substring(last, m.start), false));
    }
    tokens.add(TextToken(m.group(0)!, true));
    last = m.end;
  }
  if (last < text.length) tokens.add(TextToken(text.substring(last), false));
  return tokens;
}

String normalizeWord(String w) =>
    w.toLowerCase().replaceAll('’', "'").replaceAll(RegExp(r"^'+|'+$"), '');

List<String> wordsOf(String text) =>
    wordRegex.allMatches(text).map((m) => normalizeWord(m.group(0)!)).toList();

/// For each word of [target], whether it appears (in order) in [attempt].
/// Uses LCS so word order matters but small mistakes don't ruin everything.
List<bool> matchWords(String target, String attempt) {
  final a = wordsOf(target);
  final b = wordsOf(attempt);
  final dp = List.generate(a.length + 1, (_) => List.filled(b.length + 1, 0));
  for (var i = a.length - 1; i >= 0; i--) {
    for (var j = b.length - 1; j >= 0; j--) {
      dp[i][j] = a[i] == b[j]
          ? dp[i + 1][j + 1] + 1
          : (dp[i + 1][j] > dp[i][j + 1] ? dp[i + 1][j] : dp[i][j + 1]);
    }
  }
  final matched = List.filled(a.length, false);
  var i = 0, j = 0;
  while (i < a.length && j < b.length) {
    if (a[i] == b[j]) {
      matched[i] = true;
      i++;
      j++;
    } else if (dp[i + 1][j] >= dp[i][j + 1]) {
      i++;
    } else {
      j++;
    }
  }
  return matched;
}

/// Pronunciation feedback for one word of a shadowing target.
enum WordMark { good, close, missed }

/// Per word of [target]: said right, said nearly right (a different but
/// similar word, e.g. a wrong accent or ending), or missed.
List<WordMark> wordFeedback(String target, String attempt) {
  final a = wordsOf(target);
  final b = wordsOf(attempt);
  final matched = matchWords(target, attempt);
  // Attempt words the exact match already used.
  final used = List.filled(b.length, false);
  var j = 0;
  for (var i = 0; i < a.length; i++) {
    if (!matched[i]) continue;
    while (j < b.length && b[j] != a[i]) {
      j++;
    }
    if (j < b.length) used[j++] = true;
  }
  return [
    for (var i = 0; i < a.length; i++)
      if (matched[i])
        WordMark.good
      else if (_closest(a[i], b, used) case final k?)
        (() {
          used[k] = true;
          return WordMark.close;
        })()
      else
        WordMark.missed,
  ];
}

int? _closest(String w, List<String> words, List<bool> used) {
  int? best;
  var bestScore = 0.6; // at least 60% alike
  for (var k = 0; k < words.length; k++) {
    if (used[k]) continue;
    final s = _likeness(_fold(w), _fold(words[k]));
    if (s >= bestScore) {
      bestScore = s;
      best = k;
    }
  }
  return best;
}

String _fold(String w) => w
    .replaceAll(RegExp('[àâä]'), 'a')
    .replaceAll(RegExp('[éèêë]'), 'e')
    .replaceAll(RegExp('[îï]'), 'i')
    .replaceAll(RegExp('[ôö]'), 'o')
    .replaceAll(RegExp('[ùûü]'), 'u')
    .replaceAll('ç', 'c')
    .replaceAll('ñ', 'n')
    .replaceAll('ß', 'ss')
    .replaceAll(RegExp(r"[-']"), '');

/// 1 - normalised Levenshtein distance.
double _likeness(String x, String y) {
  if (x == y) return 1;
  if (x.isEmpty || y.isEmpty) return 0;
  var prev = List<int>.generate(y.length + 1, (i) => i);
  for (var i = 1; i <= x.length; i++) {
    final cur = List<int>.filled(y.length + 1, 0)..[0] = i;
    for (var k = 1; k <= y.length; k++) {
      final cost = x[i - 1] == y[k - 1] ? 0 : 1;
      cur[k] = [prev[k] + 1, cur[k - 1] + 1, prev[k - 1] + cost]
          .reduce((p, q) => p < q ? p : q);
    }
    prev = cur;
  }
  final longest = x.length > y.length ? x.length : y.length;
  return 1 - prev[y.length] / longest;
}

/// 0..1 score of how much of [target] was said/typed correctly.
double similarityScore(String target, String attempt) {
  final m = matchWords(target, attempt);
  if (m.isEmpty) return 0;
  final hits = m.where((x) => x).length;
  final extraRaw = wordsOf(attempt).length - hits;
  final extra = extraRaw < 0 ? 0 : extraRaw;
  final score = hits / (m.length + extra * 0.5);
  return score.clamp(0.0, 1.0).toDouble();
}

String _stripTags(String s) => s
    .replaceAll(RegExp(r'<[^>]*>'), '')
    .replaceAll(RegExp(r'\{[^}]*\}'), '')
    .replaceAll('&amp;', '&')
    .replaceAll('&#39;', "'")
    .replaceAll('&quot;', '"')
    .replaceAll('&lt;', '<')
    .replaceAll('&gt;', '>')
    .replaceAll(RegExp(r'\s+'), ' ')
    .trim();

String cleanCaption(String s) => _stripTags(s.replaceAll('\n', ' '));

int? _parseTimestamp(String raw) {
  final s = raw.trim().replaceAll(',', '.');
  final m =
      RegExp(r'^(?:(\d+):)?(\d{1,2}):(\d{2})(?:\.(\d{1,3}))?').firstMatch(s);
  if (m == null) return null;
  final h = int.tryParse(m.group(1) ?? '0') ?? 0;
  final min = int.parse(m.group(2)!);
  final sec = int.parse(m.group(3)!);
  final msStr = (m.group(4) ?? '0').padRight(3, '0');
  return ((h * 60 + min) * 60 + sec) * 1000 + int.parse(msStr);
}

/// Parses .srt and .vtt subtitle files.
List<Cue> parseSubtitles(String content) {
  final lines =
      content.replaceAll('\r\n', '\n').replaceAll('\r', '\n').split('\n');
  final cues = <Cue>[];
  var i = 0;
  while (i < lines.length) {
    final line = lines[i];
    if (line.contains('-->')) {
      final parts = line.split('-->');
      final start = _parseTimestamp(parts[0]);
      final end = _parseTimestamp(parts[1].trim().split(' ').first);
      i++;
      final buf = <String>[];
      while (i < lines.length && lines[i].trim().isNotEmpty) {
        buf.add(lines[i]);
        i++;
      }
      final text = cleanCaption(buf.join(' '));
      if (start != null && end != null && text.isNotEmpty) {
        cues.add(Cue(startMs: start, endMs: end, text: text));
      }
    } else {
      i++;
    }
  }
  cues.sort((a, b) => a.startMs.compareTo(b.startMs));
  return _dedupe(cues);
}

List<Cue> _dedupe(List<Cue> cues) {
  final out = <Cue>[];
  for (final c in cues) {
    if (out.isNotEmpty && out.last.text == c.text) {
      final prev = out.removeLast();
      out.add(Cue(startMs: prev.startMs, endMs: c.endMs, text: prev.text));
    } else {
      out.add(c);
    }
  }
  return out;
}

/// Captions (YouTube auto-captions especially) arrive as fragments that
/// cut sentences in half. Rebuild clean, sentence-sized cues:
/// every word gets an estimated time (fragment time split by word), then
/// words are regrouped at sentence ends, long pauses, or a size limit.
List<Cue> mergeCues(List<Cue> input) {
  final words = <_TimedWord>[];
  for (final c in _dedupe(input)) {
    final parts =
        c.text.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
    if (parts.isEmpty) continue;
    final per = (c.endMs - c.startMs) / parts.length;
    for (var i = 0; i < parts.length; i++) {
      final s = (c.startMs + per * i).round();
      words.add(_TimedWord(parts[i], s, (s + per).round(),
          lastInFragment: i == parts.length - 1));
    }
  }

  final out = <Cue>[];
  var cur = <_TimedWord>[];
  void flush() {
    if (cur.isEmpty) return;
    out.add(Cue(
      startMs: cur.first.startMs,
      endMs: cur.last.endMs,
      text: cur.map((w) => w.text).join(' '),
    ));
    cur = [];
  }

  for (var i = 0; i < words.length; i++) {
    final w = words[i];
    final next = i + 1 < words.length ? words[i + 1] : null;
    final gapAfter = next == null ? 0 : next.startMs - w.endMs;
    if (cur.isNotEmpty && w.startMs - cur.last.endMs > 1500) flush();
    cur.add(w);

    final n = cur.length;
    final dur = w.endMs - cur.first.startMs;
    final sentenceEnd = _endsSentence(w.text);
    if (next == null) break;
    if (gapAfter > 1500) {
      flush();
    } else if (sentenceEnd && (n >= 5 || dur >= 2000 || gapAfter > 400)) {
      flush(); // tiny sentences ("Hello.") ride along with the next one
    } else if (n >= 12 && w.lastInFragment && gapAfter > 400) {
      flush(); // no punctuation, but the speaker paused
    } else if (n >= 14 && RegExp(r'[,;:]$').hasMatch(w.text)) {
      flush(); // long sentence → break at a comma
    } else if (n >= 22 || dur > 9000) {
      flush();
    }
  }
  flush();

  // Fix overlaps so binary search works.
  for (var k = 0; k < out.length - 1; k++) {
    if (out[k].endMs > out[k + 1].startMs) {
      out[k] = Cue(
          startMs: out[k].startMs,
          endMs: out[k + 1].startMs,
          text: out[k].text);
    }
  }
  return out;
}

class _TimedWord {
  const _TimedWord(this.text, this.startMs, this.endMs,
      {required this.lastInFragment});
  final String text;
  final int startMs;
  final int endMs;
  final bool lastInFragment;
}

const _abbreviations = {
  'mr.',
  'mrs.',
  'ms.',
  'dr.',
  'st.',
  'vs.',
  'etc.',
  'e.g.',
  'i.e.',
  'jr.',
  'sr.',
  'prof.',
  'no.',
  'sra.',
  'dra.',
  'z.b.',
  'bzw.',
  'usw.',
};

bool _endsSentence(String word) {
  if (!RegExp(r'[.!?…]["”’)\]]*$').hasMatch(word)) return false;
  final lower = word.toLowerCase();
  if (_abbreviations.contains(lower)) return false;
  // Initials like "J." or "U.S."
  if (RegExp(r'^([A-Za-z]\.)+$').hasMatch(word)) return false;
  return true;
}

/// Index of the cue playing at [ms], or the last cue that started before it.
int cueIndexAt(List<Cue> cues, int ms) {
  if (cues.isEmpty) return -1;
  var lo = 0, hi = cues.length - 1, ans = -1;
  while (lo <= hi) {
    final mid = (lo + hi) >> 1;
    if (cues[mid].startMs <= ms) {
      ans = mid;
      lo = mid + 1;
    } else {
      hi = mid - 1;
    }
  }
  return ans;
}

/// Strips Project Gutenberg header/footer and returns clean paragraphs.
List<String> gutenbergParagraphs(String raw) {
  var text = raw.replaceAll('\r\n', '\n').replaceAll('\r', '\n');
  final start = RegExp(
          r'\*\*\*\s*START OF (THE|THIS) PROJECT GUTENBERG[^\n]*\n',
          caseSensitive: false)
      .firstMatch(text);
  if (start != null) text = text.substring(start.end);
  final end = RegExp(r'\*\*\*\s*END OF (THE|THIS) PROJECT GUTENBERG',
          caseSensitive: false)
      .firstMatch(text);
  if (end != null) text = text.substring(0, end.start);
  return splitParagraphs(text);
}

List<String> splitParagraphs(String text) => text
    .replaceAll('\r\n', '\n')
    .split(RegExp(r'\n\s*\n'))
    .map((p) => p
        .replaceAll(RegExp(r'\s*\n\s*'), ' ')
        .replaceAll('_', '')
        // Page markers some Gutenberg texts carry, e.g. "<p 8>" / "[Pg 12]".
        .replaceAll(
            RegExp(r'\s*(<p\s*\d+>|\[\s*Pg\s*\d+\s*\])', caseSensitive: false),
            '')
        .trim())
    .where((p) => p.isNotEmpty)
    .toList();

/// Stable 32-bit FNV-1a hash (String.hashCode is not stable across runs).
String stableHash(String s) {
  var h = 0x811c9dc5;
  for (final c in s.codeUnits) {
    h ^= c;
    h = (h * 0x01000193) & 0xffffffff;
  }
  return h.toRadixString(16);
}

String formatDuration(Duration d) {
  final h = d.inHours;
  final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
  final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
  return h > 0 ? '$h:$m:$s' : '$m:$s';
}

String dayKey(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

/// A caption line as something to say out loud: drops speaker markers
/// (">>", "- "), sound tags ("[Music]", "(laughs)") and music notes.
String speakableLine(String line) => line
    .replaceAll(RegExp(r'\[[^\]]*\]|\([^)]*\)|[♪♫]'), ' ')
    .replaceAll(RegExp(r'(^|\s)(>>|-{1,2})(?=\s)'), ' ')
    .replaceAll(RegExp(r'\s+'), ' ')
    .trim();
