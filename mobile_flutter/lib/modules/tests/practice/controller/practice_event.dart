part of 'practice_bloc.dart';

sealed class PracticeEvent extends Equatable {
  const PracticeEvent();

  @override
  List<Object> get props => [];
}

/// Loads the questions (also "Try again").
final class PracticeStarted extends PracticeEvent {
  const PracticeStarted();
}

final class PracticeMcqAnswered extends PracticeEvent {
  const PracticeMcqAnswered(this.picked);
  final int picked;

  @override
  List<Object> get props => [picked];
}

/// Next question, or the summary after the last one.
final class PracticeNextPressed extends PracticeEvent {
  const PracticeNextPressed();
}

final class PracticeSetAnswered extends PracticeEvent {
  const PracticeSetAnswered(this.questionId, this.picked);
  final String questionId;
  final int picked;

  @override
  List<Object> get props => [questionId, picked];
}

/// Shows right and wrong answers for the text.
final class PracticeSetChecked extends PracticeEvent {
  const PracticeSetChecked();
}

/// Next text, or the summary after the last one.
final class PracticeNextSetPressed extends PracticeEvent {
  const PracticeNextSetPressed();
}

final class PracticeWritingSubmitted extends PracticeEvent {
  const PracticeWritingSubmitted(this.text);
  final String text;

  @override
  List<Object> get props => [text];
}

final class PracticeSpeakingSubmitted extends PracticeEvent {
  const PracticeSpeakingSubmitted(this.transcript, this.seconds);
  final String transcript;
  final int seconds;

  @override
  List<Object> get props => [transcript, seconds];
}
