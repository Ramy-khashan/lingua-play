part of 'on_boarding_bloc.dart';

class OnBoardingState extends Equatable {
  const OnBoardingState({
    required this.native,
    required this.learn,
    this.step = 0,
    this.done = false,
  });

  final int step;
  final NativeLanguage native;
  final LearningLanguage learn;
  final bool done;

  bool get sameLanguage => learn.code == native.code;

  OnBoardingState copyWith({
    int? step,
    NativeLanguage? native,
    LearningLanguage? learn,
    bool? done,
  }) =>
      OnBoardingState(
        step: step ?? this.step,
        native: native ?? this.native,
        learn: learn ?? this.learn,
        done: done ?? this.done,
      );

  @override
  List<Object> get props => [step, native, learn, done];
}
