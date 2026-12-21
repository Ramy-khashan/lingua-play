part of 'splash_bloc.dart';

class SplashState extends Equatable {
  const SplashState({this.route = '', this.error = ''});

  /// Where to go next; empty while checking.
  final String route;

  /// Why the level couldn't load (shown on the welcome screen).
  final String error;

  @override
  List<Object> get props => [route, error];
}
