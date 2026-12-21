import 'package:lingua_play/core/constants/languages.dart';
import 'package:lingua_play/core/funcations/text_utils.dart';
import 'package:lingua_play/core/repository/models/models.dart';
import 'package:lingua_play/core/repository/repository.dart';
import 'package:lingua_play/core/repository/gemini_service.dart';

/// All "smart" features: contextual dictionary, translation, explanations,
/// simplification. Results that are reused get cached (memory + Supabase).
class AiTutor {
  AiTutor(this._ai, this._repo, this._native);
  final GeminiService _ai;
  final Repository _repo;
  final NativeLanguage Function() _native;

  final Map<String, WordEntry> _wordMem = {};
  final Map<String, String> _textMem = {};

  /// Explanations are written in the learner's own language (Arabic is
  /// Modern Standard Arabic).
  String get _explainIn => _native().promptName;

  static const _entrySchema = {
    'type': 'OBJECT',
    'properties': {
      'lemma': {'type': 'STRING'},
      'ipa': {'type': 'STRING'},
      'pos': {'type': 'STRING'},
      'meaning_ar': {'type': 'STRING'},
      'meaning_en': {'type': 'STRING'},
      'context_note_ar': {'type': 'STRING', 'nullable': true},
      'cefr': {'type': 'STRING'},
      'example': {'type': 'STRING'},
      'example_ar': {'type': 'STRING'},
      'synonyms': {
        'type': 'ARRAY',
        'items': {'type': 'STRING'}
      },
    },
    'required': [
      'lemma',
      'pos',
      'meaning_ar',
      'meaning_en',
      'example',
      'example_ar'
    ],
  };

  Future<WordEntry> lookupWord(
      String word, String sentence, LearningLanguage lang) async {
    final native = _native();
    // Arabic keys stay as before so old cached entries keep working.
    final key = '${normalizeWord(word)}|${stableHash(sentence)}'
        '${native == NativeLanguage.ar ? '' : '|${native.code}'}';
    final memKey = '${lang.code}|$key';
    final mem = _wordMem[memKey];
    if (mem != null) return mem;

    try {
      final cached = await _repo
          .cachedEntry(lang.code, key)
          .timeout(const Duration(milliseconds: 1500));
      if (cached != null) {
        final e = WordEntry.fromJson(cached);
        _wordMem[memKey] = e;
        return e;
      }
    } catch (_) {/* cache is optional */}

    final to = native.promptName;
    final json = await _ai.quickJson('''
${lang.englishName} learner's dictionary; the learner speaks $to.
Word: "$word"
In: "$sentence"
JSON fields:
lemma: dictionary form, lowercase ("went"→"go"; a phrasal verb if used as one, e.g. "give up")
ipa: IPA of the lemma
pos: part of speech in English
meaning_ar: short meaning in $to AS USED HERE (max 8 words)
meaning_en: simple ${lang.englishName} definition (max 15 words)
context_note_ar: one short $to sentence on the nuance here, or null
example: new short natural ${lang.englishName} sentence
example_ar: its $to translation
synonyms: up to 3 ${lang.englishName} synonyms
cefr: CEFR level (A1, A2, B1, B2, C1 or C2) at which learners usually learn this word''',
        schema: _entrySchema);
    final entry = WordEntry.fromJson({...json, 'word': word});
    _wordMem[memKey] = entry;
    _repo.cacheEntry(lang.code, key, entry.toJson()).catchError((_) {});
    return entry;
  }

  Future<String> _cachedText(String key, Future<String> Function() f) async {
    final hit = _textMem[key];
    if (hit != null) return hit;
    final v = await f();
    _textMem[key] = v;
    return v;
  }

  Future<String> translate(String text, LearningLanguage lang) {
    final n = _native();
    return _cachedText(
      'tr|${lang.code}|${n.code}|${stableHash(text)}',
      () => _ai.generate([
        {
          'text': '''
Translate this ${lang.englishName} text into natural ${n.promptName}.
Return ONLY the translation, nothing else.

$text'''
        }
      ], interactive: true),
    );
  }

  Future<String> explainSentence(
          String sentence, LearningLanguage lang, String level) =>
      _cachedText(
        'ex|${lang.code}|${_native().code}|$level|${stableHash(sentence)}',
        () => _ai.generate([
          {
            'text': '''
You are a friendly ${lang.englishName} teacher for a learner at CEFR level $level.
Explain this sentence in $_explainIn, short and clear:
1) the meaning
2) any important grammar (name the term in ${lang.englishName})
3) any idiom, phrasal verb or collocation
Use short bullet points. No intro, no outro.

Sentence: "$sentence"'''
          }
        ], interactive: true),
      );

  Future<String> simplify(
          String paragraph, LearningLanguage lang, String level) =>
      _cachedText(
        'sp|${lang.code}|$level|${stableHash(paragraph)}',
        () => _ai.text('''
Rewrite this ${lang.englishName} text so a CEFR $level learner can read it.
Keep the meaning, use simpler words and shorter sentences, keep it in ${lang.englishName}.
Return ONLY the rewritten text.

$paragraph'''),
      );

  Future<String> summarizeForBusiness(
          String paragraph, LearningLanguage lang) =>
      _cachedText(
        'biz|${lang.code}|${_native().code}|${stableHash(paragraph)}',
        () => _ai.text('''
This is a passage from a business book. In $_explainIn, give:
- the main idea in one line
- how to apply it in practice (two points)
- 3 business terms from the text with their meaning
Be brief.

$paragraph'''),
      );
}
