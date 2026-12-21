part of 'sign_in_bloc.dart';

sealed class SignInEvent extends Equatable {
  const SignInEvent();

  @override
  List<Object> get props => [];
}

final class SignInModeToggled extends SignInEvent {
  const SignInModeToggled();
}

final class SignInObscureToggled extends SignInEvent {
  const SignInObscureToggled();
}

final class SignInSubmitted extends SignInEvent {
  const SignInSubmitted();
}

final class SignInNoticeConsumed extends SignInEvent {
  const SignInNoticeConsumed();
}
