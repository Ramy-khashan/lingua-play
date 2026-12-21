import 'dart:math';

import 'package:shared_preferences/shared_preferences.dart';

import 'package:lingua_play/core/constants/app_strings.dart';
import 'package:lingua_play/core/constants/exam_styles.dart';
import 'package:lingua_play/core/constants/languages.dart';
import 'package:lingua_play/core/constants/seed_bank.dart';
import 'package:lingua_play/core/funcations/translation.dart';
import 'package:lingua_play/core/repository/gemini_service.dart';
import 'package:lingua_play/core/repository/models/assessment.dart';
import 'package:lingua_play/core/repository/repository.dart';

/// Where test questions come from:
/// 1. the built-in seed bank, 2. the shared Supabase bank,
/// 3. new ones written by the AI (then saved to the shared bank).
/// Questions a user has already seen are avoided.
///
/// Question notes ("explain_ar") are shared by everyone through the bank, so
/// they stay in Modern Standard Arabic; grading feedback is personal and comes
/// in the learner's own language.
class QuestionService {
  QuestionService(this._repo, this._ai, this._prefs, this._native);
  final Repository _repo;
  final GeminiService _ai;
  final SharedPreferences _prefs;
  final NativeLanguage Function() _native;
  final _rnd = Random();

  // Gemini response schemas: guarantee well-formed JSON.
  static const _str = {'type': 'STRING'};
  static const _num = {'type': 'NUMBER'};
  static const _mcqSchema = {
    'type': 'OBJECT',
    'properties': {
      'prompt': _str,
      'options': {'type': 'ARRAY', 'items': _str},
      'answer': {'type': 'INTEGER'},
      'explain_ar': _str,
    },
    'required': ['prompt', 'options', 'answer', 'explain_ar'],
  };
  static const _mcqListSchema = {
    'type': 'OBJECT',
    'properties': {
      'items': {'type': 'ARRAY', 'items': _mcqSchema},
    },
    'required': ['items'],
  };
  static Map<String, dynamic> _passageSchema(bool listening) => {
        'type': 'OBJECT',
        'properties': {
          'title': _str,
          listening ? 'script' : 'passage': _str,
          'questions': {'type': 'ARRAY', 'items': _mcqSchema},
        },
        'required': ['title', listening ? 'script' : 'passage', 'questions'],
      };
  static const _taskSchema = {
    'type': 'OBJECT',
    'properties': {
      'instructions': _str,
      'instructions_ar': _str,
      'min': {'type': 'INTEGER'}
    },
    'required': ['instructions', 'instructions_ar', 'min'],
  };
  static Map<String, dynamic> _gradeSchema(List<String> criteria,
          {bool band = false}) =>
      {
        'type': 'OBJECT',
        'properties': {
          'level': {
            'type': 'STRING',
            'enum': cefrLevels,
          },
          'score': _num,
          'criteria': {
            'type': 'OBJECT',
            'properties': {for (final c in criteria) c: _num},
            'required': criteria,
          },
          if (band) 'band': _num,
          'mistakes': {'type': 'ARRAY', 'items': _str},
          'corrected': _str,
          'feedback_ar': _str,
        },
        'required': [
          'level',
          'score',
          'criteria',
          'mistakes',
          'corrected',
          'feedback_ar'
        ],
      };

  // ------------------------------------------------------------ seen

  static const _seenKey = 'seen_questions';
  late final Set<String> _seen =
      (_prefs.getStringList(_seenKey) ?? const []).toSet();

  void markSeen(Iterable<String> ids) {
    _seen.addAll(ids);
    var list = _seen.toList();
    if (list.length > 3000) list = list.sublist(list.length - 3000);
    _prefs.setStringList(_seenKey, list);
  }

  bool isSeen(String id) => _seen.contains(id);

  // ------------------------------------------------------------ MCQ

  /// Unseen multiple-choice items for [skill] at [level]; tops up with AI
  /// when fewer than [want] are left.
  Future<List<McqItem>> mcq(
    Skill skill,
    String level,
    LearningLanguage lang, {
    ExamStyle? style,
    int want = 4,
    Set<String> exclude = const {},
  }) async {
    final st = style ?? generalStyle(skill);
    final pool = <McqItem>[
      if (st.isGeneral && lang == LearningLanguage.en)
        ...seedItems(skill).where((i) => i.level == level),
      ...await _bankMcq(skill, level, lang, st),
    ];
    var fresh = pool
        .where((i) => !_seen.contains(i.id) && !exclude.contains(i.id))
        .toList();
    if (fresh.length < want) {
      // Never make the learner wait on the AI when we already have something
      // to show: serve what we have (old questions if need be) and write new
      // ones into the shared bank in the background for next time.
      final fallback = fresh.isNotEmpty
          ? fresh
          : pool.where((i) => !exclude.contains(i.id)).toList();
      if (fallback.isNotEmpty) {
        _topUp(skill, level, lang, st, want);
        fallback.shuffle(_rnd);
        return fallback;
      }
      // Nothing at all yet (e.g. a new language): the learner is waiting.
      fresh.addAll(
          await _generateMcq(skill, level, lang, st, count: 5, urgent: true));
      _topUp(skill, level, lang, st, want);
    }
    fresh.shuffle(_rnd);
    return fresh;
  }

  final _toppingUp = <String>{};

  /// Fills every level's bank for [skill] in the background, one level at a
  /// time, so an adaptive test that jumps levels never waits on the AI.
  /// Only levels with fewer than [want] unseen questions cost an AI call.
  Future<void> prefetch(Skill skill, LearningLanguage lang,
      {int want = 6}) async {
    final st = generalStyle(skill);
    Future<void> one(String level) async {
      final pool = <McqItem>[
        if (lang == LearningLanguage.en)
          ...seedItems(skill).where((i) => i.level == level),
        ...await _bankMcq(skill, level, lang, st),
      ];
      if (pool.where((i) => !_seen.contains(i.id)).length >= want) return;
      final key = '${lang.code}|${skill.name}|$level|${st.id}';
      if (!_toppingUp.add(key)) return;
      try {
        await _generateMcq(skill, level, lang, st, count: 8);
      } catch (_) {
        // best effort
      } finally {
        _toppingUp.remove(key);
      }
    }

    await Future.wait([for (final l in cefrLevels) one(l)]);
  }

  void _topUp(Skill skill, String level, LearningLanguage lang, ExamStyle st,
      int want) {
    final key = '${lang.code}|${skill.name}|$level|${st.id}';
    if (!_toppingUp.add(key)) return;
    _generateMcq(skill, level, lang, st, count: max(8, min(want, 12)))
        .catchError((_) => const <McqItem>[])
        .whenComplete(() => _toppingUp.remove(key));
  }

  Future<List<McqItem>> _bankMcq(
      Skill skill, String level, LearningLanguage lang, ExamStyle st) async {
    try {
      final rows = await _repo
          .bankItems(
              lang: lang.code,
              skill: skill.name,
              level: level,
              style: st.id,
              limit: 120)
          .timeout(const Duration(seconds: 6));
      return [
        for (final r in rows)
          if (McqItem.tryParse(r.data, id: 'bank-${r.id}', level: r.level)
              case final m?)
            m
      ];
    } catch (_) {
      return const [];
    }
  }

  Future<List<McqItem>> _generateMcq(
      Skill skill, String level, LearningLanguage lang, ExamStyle st,
      {required int count, bool urgent = false}) async {
    final prompt = '''
You are a senior ${lang.englishName} exam writer (Cambridge / IELTS / TOEFL experience) creating ORIGINAL questions.
Write $count multiple-choice ${skill.english.toLowerCase()} questions precisely calibrated to CEFR $level (not easier, not harder).
Format focus: ${st.aiHint}
Rules:
- Each question tests ONE clear point; exactly ONE option is correct and the other three are plausible but definitely wrong.
- Use "___" for the gap when there is a gap.
- Vary topics (work, travel, study, technology, health, money, culture). No duplicates.
- "explain_ar": one short sentence in Modern Standard Arabic explaining why the answer is right.
Return JSON: {"items":[{"prompt":"...","options":["...","...","...","..."],"answer":0,"explain_ar":"..."}]} ("answer" = index of the correct option)
''';
    final raw = urgent
        ? await _ai.quickJson(prompt,
            schema: _mcqListSchema,
            hedgeAfter: const Duration(seconds: 6),
            timeout: const Duration(seconds: 45),
            temperature: 0.9)
        : await _ai.json(prompt,
            timeout: const Duration(seconds: 100), schema: _mcqListSchema);
    final list = (raw['items'] as List?) ?? const [];
    final valid = <Map<String, dynamic>>[];
    for (final e in list) {
      if (e is! Map) continue;
      final m = Map<String, dynamic>.from(e);
      if (McqItem.tryParse(m, id: 'tmp', level: level) != null) valid.add(m);
    }
    if (valid.isEmpty) throw AiException(AppStrings.testsAiBadQuestions.trans);
    List<String> ids;
    try {
      ids = await _repo.addBankItems(
          lang: lang.code,
          skill: skill.name,
          level: level,
          style: st.id,
          items: valid);
    } catch (_) {
      ids = List.generate(valid.length,
          (i) => 'ai-${DateTime.now().microsecondsSinceEpoch}-$i');
    }
    return [
      for (var i = 0; i < valid.length; i++)
        McqItem.tryParse(valid[i],
            id: ids[i].startsWith('ai-') ? ids[i] : 'bank-${ids[i]}',
            level: level)!
    ];
  }

  // ------------------------------------------------------------ passages

  /// An unseen reading passage / listening script at [level].
  Future<PassageSet> passage(
    Skill skill,
    String level,
    LearningLanguage lang, {
    ExamStyle? style,
    Set<String> exclude = const {},
  }) async {
    assert(skill == Skill.reading || skill == Skill.listening);
    final st = style ?? generalStyle(skill);
    try {
      final rows = await _repo.bankItems(
          lang: lang.code,
          skill: skill.name,
          level: level,
          style: st.id,
          limit: 40);
      final sets = [
        for (final r in rows)
          if (PassageSet.tryParse(r.data,
                  id: 'bank-${r.id}',
                  skill: skill,
                  level: r.level,
                  style: st.id)
              case final p?)
            p
      ].where((p) => !_seen.contains(p.id) && !exclude.contains(p.id)).toList();
      if (sets.isNotEmpty) return sets[_rnd.nextInt(sets.length)];
    } catch (_) {}
    return _generatePassage(skill, level, lang, st);
  }

  static const _passageLength = {
    'A1':
        '60-90 words, very short simple sentences, present tense, everyday words',
    'A2': '100-140 words, simple sentences, common past/future forms',
    'B1': '160-220 words, clear connected text on familiar topics',
    'B2': '230-300 words, some complex sentences, opinions and arguments',
    'C1':
        '300-380 words, sophisticated structure, implicit meaning, idiomatic language',
    'C2':
        '350-420 words, dense, nuanced, academic or literary register, subtle inference',
  };

  Future<PassageSet> _generatePassage(
      Skill skill, String level, LearningLanguage lang, ExamStyle st) async {
    final listening = skill == Skill.listening;
    final nQ = cefrIndex(level) <= 1 ? 4 : 5;
    final raw = await _ai.json(
        timeout: const Duration(seconds: 100),
        '''
You are a senior ${lang.englishName} exam writer creating ORIGINAL ${listening ? 'listening' : 'reading'} test material.
CEFR level: $level (calibrate vocabulary, grammar and question difficulty precisely to $level).
Format: ${st.aiHint}
Length: ${_passageLength[level]}${listening ? ' (spoken, natural, with contractions and fillers appropriate to the level)' : ''}.
${listening ? 'Write a SCRIPT. Put each turn on its own line as "Name: words". Use 1-3 speakers with English first names.' : 'Write the passage with a short title.'}
Then write $nQ questions that can ONLY be answered from the ${listening ? 'audio' : 'text'}: mix detail, main idea, inference${cefrIndex(level) >= 3 ? ', attitude/purpose and vocabulary-in-context' : ''}.
Each question: exactly one correct option; distractors plausible and mentioned or hinted in the ${listening ? 'script' : 'text'} where possible.
"explain_ar": one short Modern Standard Arabic sentence pointing to the evidence.
Return JSON: {"title":"...","${listening ? 'script' : 'passage'}":"...","questions":[{"prompt":"...","options":["...","...","..."],"answer":0,"explain_ar":"..."}]} ("answer" = index of the correct option)
''',
        schema: _passageSchema(listening));
    final probe = PassageSet.tryParse(raw,
        id: 'tmp', skill: skill, level: level, style: st.id);
    if (probe == null) throw AiException(AppStrings.testsAiBadPassage.trans);
    var id = 'ai-${DateTime.now().microsecondsSinceEpoch}';
    try {
      final ids = await _repo.addBankItems(
          lang: lang.code,
          skill: skill.name,
          level: level,
          style: st.id,
          items: [probe.toJson()]);
      id = 'bank-${ids.first}';
    } catch (_) {}
    return PassageSet.tryParse(probe.toJson(),
        id: id, skill: skill, level: level, style: st.id)!;
  }

  // ------------------------------------------------------------ writing / speaking tasks

  static const _writingTasks = {
    'A1': [
      (
        'Write a short message to a new friend. Say your name, where you live, and what you like doing.',
        30
      ),
      ('Describe your family. Who are they and what do they do?', 30),
    ],
    'A2': [
      (
        'Write an email to a friend about your last weekend. What did you do? Did you enjoy it?',
        60
      ),
      (
        'Describe your favourite place in your city and explain why you like it.',
        60
      ),
    ],
    'B1': [
      (
        'Some people prefer working from home; others prefer the office. Which do you prefer and why? Give examples.',
        120
      ),
      (
        'Write about a problem you solved at work or school. What happened and what did you learn?',
        120
      ),
    ],
    'B2': [
      (
        '"Social media does more harm than good." To what extent do you agree? Support your view with reasons and examples.',
        180
      ),
      (
        'Write a formal email to a company complaining about a delayed order and asking for a solution.',
        160
      ),
    ],
    'C1': [
      (
        'Discuss the advantages and drawbacks of artificial intelligence in the workplace, and give your own balanced conclusion.',
        250
      ),
      (
        'Write a proposal to your manager recommending one change that would improve team productivity. Justify it.',
        230
      ),
    ],
    'C2': [
      (
        '"Economic growth and environmental protection are fundamentally incompatible." Critically evaluate this claim.',
        300
      ),
      (
        'Write a persuasive opinion column arguing for or against a four-day working week, anticipating counter-arguments.',
        300
      ),
    ],
  };

  static const _speakingTasks = {
    'A1': [
      (
        'Introduce yourself: your name, age, job or studies, and your hobbies.',
        30
      ),
      ('Describe your house or flat. What rooms does it have?', 30),
    ],
    'A2': [
      ('Talk about your daily routine on a normal weekday.', 45),
      ('Describe a trip you took. Where did you go and what did you do?', 45),
    ],
    'B1': [
      ('Describe a person who has influenced you and explain how.', 60),
      (
        'What are the advantages and disadvantages of living in a big city?',
        60
      ),
    ],
    'B2': [
      (
        'Should university education be free for everyone? Give your opinion with reasons.',
        75
      ),
      ('Describe a difficult decision you made and how you made it.', 75),
    ],
    'C1': [
      (
        'How is technology changing the way people build relationships? Discuss both sides.',
        90
      ),
      (
        'What makes a good leader? Use examples from work, history or your own experience.',
        90
      ),
    ],
    'C2': [
      (
        'To what extent should governments regulate what people can say online?',
        105
      ),
      (
        'Is it ever justifiable to sacrifice individual privacy for collective security?',
        105
      ),
    ],
  };

  ProductionTask builtInTask(Skill skill, String level, {int variant = -1}) {
    final table = skill == Skill.writing ? _writingTasks : _speakingTasks;
    final list = table[level]!;
    final i = variant < 0 ? _rnd.nextInt(list.length) : variant % list.length;
    final t = list[i];
    return ProductionTask(
      skill: skill,
      level: level,
      instructions: t.$1,
      hintKey: 'task_${skill.name}_${level.toLowerCase()}_$i',
      minWords: t.$2,
    );
  }

  /// A task in a particular exam format (AI-written, cached in the bank).
  Future<ProductionTask> task(
      Skill skill, String level, LearningLanguage lang, ExamStyle st) async {
    if (st.isGeneral && lang == LearningLanguage.en) {
      return builtInTask(skill, level);
    }
    ProductionTask fromJson(Map<String, dynamic> d) => ProductionTask(
          skill: skill,
          level: level,
          instructions: '${d['instructions']}',
          instructionsAr: d['instructions_ar']?.toString(),
          minWords: (d['min'] as num?)?.toInt() ??
              (skill == Skill.writing ? 120 : 60),
          style: st.id,
        );
    try {
      final rows = await _repo.bankItems(
          lang: lang.code,
          skill: skill.name,
          level: level,
          style: st.id,
          limit: 30);
      final fresh = rows.where((r) => !_seen.contains('bank-${r.id}')).toList();
      if (fresh.isNotEmpty) {
        final r = fresh[_rnd.nextInt(fresh.length)];
        markSeen(['bank-${r.id}']);
        return fromJson(r.data);
      }
    } catch (_) {}
    final d = await _ai.json(
        timeout: const Duration(seconds: 100),
        '''
Write ONE original ${skill == Skill.writing ? 'writing' : 'speaking'} task for a CEFR $level learner of ${lang.englishName}.
Format: ${st.aiHint}
Return JSON: {"instructions":"the task in ${lang.englishName}, exactly as an exam would print it","instructions_ar":"short Modern Standard Arabic summary of the task","min":${skill == Skill.writing ? 'suggested minimum number of words' : 'suggested speaking time in seconds'}}
''',
        schema: _taskSchema);
    if ((d['instructions'] ?? '').toString().length < 15) {
      return builtInTask(skill, level);
    }
    try {
      await _repo.addBankItems(
          lang: lang.code,
          skill: skill.name,
          level: level,
          style: st.id,
          items: [d]);
    } catch (_) {}
    return fromJson(d);
  }

  // ------------------------------------------------------------ grading

  /// Original benchmark texts (one topic, every level) so the AI examiner
  /// has a fixed yardstick instead of its own drifting sense of "B1".
  static const _anchors = '''
Benchmark texts on another topic ("Describe your last holiday"), for calibration only:
[A1] "Last holiday I go to Alex. I swim. The sea is nice. I eat fish. I am happy."
[A2] "Last summer I went to Alexandria with my family. We stayed in a small hotel near the beach. Every day we swam and ate fish. It was very hot but we enjoyed it."
[B1] "Last summer I spent a week in Alexandria with my family. Although the weather was extremely hot, we had a great time because we went to the beach every morning and visited the library in the afternoon. The best part was a boat trip, which I will never forget."
[B2] "My most memorable holiday was a week in Alexandria last summer. What made it special was not the beaches, which were rather overcrowded, but the chance to explore the city's history. Visiting the Bibliotheca Alexandrina gave me a completely new perspective on how the city has evolved over the centuries."
[C1] "What lingers in my memory from last summer's trip to Alexandria is less the sun-drenched Corniche than the sense of a city quietly negotiating with its own past. Wandering through crumbling Italianate facades, I found myself reflecting on how cosmopolitan the place must once have been, and how much of that character has been eroded by unchecked development."
[C2] adds effortless stylistic control, nuance and precision across a whole text with virtually no errors.
Compare the learner's language (range, accuracy, complexity, cohesion) with these benchmarks; ignore topic and length differences.
''';

  static const _scale = '''
Scale for "score" (continuous, one number): A1 = 0.0-0.99, A2 = 1.0-1.99, B1 = 2.0-2.99, B2 = 3.0-3.99, C1 = 4.0-4.99, C2 = 5.0-5.99.
"score" MUST fall inside the band of the "level" you give. Use the same scale for every criterion.''';

  /// Grades 3 times in parallel and keeps the median verdict: one AI
  /// opinion wobbles at level boundaries, three are much steadier.
  Future<ProductionGrade> _median(
      Future<ProductionGrade> Function() grade) async {
    final results = <ProductionGrade>[];
    Object? lastError;
    await Future.wait(List.generate(3, (_) async {
      try {
        results.add(await grade());
      } catch (e) {
        lastError = e;
      }
    }));
    if (results.isEmpty) {
      throw lastError ?? AiException(AppStrings.testsGradingFailed.trans);
    }
    results.sort((a, b) => a.score.compareTo(b.score));
    return results[results.length ~/ 2];
  }

  Future<ProductionGrade> gradeWriting(
          ProductionTask t, String text, LearningLanguage lang,
          {String? style}) =>
      _median(() => _gradeWritingOnce(t, text, lang, style: style));

  Future<ProductionGrade> _gradeWritingOnce(
      ProductionTask t, String text, LearningLanguage lang,
      {String? style}) async {
    final words =
        text.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty).length;
    final ielts = (style ?? t.style).startsWith('ielts') || style == 'letter';
    final j = await _ai.json(
        timeout: const Duration(seconds: 100),
        '''
You are a strict, experienced CEFR examiner (Cambridge Assessment / IELTS trained).
Assess this ${lang.englishName} text written by a learner whose first language is ${_native().englishName}. Judge ONLY what the text shows.
Task (intended level ${t.level}): "${t.instructions}"
Word count: $words (suggested minimum ${t.minWords}).
Text:
"""
$text
"""
Criteria: task achievement, coherence & cohesion, lexical range & accuracy, grammatical range & accuracy.
$_anchors
Rate the level the text DEMONSTRATES. The task's intended level is NOT a ceiling or a floor: a strong answer to an easy task can be C1/C2, a weak answer to a hard task can be A2.
Reference points: A2 = simple sentences, basic connectors (and, but, because), frequent errors; B1 = connected text on familiar topics, some errors that rarely block meaning; B2 = clear detailed argument, good range, complex sentences, few errors; C1 = flexible, precise and idiomatic, sophisticated cohesion, rare slips; C2 = near-native precision and style.
Being shorter than the suggested minimum lowers "task" only, unless it is under 40 words (then at most B1) or under 25 words (then at most A2). Off-topic or memorised texts cannot be rated above what they truly show.
$_scale
Return ONLY JSON:
{"level":"B1","score":2.4,
 "criteria":{"task":2.5,"coherence":2.3,"vocabulary":2.4,"grammar":2.2},
 ${ielts ? '"band":5.5,' : ''}
 "mistakes":["wrong phrase → correct phrase (short reason in ${_native().promptName})", "... up to 8"],
 "corrected":"the learner's text rewritten correctly at a slightly higher level, same ideas",
 "feedback_ar":"3-5 sentences in ${_native().promptName}: what was good, the 2 most important weaknesses, and one concrete next step${ielts ? ', and mention the approximate IELTS band' : ''}"}
''',
        schema: _gradeSchema(['task', 'coherence', 'vocabulary', 'grammar'],
            band: ielts));
    return ProductionGrade.fromJson(j);
  }

  Future<ProductionGrade> gradeSpeaking(ProductionTask t, String transcript,
          int seconds, LearningLanguage lang) =>
      _median(() => _gradeSpeakingOnce(t, transcript, seconds, lang));

  Future<ProductionGrade> _gradeSpeakingOnce(ProductionTask t,
      String transcript, int seconds, LearningLanguage lang) async {
    final words = transcript
        .trim()
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .length;
    final wpm = seconds == 0 ? 0 : (words * 60 / seconds).round();
    final j = await _ai.json(
        timeout: const Duration(seconds: 100),
        '''
You are a strict, experienced CEFR speaking examiner (Cambridge / IELTS trained).
Below is an automatic speech-recognition transcript of a learner (first language: ${_native().englishName}) answering a ${lang.englishName} speaking task.
The transcript has no punctuation and may contain recognition errors; words that were badly mispronounced may be missing or replaced by wrong words; treat many nonsense substitutions as a pronunciation problem.
Task (intended level ${t.level}): "${t.instructions}"
Speaking time: $seconds seconds, $words words (~$wpm words per minute; natural fluent speech is ~110-150 wpm).
Transcript:
"""
$transcript
"""
Criteria: fluency & coherence (use length, pace and how ideas connect), lexical resource, grammatical range & accuracy, pronunciation (inferred from recognition quality), task achievement.
$_anchors(The benchmarks are written; judge the spoken transcript by the same language features, without penalising missing punctuation.)
Rate the level the answer DEMONSTRATES; the task's intended level is NOT a ceiling or a floor. Answers under 20 seconds or under 25 words cannot be above A2.
$_scale
Return ONLY JSON:
{"level":"B1","score":2.4,
 "criteria":{"fluency":2.5,"vocabulary":2.3,"grammar":2.2,"pronunciation":2.4,"task":2.6},
 "mistakes":["what was said → better way (short reason in ${_native().promptName})", "... up to 6"],
 "corrected":"a model answer at one level higher, based on the learner's ideas",
 "feedback_ar":"3-5 sentences in ${_native().promptName}: strengths, the 2 biggest weaknesses, and one concrete exercise to improve"}
''',
        schema: _gradeSchema(
            ['fluency', 'vocabulary', 'grammar', 'pronunciation', 'task']));
    return ProductionGrade.fromJson(j);
  }
}
