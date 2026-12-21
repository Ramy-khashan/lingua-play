import 'dart:math';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lingua_play/core/constants/app_constant.dart';
import 'package:lingua_play/core/constants/app_enum.dart';
import 'package:lingua_play/core/repository/models/models.dart';
import 'package:lingua_play/core/repository/voice_service.dart';
import 'package:lingua_play/core/repository/words_repository.dart';

part 'quiz_event.dart';
part 'quiz_state.dart';

/// Ten multiple-choice questions from the saved words, weaker words first:
/// pick the meaning of a word, or the word for a meaning.
class QuizBloc extends Bloc<QuizEvent, QuizState> {
  QuizBloc(this._words, this._tts, {Random? random})
      : _rnd = random ?? Random(),
        super(const QuizState()) {
    on<QuizStarted>(_onStarted);
    on<QuizAnswered>(_onAnswered);
    on<QuizNextPressed>((event, emit) =>
        emit(state.copyWith(index: state.index + 1, picked: -1)));
    on<QuizRestarted>((event, emit) => emit(QuizState(
        status: RequestStatus.success, questions: build(_pool, _rnd))));
  }

  final WordsRepository _words;
  final TtsService _tts;
  final Random _rnd;
  List<SavedWord> _pool = const [];

  static const length = 10;

  Future<void> _onStarted(QuizStarted event, Emitter<QuizState> emit) async {
    emit(state.copyWith(status: RequestStatus.loading, error: ''));
    try {
      _pool = await _words.all();
      emit(QuizState(
          status: RequestStatus.success, questions: build(_pool, _rnd)));
    } catch (e) {
      emit(state.copyWith(status: RequestStatus.failed, error: '$e'));
    }
  }

  void _onAnswered(QuizAnswered event, Emitter<QuizState> emit) {
    final q = state.current;
    if (q == null || state.picked >= 0) return;
    final right = event.option == q.correct;
    emit(state.copyWith(
        picked: event.option, score: state.score + (right ? 1 : 0)));
    if (right) _words.earn(Xp.quizCorrect);
    if (!q.reverse) _tts.speak(q.word.lemma);
  }

  /// Needs four words with a meaning; empty when there aren't enough.
  static List<QuizQuestion> build(List<SavedWord> all, Random rnd) {
    final pool = all.where((w) => (w.meaningAr ?? '').isNotEmpty).toList();
    if (pool.length < 4) return const [];
    pool.sort((a, b) => a.intervalDays.compareTo(b.intervalDays));
    final picked = (pool.take(30).toList()..shuffle(rnd)).take(length);
    return [
      for (final w in picked) _question(w, pool, rnd),
    ];
  }

  static QuizQuestion _question(SavedWord w, List<SavedWord> pool, Random rnd) {
    final reverse = rnd.nextBool();
    final others =
        (pool.where((o) => o.id != w.id).toList()..shuffle(rnd)).take(3);
    final options = [w, ...others]..shuffle(rnd);
    return QuizQuestion(
      word: w,
      options: [for (final o in options) reverse ? o.lemma : o.meaningAr!],
      correct: options.indexOf(w),
      reverse: reverse,
    );
  }
}
