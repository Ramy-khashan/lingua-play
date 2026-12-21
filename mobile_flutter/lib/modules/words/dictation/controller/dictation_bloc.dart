import 'dart:math';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lingua_play/core/constants/app_constant.dart';
import 'package:lingua_play/core/constants/app_enum.dart';
import 'package:lingua_play/core/funcations/text_utils.dart';
import 'package:lingua_play/core/repository/models/models.dart';
import 'package:lingua_play/core/repository/voice_service.dart';
import 'package:lingua_play/core/repository/words_repository.dart';

part 'dictation_event.dart';
part 'dictation_state.dart';

/// Listen to a sentence the learner met before (from the saved words) and
/// type it; each word is marked right or wrong.
class DictationBloc extends Bloc<DictationEvent, DictationState> {
  DictationBloc(this._words, this._tts, {Random? random})
      : _rnd = random ?? Random(),
        super(const DictationState()) {
    on<DictationStarted>(_onStarted);
    on<DictationPlayed>((event, emit) => _play(slow: event.slow));
    on<DictationChecked>(_onChecked);
    on<DictationNextPressed>((event, emit) {
      emit(state.next());
      _play();
    });
  }

  final WordsRepository _words;
  final TtsService _tts;
  final Random _rnd;

  static const length = 10;

  /// A sentence counts as right from this similarity up.
  static const passMark = 0.8;

  Future<void> _onStarted(
      DictationStarted event, Emitter<DictationState> emit) async {
    emit(state.copyWith(status: RequestStatus.loading, error: ''));
    try {
      emit(DictationState(
          status: RequestStatus.success,
          items: sentences(await _words.all(), _rnd)));
      _play();
    } catch (e) {
      emit(state.copyWith(status: RequestStatus.failed, error: '$e'));
    }
  }

  void _play({bool slow = false}) {
    final s = state.current;
    if (s != null) _tts.speak(s, rate: slow ? 0.28 : null);
  }

  void _onChecked(DictationChecked event, Emitter<DictationState> emit) {
    final target = state.current;
    if (target == null || state.checked) return;
    final score = similarityScore(target, event.text);
    final good = score >= passMark;
    emit(state.copyWith(
      marks: matchWords(target, event.text),
      score: score,
      good: state.good + (good ? 1 : 0),
    ));
    if (good) _words.earn(Xp.dictationGood);
  }

  /// The sentences the words were saved from (or the word itself), short
  /// enough to type.
  static List<String> sentences(List<SavedWord> words, Random rnd) => (words
          .map((w) => w.context ?? w.lemma)
          .where((s) => s.split(' ').length <= 18)
          .toSet()
          .toList()
        ..shuffle(rnd))
      .take(length)
      .toList();
}
