part of 'shadowing_bloc.dart';

sealed class ShadowingEvent extends Equatable {
  const ShadowingEvent();

  @override
  List<Object> get props => [];
}

final class ShadowingRecordPressed extends ShadowingEvent {
  const ShadowingRecordPressed();
}

final class ShadowingStopPressed extends ShadowingEvent {
  const ShadowingStopPressed();
}

final class _ShadowingLevel extends ShadowingEvent {
  const _ShadowingLevel(this.level);
  final double level;

  @override
  List<Object> get props => [level];
}

final class _ShadowingHeard extends ShadowingEvent {
  const _ShadowingHeard(this.text);
  final String text;

  @override
  List<Object> get props => [text];
}
