part of 'speaking_bloc.dart';

sealed class SpeakingEvent extends Equatable {
  const SpeakingEvent();

  @override
  List<Object> get props => [];
}

final class SpeakingRecordPressed extends SpeakingEvent {
  const SpeakingRecordPressed();
}

final class SpeakingStopPressed extends SpeakingEvent {
  const SpeakingStopPressed();
}

final class SpeakingResetPressed extends SpeakingEvent {
  const SpeakingResetPressed();
}

final class _SpeakingTicked extends SpeakingEvent {
  const _SpeakingTicked();
}

final class _SpeakingHeard extends SpeakingEvent {
  const _SpeakingHeard(this.text);
  final String text;

  @override
  List<Object> get props => [text];
}
