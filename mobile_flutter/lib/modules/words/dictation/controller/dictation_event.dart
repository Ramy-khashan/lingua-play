part of 'dictation_bloc.dart';

sealed class DictationEvent extends Equatable {
  const DictationEvent();

  @override
  List<Object> get props => [];
}

final class DictationStarted extends DictationEvent {
  const DictationStarted();
}

/// Hear the sentence again (slowly when [slow]).
final class DictationPlayed extends DictationEvent {
  const DictationPlayed({this.slow = false});
  final bool slow;

  @override
  List<Object> get props => [slow];
}

final class DictationChecked extends DictationEvent {
  const DictationChecked(this.text);
  final String text;

  @override
  List<Object> get props => [text];
}

final class DictationNextPressed extends DictationEvent {
  const DictationNextPressed();
}
