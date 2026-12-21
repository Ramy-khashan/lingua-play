part of 'welcome_bloc.dart';

class WelcomeState extends Equatable {
  const WelcomeState({
    this.name = '',
    this.error = '',
    this.status = RequestStatus.init,
    this.goMain = false,
  });

  final String name;
  final String error;
  final RequestStatus status;
  final bool goMain;

  /// The database is missing the level columns (migration not run).
  bool get needsMigration =>
      error.contains('cefr_level') ||
      error.contains('column') ||
      error.contains('42703');

  WelcomeState copyWith({
    String? name,
    String? error,
    RequestStatus? status,
    bool? goMain,
  }) =>
      WelcomeState(
        name: name ?? this.name,
        error: error ?? this.error,
        status: status ?? this.status,
        goMain: goMain ?? this.goMain,
      );

  @override
  List<Object> get props => [name, error, status, goMain];
}
