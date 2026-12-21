import 'package:flutter/widgets.dart';

import 'package:lingua_play/core/constants/app_icons.dart';
import 'package:lingua_play/core/repository/models/assessment.dart';

/// A practice-test format. Formats are modelled on well-known exams
/// (Cambridge, IELTS, TOEFL…) but every question is original.
class ExamStyle {
  const ExamStyle({
    required this.id,
    required this.skill,
    required this.icon,
    required this.aiHint,
    this.badge,
  });

  final String id; // stored as question_bank.style
  final Skill skill;
  final IconData icon;

  /// Extra instructions for the AI that writes questions in this format.
  final String aiHint;

  /// Short label like "IELTS" shown on the card.
  final String? badge;

  bool get isGeneral => id == 'general';

  /// Translation keys of the card's title and line under it.
  String get titleKey => 'exam_${skill.name}_$id';
  String get subtitleKey => 'exam_${skill.name}_${id}_sub';
}

const examStyles = <ExamStyle>[
  // ---------------------------------------------------------- grammar
  ExamStyle(
    id: 'general',
    skill: Skill.grammar,
    icon: AppIcons.treeStructure,
    aiHint:
        'Mixed grammar: tenses, modals, conditionals, passive, reported speech, articles, prepositions, relative clauses.',
  ),
  ExamStyle(
    id: 'use_of_english',
    skill: Skill.grammar,
    badge: 'Cambridge',
    icon: AppIcons.graduationCap,
    aiHint:
        'Cambridge-exam "Use of English" style: multiple-choice cloze, open cloze turned into options, key-word sentence transformation (give the original sentence and ask which option means the same), and dependent prepositions.',
  ),
  ExamStyle(
    id: 'error_spotting',
    skill: Skill.grammar,
    badge: 'TOEFL',
    icon: AppIcons.magnifyingGlass,
    aiHint:
        'Error identification: give a sentence and four underlined parts written like "(A) went (B) to the (C) shop yesterday (D) evening"; options are the four parts; exactly one is grammatically wrong.',
  ),
  ExamStyle(
    id: 'tenses',
    skill: Skill.grammar,
    icon: AppIcons.clock,
    aiHint:
        'Only verb tenses and aspect (simple, continuous, perfect, perfect continuous, future forms), with clear time markers.',
  ),
  // ---------------------------------------------------------- vocabulary
  ExamStyle(
    id: 'general',
    skill: Skill.vocabulary,
    icon: AppIcons.translate,
    aiHint:
        'Mixed vocabulary in context: meaning, word choice, synonyms, word families.',
  ),
  ExamStyle(
    id: 'collocations',
    skill: Skill.vocabulary,
    icon: AppIcons.link,
    aiHint:
        'Collocations (make/do, strong/heavy…), phrasal verbs and fixed expressions, each in a natural sentence.',
  ),
  ExamStyle(
    id: 'idioms',
    skill: Skill.vocabulary,
    icon: AppIcons.lightbulb,
    aiHint:
        'Common idioms and informal expressions used by native speakers; ask what the idiom means or which idiom fits.',
  ),
  ExamStyle(
    id: 'business',
    skill: Skill.vocabulary,
    badge: 'Business',
    icon: AppIcons.briefcase,
    aiHint:
        'Business English: meetings, negotiation, finance, marketing, HR, emails, presentations.',
  ),
  ExamStyle(
    id: 'word_formation',
    skill: Skill.vocabulary,
    badge: 'Cambridge',
    icon: AppIcons.wrench,
    aiHint:
        'Cambridge-style word formation: give the root word in capitals at the end of the sentence and four derived forms as options.',
  ),
  // ---------------------------------------------------------- reading
  ExamStyle(
    id: 'general',
    skill: Skill.reading,
    icon: AppIcons.bookOpenText,
    aiHint:
        'A short article or story with comprehension, vocabulary-in-context and inference questions.',
  ),
  ExamStyle(
    id: 'ielts_reading',
    skill: Skill.reading,
    badge: 'IELTS',
    icon: AppIcons.listChecks,
    aiHint:
        'IELTS Academic reading style: an informative passage; mix True/False/Not Given questions (options exactly "True","False","Not Given") with multiple choice.',
  ),
  ExamStyle(
    id: 'toefl_reading',
    skill: Skill.reading,
    badge: 'TOEFL',
    icon: AppIcons.flask,
    aiHint:
        'TOEFL iBT reading style: an academic passage (science/history); questions on main idea, detail, inference, vocabulary in context, and author purpose.',
  ),
  ExamStyle(
    id: 'news',
    skill: Skill.reading,
    icon: AppIcons.newspaper,
    aiHint: 'A realistic (fictional) news article or opinion column.',
  ),
  ExamStyle(
    id: 'business',
    skill: Skill.reading,
    badge: 'Business',
    icon: AppIcons.envelopeSimple,
    aiHint:
        'Workplace texts: business emails, memos, reports, job adverts, product descriptions.',
  ),
  // ---------------------------------------------------------- listening
  ExamStyle(
    id: 'general',
    skill: Skill.listening,
    icon: AppIcons.headphones,
    aiHint: 'An everyday conversation between two people.',
  ),
  ExamStyle(
    id: 'ielts_listening',
    skill: Skill.listening,
    badge: 'IELTS',
    icon: AppIcons.phoneCall,
    aiHint:
        'IELTS Section 1/2 style: a phone call or announcement with specific details (names, numbers, dates, prices) that the questions test.',
  ),
  ExamStyle(
    id: 'toefl_lecture',
    skill: Skill.listening,
    badge: 'TOEFL',
    icon: AppIcons.chalkboardTeacher,
    aiHint:
        'TOEFL-style academic lecture excerpt by a professor (monologue, speaker label "Professor"), with main-idea and detail questions.',
  ),
  ExamStyle(
    id: 'workplace',
    skill: Skill.listening,
    badge: 'Business',
    icon: AppIcons.usersThree,
    aiHint:
        'A workplace meeting or business phone call between colleagues or with a client.',
  ),
  // ---------------------------------------------------------- writing
  ExamStyle(
    id: 'general',
    skill: Skill.writing,
    icon: AppIcons.pencilLine,
    aiHint:
        'A writing task suitable for the level (message, story, opinion, description).',
  ),
  ExamStyle(
    id: 'ielts_task2',
    skill: Skill.writing,
    badge: 'IELTS',
    icon: AppIcons.article,
    aiHint:
        'IELTS Writing Task 2: an opinion / discuss-both-views / problem-solution essay question. Ask for at least 250 words (fewer for lower levels).',
  ),
  ExamStyle(
    id: 'letter',
    skill: Skill.writing,
    badge: 'IELTS GT',
    icon: AppIcons.envelopeSimple,
    aiHint:
        'IELTS General Training Task 1: a letter (formal, semi-formal or informal) with three bullet points to cover.',
  ),
  ExamStyle(
    id: 'business_email',
    skill: Skill.writing,
    badge: 'Business',
    icon: AppIcons.at,
    aiHint:
        'A professional email: complaint, request, follow-up, apology, or proposal, with the situation described.',
  ),
  // ---------------------------------------------------------- speaking
  ExamStyle(
    id: 'general',
    skill: Skill.speaking,
    icon: AppIcons.microphone,
    aiHint: 'A speaking prompt suitable for the level.',
  ),
  ExamStyle(
    id: 'ielts_part2',
    skill: Skill.speaking,
    badge: 'IELTS',
    icon: AppIcons.cards,
    aiHint:
        'IELTS Speaking Part 2 cue card: "Describe a …" with "You should say:" and 3–4 bullet points.',
  ),
  ExamStyle(
    id: 'interview',
    skill: Skill.speaking,
    badge: 'Business',
    icon: AppIcons.handshake,
    aiHint:
        'A common job-interview question (strengths, a challenge you solved, why this job…).',
  ),
  ExamStyle(
    id: 'opinion',
    skill: Skill.speaking,
    badge: 'IELTS',
    icon: AppIcons.chatsCircle,
    aiHint:
        'IELTS Speaking Part 3 style discussion question asking for an opinion with reasons and examples.',
  ),
];

List<ExamStyle> stylesFor(Skill skill) =>
    examStyles.where((s) => s.skill == skill).toList();

ExamStyle generalStyle(Skill skill) =>
    examStyles.firstWhere((s) => s.skill == skill && s.isGeneral);

/// What the practice route opens: a format at a level.
class PracticeArgs {
  const PracticeArgs(this.style, this.level);
  final ExamStyle style;
  final String level;
}
