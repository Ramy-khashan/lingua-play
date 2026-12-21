import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lingua_play/core/constants/app_enum.dart';
import 'package:lingua_play/core/funcations/bloc_transformers.dart';
import 'package:lingua_play/core/funcations/srs.dart';
import 'package:lingua_play/core/repository/models/models.dart';
import 'package:lingua_play/core/repository/words_repository.dart';

part 'review_event.dart';
part 'review_state.dart';

/// Flashcards for the words that are due: flip, then say how well you
/// remembered. Forgotten words come back at the end of the session.
class ReviewBloc extends Bloc<ReviewEvent, ReviewState> {
  ReviewBloc(this._words) : super(const ReviewState()) {
    on<ReviewStarted>(_onStarted);
    on<ReviewFlipped>((event, emit) => emit(state.copyWith(flipped: true)));
    on<ReviewGraded>(_onGraded, transformer: sequential());
  }

  final WordsRepository _words;

  Future<void> _onStarted(
      ReviewStarted event, Emitter<ReviewState> emit) async {
    emit(state.copyWith(status: RequestStatus.loading, error: ''));
    try {
      final due = await _words.due();
      due.shuffle();
      emit(state.copyWith(status: RequestStatus.success, queue: due));
    } catch (e) {
      emit(state.copyWith(status: RequestStatus.failed, error: '$e'));
    }
  }

  Future<void> _onGraded(ReviewGraded event, Emitter<ReviewState> emit) async {
    final word = state.current;
    if (word == null || !state.flipped) return;
    final again = event.grade == ReviewGrade.again;
    emit(state.copyWith(
      queue: again ? [...state.queue, word] : null,
      index: state.index + 1,
      flipped: false,
      done: state.done + 1,
      forgot: state.forgot + (again ? 1 : 0),
    ));
    try {
      await _words.grade(word, event.grade);
    } catch (_) {/* graded again next session */}
  }

  @override
  Future<void> close() {
    if (state.done > 0) _words.reviewed();
    return super.close();
  }
}
