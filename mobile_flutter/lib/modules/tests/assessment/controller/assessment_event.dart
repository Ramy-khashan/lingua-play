part of 'assessment_bloc.dart';

sealed class AssessmentEvent extends Equatable {
  const AssessmentEvent();

  @override
  List<Object> get props => [];
}

/// Loads saved progress (and, for a weekly test, the last level).
final class AssessmentOpened extends AssessmentEvent {
  const AssessmentOpened();
}

final class AssessmentStartPressed extends AssessmentEvent {
  const AssessmentStartPressed();
}

/// Drops saved progress and starts from the first section.
final class AssessmentRestartPressed extends AssessmentEvent {
  const AssessmentRestartPressed();
}

final class AssessmentMcqAnswered extends AssessmentEvent {
  const AssessmentMcqAnswered(this.picked);
  final int picked;

  @override
  List<Object> get props => [picked];
}

final class AssessmentSetAnswered extends AssessmentEvent {
  const AssessmentSetAnswered(this.questionId, this.picked);
  final String questionId;
  final int picked;

  @override
  List<Object> get props => [questionId, picked];
}

final class AssessmentSetSubmitted extends AssessmentEvent {
  const AssessmentSetSubmitted();
}

final class AssessmentWritingSubmitted extends AssessmentEvent {
  const AssessmentWritingSubmitted(this.text);
  final String text;

  @override
  List<Object> get props => [text];
}

final class AssessmentSpeakingSubmitted extends AssessmentEvent {
  const AssessmentSpeakingSubmitted(this.transcript, this.seconds);
  final String transcript;
  final int seconds;

  @override
  List<Object> get props => [transcript, seconds];
}

final class AssessmentRetryPressed extends AssessmentEvent {
  const AssessmentRetryPressed();
}

/// Skips the current section (the level is worked out from the rest).
final class AssessmentSkipPressed extends AssessmentEvent {
  const AssessmentSkipPressed();
}
