import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lingua_play/core/constants/app_enum.dart';
import 'package:lingua_play/core/constants/exam_styles.dart';
import 'package:lingua_play/core/constants/languages.dart';
import 'package:lingua_play/core/funcations/bloc_transformers.dart';
import 'package:lingua_play/core/repository/models/assessment.dart';
import 'package:lingua_play/core/repository/question_service.dart';
import 'package:lingua_play/core/repository/settings_repository.dart';
import 'package:lingua_play/core/repository/tests_repository.dart';

part 'practice_event.dart';
part 'practice_state.dart';

/// A short practice test in one exam format at one level, with answers
/// and notes shown right away, then a summary.
class PracticeBloc extends Bloc<PracticeEvent, PracticeState> {
  PracticeBloc(this.args, this._questions, this._tests, this._settings)
      : super(const PracticeState()) {
    on<PracticeStarted>((event, emit) => _load(emit),
        transformer: sequential());
    on<PracticeMcqAnswered>(_onMcqAnswered);
    on<PracticeNextPressed>(_onNext, transformer: sequential());
    on<PracticeSetAnswered>((event, emit) => emit(state.copyWith(
        answers: {...state.answers, event.questionId: event.picked})));
    on<PracticeSetChecked>(_onSetChecked);
    on<PracticeNextSetPressed>(_onNextSet, transformer: sequential());
    on<PracticeWritingSubmitted>(
        (event, emit) => _grade(
            emit,
            () => _questions.gradeWriting(state.task!, event.text, _lang,
                style: args.style.id)),
        transformer: sequential());
    on<PracticeSpeakingSubmitted>(
        (event, emit) => _grade(
            emit,
            () => _questions.gradeSpeaking(
                state.task!, event.transcript, event.seconds, _lang)),
        transformer: sequential());
  }

  final PracticeArgs args;
  final QuestionService _questions;
  final TestsRepository _tests;
  final SettingsRepository _settings;

  static const mcqCount = 10;
  static const setCount = 2;

  Skill get skill => args.style.skill;
  LearningLanguage get _lang => _settings.current.lang;
  final _used = <String>{};

  Future<void> _load(Emitter<PracticeState> emit) async {
    emit(state.copyWith(status: RequestStatus.loading, error: ''));
    try {
      switch (skill) {
        case Skill.grammar || Skill.vocabulary:
          final items = (await _questions.mcq(skill, args.level, _lang,
                  style: args.style, want: mcqCount, exclude: _used))
              .take(mcqCount)
              .toList();
          _used.addAll(items.map((i) => i.id));
          emit(state.copyWith(items: items, index: 0, picked: -1));
        case Skill.reading || Skill.listening:
          final set = await _questions.passage(skill, args.level, _lang,
              style: args.style, exclude: _used);
          _used.add(set.id);
          emit(state.copyWith(
              set: () => set, answers: const {}, revealed: false));
        case Skill.writing || Skill.speaking:
          final task =
              await _questions.task(skill, args.level, _lang, args.style);
          emit(state.copyWith(task: () => task));
      }
      emit(state.copyWith(status: RequestStatus.success));
    } catch (e) {
      emit(state.copyWith(status: RequestStatus.failed, error: '$e'));
    }
  }

  // ---- multiple choice

  void _onMcqAnswered(PracticeMcqAnswered event, Emitter<PracticeState> emit) {
    if (state.picked >= 0 || state.index >= state.items.length) return;
    final item = state.items[state.index];
    _questions.markSeen([item.id]);
    emit(state.copyWith(
      picked: event.picked,
      total: state.total + 1,
      correct: state.correct + (event.picked == item.answer ? 1 : 0),
    ));
  }

  Future<void> _onNext(
      PracticeNextPressed event, Emitter<PracticeState> emit) async {
    if (state.index + 1 >= state.items.length) return _finish(emit);
    emit(state.copyWith(index: state.index + 1, picked: -1));
  }

  // ---- passages

  void _onSetChecked(PracticeSetChecked event, Emitter<PracticeState> emit) {
    final set = state.set;
    if (set == null || state.revealed || !state.allSetAnswered) return;
    var correct = 0;
    for (final q in set.questions) {
      if (state.answers[q.id] == q.answer) correct++;
    }
    _questions.markSeen([set.id]);
    emit(state.copyWith(
      revealed: true,
      setsDone: state.setsDone + 1,
      total: state.total + set.questions.length,
      correct: state.correct + correct,
    ));
  }

  Future<void> _onNextSet(
      PracticeNextSetPressed event, Emitter<PracticeState> emit) async {
    if (state.setsDone >= setCount) return _finish(emit);
    await _load(emit);
  }

  // ---- writing / speaking

  Future<void> _grade(Emitter<PracticeState> emit,
      Future<ProductionGrade> Function() grade) async {
    if (state.task == null || state.grading) return;
    emit(state.copyWith(grading: true));
    try {
      final g = await grade();
      emit(state.copyWith(grading: false, grade: () => g));
      await _finish(emit);
    } catch (e) {
      emit(state.copyWith(
          grading: false, notice: '$e', noticeId: state.noticeId + 1));
    }
  }

  // ---- summary

  /// Score on the 0..6 scale: writing/speaking are graded directly;
  /// multiple choice maps the hit rate onto the practised level's band.
  double get score {
    final g = state.grade;
    if (g != null) return g.score;
    final idx = cefrIndex(args.level);
    return (idx - 0.6 + state.ratio * 1.5).clamp(0, 5.99);
  }

  Future<void> _finish(Emitter<PracticeState> emit) async {
    emit(state.copyWith(done: true));
    final g = state.grade;
    try {
      await _tests.savePractice(
        skill: skill,
        style: args.style.id,
        level: args.level,
        score: score,
        details: {
          'correct': state.correct,
          'total': state.total,
          if (g != null) 'grade': g.toJson(),
        },
        passed: g != null || state.ratio >= 0.6,
      );
    } catch (_) {/* practice results are nice to have */}
  }
}
