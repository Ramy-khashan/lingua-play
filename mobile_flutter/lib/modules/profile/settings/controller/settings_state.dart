part of 'settings_bloc.dart';

class SettingsState extends Equatable {
  const SettingsState({
    required this.settings,
    this.levelError = false,
    this.signingOut = false,
  });

  final AppSettings settings;

  /// The level picked by hand couldn't be saved.
  final bool levelError;
  final bool signingOut;

  SettingsState copyWith({
    AppSettings? settings,
    bool? levelError,
    bool? signingOut,
  }) =>
      SettingsState(
        settings: settings ?? this.settings,
        levelError: levelError ?? this.levelError,
        signingOut: signingOut ?? this.signingOut,
      );

  @override
  List<Object> get props => [settings, levelError, signingOut];
}
