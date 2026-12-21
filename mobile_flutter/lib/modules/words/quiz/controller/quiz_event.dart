part of 'quiz_bloc.dart';

sealed class QuizEvent extends Equatable {
  const QuizEvent();

  @override
  List<Object> get props => [];
}

final class QuizStarted extends QuizEvent {
  const QuizStarted();
}

final class QuizAnswered extends QuizEvent {
  const QuizAnswered(this.option);
  final int option;

  @override
  List<Object> get props => [option];
}

final class QuizNextPressed extends QuizEvent {
  const QuizNextPressed();
}

/// A new set of questions.
final class QuizRestarted extends QuizEvent {
  const QuizRestarted();
}
