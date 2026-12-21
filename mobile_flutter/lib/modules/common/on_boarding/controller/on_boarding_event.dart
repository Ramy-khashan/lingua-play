part of 'on_boarding_bloc.dart';

sealed class OnBoardingEvent extends Equatable {
  const OnBoardingEvent();

  @override
  List<Object> get props => [];
}

final class OnBoardingStepChanged extends OnBoardingEvent {
  const OnBoardingStepChanged(this.step);
  final int step;

  @override
  List<Object> get props => [step];
}

final class OnBoardingNativePicked extends OnBoardingEvent {
  const OnBoardingNativePicked(this.language);
  final NativeLanguage language;

  @override
  List<Object> get props => [language];
}

final class OnBoardingLearnPicked extends OnBoardingEvent {
  const OnBoardingLearnPicked(this.language);
  final LearningLanguage language;

  @override
  List<Object> get props => [language];
}

final class OnBoardingFinished extends OnBoardingEvent {
  const OnBoardingFinished();
}
