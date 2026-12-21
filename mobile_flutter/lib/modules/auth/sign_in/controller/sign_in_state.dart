part of 'sign_in_bloc.dart';

class SignInState extends Equatable {
  const SignInState({
    this.isSignUp = false,
    this.obscure = true,
    this.status = RequestStatus.init,
    this.notice = '',
    this.rawNotice = '',
  });

  final bool isSignUp;
  final bool obscure;
  final RequestStatus status;

  /// A translation key to show once.
  final String notice;

  /// A server message to show once, as is.
  final String rawNotice;

  bool get busy => status == RequestStatus.loading;

  SignInState copyWith({
    bool? isSignUp,
    bool? obscure,
    RequestStatus? status,
    String? notice,
    String? rawNotice,
  }) =>
      SignInState(
        isSignUp: isSignUp ?? this.isSignUp,
        obscure: obscure ?? this.obscure,
        status: status ?? this.status,
        notice: notice ?? this.notice,
        rawNotice: rawNotice ?? this.rawNotice,
      );

  @override
  List<Object> get props => [isSignUp, obscure, status, notice, rawNotice];
}
