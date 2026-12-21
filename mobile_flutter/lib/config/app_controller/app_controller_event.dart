part of 'app_controller_bloc.dart';

sealed class AppControllerEvent extends Equatable {
  const AppControllerEvent();

  @override
  List<Object> get props => [];
}

final class AppSettingsUpdated extends AppControllerEvent {
  const AppSettingsUpdated(this.settings);
  final AppSettings settings;

  @override
  List<Object> get props => [settings];
}

final class AppThemeModeChanged extends AppControllerEvent {
  const AppThemeModeChanged(this.mode);
  final ThemeMode mode;

  @override
  List<Object> get props => [mode];
}

final class AppLanguagesChosen extends AppControllerEvent {
  const AppLanguagesChosen({required this.native, required this.learn});
  final NativeLanguage native;
  final LearningLanguage learn;

  @override
  List<Object> get props => [native, learn];
}

/// Any of the book reader's comfort settings; null fields stay as they are.
final class AppReaderStyleChanged extends AppControllerEvent {
  const AppReaderStyleChanged({
    this.theme,
    this.fontSize,
    this.lineHeight,
    this.margins,
    this.brightness,
  });

  final ReaderTheme? theme;
  final double? fontSize;
  final double? lineHeight;
  final double? margins;
  final double? brightness;

  @override
  List<Object> get props => [
        theme ?? '',
        fontSize ?? -1,
        lineHeight ?? -1,
        margins ?? -1,
        brightness ?? -1,
      ];
}
