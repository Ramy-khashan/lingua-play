import 'dart:convert';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lingua_play/core/constants/app_strings.dart';
import 'package:lingua_play/core/constants/exam_styles.dart';
import 'package:lingua_play/core/constants/languages.dart';
import 'package:lingua_play/core/funcations/bloc_transformers.dart';
import 'package:lingua_play/core/funcations/level_estimator.dart';
import 'package:lingua_play/core/funcations/preference_utils.dart';
import 'package:lingua_play/core/funcations/translation.dart';
import 'package:lingua_play/core/repository/models/assessment.dart';
import 'package:lingua_play/core/repository/question_service.dart';
import 'package:lingua_play/core/repository/settings_repository.dart';
import 'package:lingua_play/core/repository/tests_repository.dart';

part 'assessment_event.dart';
part 'assessment_state.dart';

/// Section sizes of a full test.
class AssessmentPlan {
  const AssessmentPlan({
    required this.mcqMin,
    required this.mcqMax,
    required this.passages,
    required this.speakingTasks,
    required this.minutes,
  });
  final int mcqMin, mcqMax, passages, speakingTasks, minutes;

  static const placement = AssessmentPlan(
      mcqMin: 10, mcqMax: 16, passages: 3, speakingTasks: 2, minutes: 35);
  static const weekly = AssessmentPlan(
      mcqMin: 8, mcqMax: 12, passages: 2, speakingTasks: 1, minutes: 25);
}

/// The order a full test goes through.
const assessmentOrder = [
  Skill.grammar,
  Skill.vocabulary,
  Skill.reading,
  Skill.listening,
  Skill.writing,
  Skill.speaking,
];

/// Full adaptive test: grammar → vocabulary → reading → listening →
/// writing → speaking. Multiple-choice sections pick each next question
/// where the level estimate is least sure. Finished sections are saved, so
/// the learner can leave and continue later (within 3 days).
class AssessmentBloc extends Bloc<AssessmentEvent, AssessmentState> {
  AssessmentBloc(
    this.kind,
    this._questions,
    this._tests,
    this._settings,
    this._prefs,
  ) : super(AssessmentState(kind: kind)) {
    on<AssessmentOpened>(_onOpened, transformer: sequential());
    on<AssessmentStartPressed>(_onStart, transformer: sequential());
    on<AssessmentRestartPressed>((event, emit) {
      _prefs.clear(_progressKey);
      emit(state.copyWith(results: const []));
    });
    on<AssessmentMcqAnswered>(_onMcqAnswered, transformer: sequential());
    on<AssessmentSetAnswered>((event, emit) => emit(state.copyWith(
        setAnswers: {...state.setAnswers, event.questionId: event.picked})));
    on<AssessmentSetSubmitted>(_onSetSubmitted, transformer: sequential());
    on<AssessmentWritingSubmitted>(_onWriting, transformer: sequential());
    on<AssessmentSpeakingSubmitted>(_onSpeaking, transformer: sequential());
    on<AssessmentRetryPressed>(_onRetry, transformer: sequential());
    on<AssessmentSkipPressed>((event, emit) {
      final s = state.section;
      if (s == null) return null;
      return _complete(emit,
          SkillResult(skill: s, score: 0, correct: 0, total: 0, skipped: true));
    }, transformer: sequential());
  }

  final TestKind kind;
  final QuestionService _questions;
  final TestsRepository _tests;
  final SettingsRepository _settings;
  final PreferenceUtils _prefs;

  AssessmentPlan get plan => kind == TestKind.placement
      ? AssessmentPlan.placement
      : AssessmentPlan.weekly;

  LearningLanguage get _lang => _settings.current.lang;
  String get _progressKey => 'assessment_${kind.name}_${_lang.code}';

  // Working state that the screen doesn't show.
  double? _priorScore; // weekly: the last known level
  String? _previousLevel;
  LevelEstimator? _est;
  final _used = <String>{};
  final _pools = <String, List<McqItem>>{};
  final _grades = <ProductionGrade>[];
  int _speakingSeconds = 0;

  // ------------------------------------------------------------ start

  Future<void> _onOpened(
      AssessmentOpened event, Emitter<AssessmentState> emit) async {
    var results = const <SkillResult>[];
    final raw = _prefs.getString(_progressKey);
    if (raw != null) {
      try {
        final j = jsonDecode(raw) as Map<String, dynamic>;
        final started = DateTime.parse(j['started'] as String);
        if (DateTime.now().difference(started) > const Duration(days: 3)) {
          _prefs.clear(_progressKey);
        } else {
          results = [
            for (final r in j['results'] as List)
              SkillResult.fromJson(Map<String, dynamic>.from(r as Map))
          ];
        }
      } catch (_) {
        _prefs.clear(_progressKey);
      }
    }
    emit(state.copyWith(results: results));
    if (kind == TestKind.weekly) {
      try {
        final level = await _tests.myLevel();
        _priorScore = level?.score;
        _previousLevel = level?.level;
      } catch (_) {/* starts open-minded */}
    }
  }

  Future<void> _onStart(
      AssessmentStartPressed event, Emitter<AssessmentState> emit) async {
    emit(state.copyWith(started: true));
    await _enterSection(emit);
  }

  void _save() => _prefs.setString(
      _progressKey,
      jsonEncode({
        'started': DateTime.now().toIso8601String(),
        'results': state.results.map((r) => r.toJson()).toList(),
      }));

  /// Prior for a section: reading/listening lean on what grammar and
  /// vocabulary showed; a weekly test leans on the last level.
  LevelEstimator _estimatorFor(Skill s) {
    final done = state.results.where((r) => !r.skipped).toList();
    if (done.isNotEmpty && (s == Skill.reading || s == Skill.listening)) {
      return LevelEstimator.around(overallScore(done));
    }
    if (_priorScore != null) return LevelEstimator.around(_priorScore!);
    return LevelEstimator();
  }

  /// Level for writing/speaking tasks: what the learner has shown so far.
  String get _currentLevel {
    final done = state.results.where((r) => !r.skipped);
    if (done.isEmpty) return _previousLevel ?? 'B1';
    return cefrFromScore(overallScore(done));
  }

  Future<void> _enterSection(Emitter<AssessmentState> emit) async {
    final s = state.section;
    if (s == null) return _finish(emit);
    _grades.clear();
    _speakingSeconds = 0;
    emit(state.copyWith(
      item: () => null,
      set: () => null,
      task: () => null,
      setAnswers: const {},
      setsDone: 0,
      answered: 0,
      speakingDone: 0,
      error: '',
    ));
    switch (s) {
      case Skill.grammar || Skill.vocabulary:
        _est = _estimatorFor(s);
        // Fill every level's bank, then the other MCQ section's, meanwhile.
        _questions.prefetch(s, _lang).then((_) => _questions.prefetch(
            s == Skill.grammar ? Skill.vocabulary : Skill.grammar, _lang));
        await _nextMcq(emit);
      case Skill.reading || Skill.listening:
        _est = _estimatorFor(s);
        await _nextSet(emit);
      case Skill.writing || Skill.speaking:
        await _loadTask(emit, s, _currentLevel);
    }
  }

  Future<void> _complete(
      Emitter<AssessmentState> emit, SkillResult result) async {
    emit(state.copyWith(results: [
      ...state.results.where((r) => r.skill != result.skill),
      result,
    ]));
    _save();
    await _enterSection(emit);
  }

  SkillResult _objectiveResult(Skill skill) => SkillResult(
      skill: skill,
      score: _est!.score,
      correct: _est!.correct,
      total: _est!.answered);

  // ------------------------------------------------------------ MCQ

  Future<McqItem?> _take(Skill skill, int level) async {
    final key = '${skill.name}-$level';
    var pool = _pools[key]?.where((i) => !_used.contains(i.id)).toList() ?? [];
    if (pool.isEmpty) {
      pool = await _questions.mcq(skill, cefrLevels[level], _lang,
          want: 4, exclude: _used);
      _pools[key] = pool;
    }
    return pool.isEmpty ? null : pool.first;
  }

  Future<void> _nextMcq(Emitter<AssessmentState> emit) async {
    final est = _est!;
    final skill = state.section!;
    if (est.isDone(minItems: plan.mcqMin, maxItems: plan.mcqMax)) {
      return _complete(emit, _objectiveResult(skill));
    }
    emit(state.copyWith(loading: true, answered: est.answered));
    try {
      final target = est.nextLevel();
      // The best level first, then its neighbours.
      final order = [target, target - 1, target + 1, target - 2, target + 2]
          .where((l) => l >= 0 && l < LevelEstimator.levels);
      McqItem? item;
      Object? lastError;
      for (final l in order) {
        try {
          item = await _take(skill, l);
        } catch (e) {
          lastError = e;
        }
        if (item != null) break;
      }
      if (item == null) {
        throw lastError ?? Exception(AppStrings.testsNoQuestions.trans);
      }
      _used.add(item.id);
      emit(state.copyWith(loading: false, item: () => item));
    } catch (e) {
      emit(state.copyWith(loading: false, error: '$e'));
    }
  }

  Future<void> _onMcqAnswered(
      AssessmentMcqAnswered event, Emitter<AssessmentState> emit) async {
    final item = state.item;
    if (item == null || _est == null) return;
    _est!.update(item.levelIndex, event.picked == item.answer);
    _questions.markSeen([item.id]);
    // A moment to see the pick before the next question.
    await Future<void>.delayed(const Duration(milliseconds: 280));
    await _nextMcq(emit);
  }

  // ------------------------------------------------------------ passages

  Future<void> _nextSet(Emitter<AssessmentState> emit) async {
    final skill = state.section!;
    if (state.setsDone >= plan.passages) {
      return _complete(emit, _objectiveResult(skill));
    }
    emit(state.copyWith(loading: true, set: () => null, setAnswers: const {}));
    try {
      final level = _est!.nextLevel();
      final set = await _questions.passage(skill, cefrLevels[level], _lang,
          exclude: _used);
      _used.add(set.id);
      emit(state.copyWith(loading: false, set: () => set));
    } catch (e) {
      emit(state.copyWith(loading: false, error: '$e'));
    }
  }

  Future<void> _onSetSubmitted(
      AssessmentSetSubmitted event, Emitter<AssessmentState> emit) async {
    final set = state.set;
    if (set == null || !state.allSetAnswered) return;
    for (final q in set.questions) {
      _est!.update(set.levelIndex, state.setAnswers[q.id] == q.answer);
    }
    _questions.markSeen([set.id]);
    emit(state.copyWith(setsDone: state.setsDone + 1));
    await _nextSet(emit);
  }

  // ------------------------------------------------------------ production

  /// Built-in English tasks; for other languages the AI writes one (and it
  /// is kept in the shared bank).
  Future<void> _loadTask(Emitter<AssessmentState> emit, Skill s, String level,
      {int variant = -1}) async {
    if (_lang == LearningLanguage.en) {
      final t = _questions.builtInTask(s, level, variant: variant);
      emit(state.copyWith(task: () => t));
      return;
    }
    emit(state.copyWith(loading: true));
    try {
      final t = await _questions.task(s, level, _lang, generalStyle(s));
      emit(state.copyWith(loading: false, task: () => t));
    } catch (e) {
      emit(state.copyWith(loading: false, error: '$e'));
    }
  }

  Future<void> _onWriting(
      AssessmentWritingSubmitted event, Emitter<AssessmentState> emit) async {
    final task = state.task;
    if (task == null) return;
    emit(state.copyWith(grading: true));
    try {
      final g = await _questions.gradeWriting(task, event.text, _lang);
      emit(state.copyWith(grading: false));
      await _complete(
          emit,
          SkillResult(
              skill: Skill.writing,
              score: g.score,
              correct: 0,
              total: 1,
              grade: g));
    } catch (e) {
      emit(state.copyWith(
          grading: false,
          notice: AppStrings.testsGradeFailed.transNamed({'error': '$e'}),
          noticeId: state.noticeId + 1));
    }
  }

  Future<void> _onSpeaking(
      AssessmentSpeakingSubmitted event, Emitter<AssessmentState> emit) async {
    final task = state.task;
    if (task == null) return;
    emit(state.copyWith(grading: true));
    try {
      final g = await _questions.gradeSpeaking(
          task, event.transcript, event.seconds, _lang);
      _grades.add(g);
      _speakingSeconds += event.seconds;
      if (_grades.length < plan.speakingTasks) {
        // The next prompt, a little harder or easier depending on this one.
        emit(state.copyWith(grading: false, speakingDone: _grades.length));
        final next = cefrFromScore((g.score + 0.3).clamp(0, 5.9));
        await _loadTask(emit, Skill.speaking, next, variant: 1);
        return;
      }
      final avg =
          _grades.map((g) => g.score).reduce((a, b) => a + b) / _grades.length;
      // Show the verdict closest to the average.
      final closest = (_grades.toList()
            ..sort((a, b) =>
                (a.score - avg).abs().compareTo((b.score - avg).abs())))
          .first;
      emit(state.copyWith(grading: false));
      await _complete(
          emit,
          SkillResult(
              skill: Skill.speaking,
              score: avg,
              correct: _speakingSeconds,
              total: _grades.length,
              grade: closest));
    } catch (e) {
      emit(state.copyWith(
          grading: false,
          notice: AppStrings.testsRateFailed.transNamed({'error': '$e'}),
          noticeId: state.noticeId + 1));
    }
  }

  // ------------------------------------------------------------ errors

  Future<void> _onRetry(
      AssessmentRetryPressed event, Emitter<AssessmentState> emit) async {
    emit(state.copyWith(error: ''));
    final s = state.section;
    if (s == null) return _finish(emit);
    if (!s.isObjective) return _loadTask(emit, s, _currentLevel);
    if (s == Skill.reading || s == Skill.listening) return _nextSet(emit);
    return _nextMcq(emit);
  }

  // ------------------------------------------------------------ finish

  Future<void> _finish(Emitter<AssessmentState> emit) async {
    if (state.finishing) return;
    emit(state.copyWith(finishing: true, error: ''));
    final result = AssessmentResult(
      kind: kind,
      skills: [
        for (final s in assessmentOrder)
          ...state.results.where((r) => r.skill == s),
      ],
      date: DateTime.now(),
      previousLevel: _previousLevel,
    );
    try {
      await _tests.saveFull(result);
      _prefs.clear(_progressKey);
      emit(state.copyWith(result: () => result));
    } catch (e) {
      emit(state.copyWith(
          finishing: false,
          error: AppStrings.testsSaveFailed.transNamed({'error': '$e'})));
    }
  }
}
