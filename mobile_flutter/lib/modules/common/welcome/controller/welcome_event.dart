part of 'welcome_bloc.dart';

sealed class WelcomeEvent extends Equatable {
  const WelcomeEvent();

  @override
  List<Object> get props => [];
}

final class WelcomeStarted extends WelcomeEvent {
  const WelcomeStarted();
}

final class WelcomeLevelChecked extends WelcomeEvent {
  const WelcomeLevelChecked();
}

final class WelcomeLaterPressed extends WelcomeEvent {
  const WelcomeLaterPressed();
}
