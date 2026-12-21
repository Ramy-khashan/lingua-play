import 'package:flutter/widgets.dart';

import 'package:lingua_play/core/constants/app_icons.dart';
import 'package:lingua_play/core/constants/languages.dart';

/// The six things a full test measures.
enum Skill {
  grammar('Grammar', AppIcons.treeStructure, Color(0xFF3F51B5)),
  vocabulary('Vocabulary', AppIcons.translate, Color(0xFF00897B)),
  reading('Reading', AppIcons.bookOpenText, Color(0xFF6D4C41)),
  listening('Listening', AppIcons.headphones, Color(0xFF8E24AA)),
  writing('Writing', AppIcons.pencilLine, Color(0xFFEF6C00)),
  speaking('Speaking', AppIcons.microphone, Color(0xFFD81B60));

  const Skill(this.english, this.icon, this.color);

  /// For AI prompts.
  final String english;
  final IconData icon;
  final Color color;

  /// Translation key of the skill's name.
  String get labelKey => 'skill_$name';

  bool get isObjective => this != writing && this != speaking;

  static Skill fromName(String? n) =>
      Skill.values.firstWhere((s) => s.name == n, orElse: () => Skill.grammar);
}

enum TestKind { placement, weekly, practice }

/// One multiple-choice question (also used inside reading/listening sets).
class McqItem {
  const McqItem({
    required this.id,
    required this.level,
    required this.prompt,
    required this.options,
    required this.answer,
    this.explainAr,
  });

  final String id;
  final String level;
  final String prompt;
  final List<String> options;
  final int answer;
  final String? explainAr;

  int get levelIndex => cefrIndex(level);

  Map<String, dynamic> toJson() => {
        'prompt': prompt,
        'options': options,
        'answer': answer,
        if (explainAr != null) 'explain_ar': explainAr,
      };

  /// Accepts the shapes the AI sometimes returns ("q"/"question", "correct"...).
  static McqItem? tryParse(Map<String, dynamic> j,
      {required String id, required String level}) {
    final prompt = (j['prompt'] ?? j['q'] ?? j['question'])?.toString().trim();
    final opts =
        (j['options'] as List?)?.map((e) => e.toString().trim()).toList();
    var ans = j['answer'] ?? j['correct'];
    if (prompt == null || prompt.isEmpty || opts == null || opts.length < 2) {
      return null;
    }
    if (ans is String) {
      final asInt = int.tryParse(ans);
      ans = asInt ??
          opts.indexWhere(
              (o) => o.toLowerCase() == (ans as String).toLowerCase());
    }
    if (ans is! int || ans < 0 || ans >= opts.length) return null;
    if (opts.toSet().length != opts.length) return null; // duplicate options
    return McqItem(
      id: id,
      level: level,
      prompt: prompt,
      options: opts,
      answer: ans,
      explainAr: (j['explain_ar'] ?? j['explanation'])?.toString(),
    );
  }
}

/// A reading passage or listening script with its questions.
class PassageSet {
  const PassageSet({
    required this.id,
    required this.skill,
    required this.level,
    required this.title,
    required this.text,
    required this.questions,
    this.style = 'general',
  });

  final String id;
  final Skill skill;
  final String level;
  final String title;

  /// Reading: the passage. Listening: the script (lines "A: ...").
  final String text;
  final List<McqItem> questions;
  final String style;

  int get levelIndex => cefrIndex(level);

  static PassageSet? tryParse(Map<String, dynamic> j,
      {required String id,
      required Skill skill,
      required String level,
      String style = 'general'}) {
    final text = (j['passage'] ?? j['script'] ?? j['text'])?.toString().trim();
    final qs = (j['questions'] as List?) ?? const [];
    if (text == null || text.length < 40) return null;
    final items = <McqItem>[];
    for (var i = 0; i < qs.length; i++) {
      if (qs[i] is! Map) continue;
      final m = McqItem.tryParse(Map<String, dynamic>.from(qs[i] as Map),
          id: '$id#$i', level: level);
      if (m != null) items.add(m);
    }
    if (items.length < 2) return null;
    return PassageSet(
      id: id,
      skill: skill,
      level: level,
      title: (j['title'] ?? '').toString(),
      text: text,
      questions: items,
      style: style,
    );
  }

  Map<String, dynamic> toJson() => {
        'title': title,
        skill == Skill.listening ? 'script' : 'passage': text,
        'questions': questions.map((q) => q.toJson()).toList(),
      };
}

/// A writing or speaking task.
class ProductionTask {
  const ProductionTask({
    required this.skill,
    required this.level,
    required this.instructions,
    this.instructionsAr,
    this.hintKey,
    this.minWords = 0,
    this.style = 'general',
  });

  final Skill skill;
  final String level;
  final String instructions; // in the target language

  /// AI-written Arabic summary (tasks for languages other than English).
  final String? instructionsAr;

  /// Translation key of a built-in task's summary in the learner's UI
  /// language.
  final String? hintKey;
  final int minWords; // writing: suggested minimum; speaking: seconds
  final String style;
}

/// AI's verdict on a piece of writing or speaking.
class ProductionGrade {
  const ProductionGrade({
    required this.level,
    required this.score,
    required this.criteria,
    required this.feedbackAr,
    this.corrected,
    this.mistakes = const [],
  });

  final String level;

  /// 0..6, same scale as the estimator.
  final double score;

  /// e.g. {"grammar": 3.5, "vocabulary": 4, ...} on 0..6.
  final Map<String, double> criteria;
  final String feedbackAr;
  final String? corrected;
  final List<String> mistakes;

  Map<String, dynamic> toJson() => {
        'level': level,
        'score': score,
        'criteria': criteria,
        'feedback_ar': feedbackAr,
        if (corrected != null) 'corrected': corrected,
        'mistakes': mistakes,
      };

  factory ProductionGrade.fromJson(Map<String, dynamic> j) {
    final level =
        (j['level'] ?? j['cefr'] ?? 'A1').toString().toUpperCase().trim();
    final idx = cefrIndex(level);
    final rawScore = (j['score'] as num?)?.toDouble();
    final crit = <String, double>{};
    final c = j['criteria'];
    if (c is Map) {
      c.forEach((k, v) {
        if (v is num) crit['$k'] = v.toDouble().clamp(0, 6);
      });
    }
    return ProductionGrade(
      level: cefrLevels[idx],
      // Keep the score inside the stated level band.
      score: (rawScore ?? idx + 0.5).clamp(idx.toDouble(), idx + 0.99),
      criteria: crit,
      feedbackAr: (j['feedback_ar'] ?? j['feedback'] ?? '').toString(),
      corrected: j['corrected']?.toString(),
      mistakes: ((j['mistakes'] as List?) ?? const [])
          .map((e) => e.toString())
          .toList(),
    );
  }
}

/// Result for one skill inside a full test.
class SkillResult {
  const SkillResult({
    required this.skill,
    required this.score,
    required this.correct,
    required this.total,
    this.grade,
    this.skipped = false,
  });

  final Skill skill;
  final double score; // 0..6
  final int correct;
  final int total;
  final ProductionGrade? grade;
  final bool skipped;

  String get level => cefrFromScore(score);

  Map<String, dynamic> toJson() => {
        'skill': skill.name,
        'score': score,
        'correct': correct,
        'total': total,
        'skipped': skipped,
        if (grade != null) 'grade': grade!.toJson(),
      };

  factory SkillResult.fromJson(Map<String, dynamic> j) => SkillResult(
        skill: Skill.fromName(j['skill'] as String?),
        score: (j['score'] as num).toDouble(),
        correct: (j['correct'] as num?)?.toInt() ?? 0,
        total: (j['total'] as num?)?.toInt() ?? 0,
        skipped: j['skipped'] == true,
        grade: j['grade'] is Map
            ? ProductionGrade.fromJson(
                Map<String, dynamic>.from(j['grade'] as Map))
            : null,
      );
}

/// How much each skill counts toward the overall level.
const skillWeights = {
  Skill.grammar: 0.15,
  Skill.vocabulary: 0.15,
  Skill.reading: 0.175,
  Skill.listening: 0.175,
  Skill.writing: 0.175,
  Skill.speaking: 0.175,
};

/// Weighted overall score (skipped skills are left out).
double overallScore(Iterable<SkillResult> results) {
  var sum = 0.0, w = 0.0;
  for (final r in results) {
    if (r.skipped) continue;
    final weight = skillWeights[r.skill]!;
    sum += r.score * weight;
    w += weight;
  }
  return w == 0 ? 0 : sum / w;
}

/// A full test's outcome.
class AssessmentResult {
  const AssessmentResult({
    required this.kind,
    required this.skills,
    required this.date,
    this.previousLevel,
  });

  final TestKind kind;
  final List<SkillResult> skills;
  final DateTime date;
  final String? previousLevel;

  double get score => overallScore(skills);
  String get level => cefrFromScore(score);

  /// 0..1 progress inside the current level.
  double get progressInLevel => (score - score.floor()).clamp(0.0, 1.0);

  SkillResult? get weakest {
    final s = skills.where((r) => !r.skipped).toList()
      ..sort((a, b) => a.score.compareTo(b.score));
    return s.isEmpty ? null : s.first;
  }

  SkillResult? get strongest {
    final s = skills.where((r) => !r.skipped).toList()
      ..sort((a, b) => b.score.compareTo(a.score));
    return s.isEmpty ? null : s.first;
  }
}
