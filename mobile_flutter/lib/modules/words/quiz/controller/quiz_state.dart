part of 'quiz_bloc.dart';

class QuizQuestion extends Equatable {
  const QuizQuestion({
    required this.word,
    required this.options,
    required this.correct,
    required this.reverse,
  });

  final SavedWord word;
  final List<String> options;
  final int correct;

  /// false: the word is shown, pick its meaning. true: the meaning is
  /// shown, pick the word.
  final bool reverse;

  @override
  List<Object> get props => [word.id, options, correct, reverse];
}

class QuizState extends Equatable {
  const QuizState({
    this.status = RequestStatus.init,
    this.error = '',
    this.questions = const [],
    this.index = 0,
    this.picked = -1,
    this.score = 0,
  });

  final RequestStatus status;
  final String error;
  final List<QuizQuestion> questions;
  final int index;

  /// Chosen option for the current question; -1 = not answered yet.
  final int picked;
  final int score;

  QuizQuestion? get current =>
      index < questions.length ? questions[index] : null;

  bool get tooFewWords => status == RequestStatus.success && questions.isEmpty;

  bool get finished =>
      status == RequestStatus.success &&
      questions.isNotEmpty &&
      index >= questions.length;

  bool get isLast => index == questions.length - 1;

  QuizState copyWith({
    RequestStatus? status,
    String? error,
    int? index,
    int? picked,
    int? score,
  }) =>
      QuizState(
        status: status ?? this.status,
        error: error ?? this.error,
        questions: questions,
        index: index ?? this.index,
        picked: picked ?? this.picked,
        score: score ?? this.score,
      );

  @override
  List<Object> get props => [status, error, questions, index, picked, score];
}
