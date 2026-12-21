part of 'settings_bloc.dart';

sealed class SettingsEvent extends Equatable {
  const SettingsEvent();

  @override
  List<Object> get props => [];
}

final class _SettingsUpdated extends SettingsEvent {
  const _SettingsUpdated(this.settings);
  final AppSettings settings;

  @override
  List<Object> get props => [settings];
}

final class SettingsLearningChanged extends SettingsEvent {
  const SettingsLearningChanged(this.lang);
  final LearningLanguage lang;

  @override
  List<Object> get props => [lang];
}

final class SettingsNativeChanged extends SettingsEvent {
  const SettingsNativeChanged(this.native);
  final NativeLanguage native;

  @override
  List<Object> get props => [native];
}

final class SettingsLevelChanged extends SettingsEvent {
  const SettingsLevelChanged(this.level);
  final String level;

  @override
  List<Object> get props => [level];
}

final class SettingsGoalChanged extends SettingsEvent {
  const SettingsGoalChanged(this.xp);
  final int xp;

  @override
  List<Object> get props => [xp];
}

final class SettingsTtsRateChanged extends SettingsEvent {
  const SettingsTtsRateChanged(this.rate);
  final double rate;

  @override
  List<Object> get props => [rate];
}

final class SettingsSubtitleModeChanged extends SettingsEvent {
  const SettingsSubtitleModeChanged(this.mode);
  final SubtitleMode mode;

  @override
  List<Object> get props => [mode];
}

final class SettingsAutoPauseChanged extends SettingsEvent {
  const SettingsAutoPauseChanged(this.on);
  final bool on;

  @override
  List<Object> get props => [on];
}

final class SettingsThemeChanged extends SettingsEvent {
  const SettingsThemeChanged(this.mode);
  final ThemeMode mode;

  @override
  List<Object> get props => [mode];
}

final class SettingsSignOutPressed extends SettingsEvent {
  const SettingsSignOutPressed();
}
