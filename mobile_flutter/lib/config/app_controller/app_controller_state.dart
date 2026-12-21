part of 'app_controller_bloc.dart';

class AppControllerState extends Equatable {
  const AppControllerState({required this.settings});
  final AppSettings settings;

  @override
  List<Object> get props => [settings];
}
