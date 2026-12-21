import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lingua_play/core/constants/app_enum.dart';
import 'package:lingua_play/core/constants/languages.dart';
import 'package:lingua_play/core/repository/auth_repository.dart';
import 'package:lingua_play/core/repository/models/app_settings.dart';
import 'package:lingua_play/core/repository/quick_translator.dart';
import 'package:lingua_play/core/repository/settings_repository.dart';
import 'package:lingua_play/core/repository/tests_repository.dart';

part 'settings_event.dart';
part 'settings_state.dart';

/// Languages, level, daily goal, voice, video and theme. (The app's own
/// language is set on the localization, from the screen.)
class SettingsBloc extends Bloc<SettingsEvent, SettingsState> {
  SettingsBloc(this._settings, this._tests, this._translator, this._auth)
      : super(SettingsState(settings: _settings.current)) {
    on<_SettingsUpdated>(
        (event, emit) => emit(state.copyWith(settings: event.settings)));
    on<SettingsLearningChanged>((event, _) {
      _settings.setLang(event.lang);
      _translator.prepare(event.lang.code, _settings.current.native.code);
    });
    on<SettingsNativeChanged>((event, _) {
      _settings.setNative(event.native);
      _translator.prepare(_settings.current.lang.code, event.native.code);
    });
    on<SettingsLevelChanged>(_onLevel);
    on<SettingsGoalChanged>((event, _) => _settings.setGoal(event.xp));
    on<SettingsTtsRateChanged>((event, _) => _settings.setTtsRate(event.rate));
    on<SettingsSubtitleModeChanged>(
        (event, _) => _settings.setSubtitleMode(event.mode));
    on<SettingsAutoPauseChanged>(
        (event, _) => _settings.setAutoPause(event.on));
    on<SettingsThemeChanged>((event, _) => _settings.setTheme(event.mode));
    on<SettingsSignOutPressed>((event, emit) async {
      emit(state.copyWith(signingOut: true));
      try {
        await _auth.signOut();
      } catch (_) {
        emit(state.copyWith(signingOut: false));
      }
    });
    _sub = _settings.changes.listen((s) => add(_SettingsUpdated(s)));
  }

  final SettingsRepository _settings;
  final TestsRepository _tests;
  final QuickTranslator _translator;
  final AuthRepository _auth;
  late final StreamSubscription<AppSettings> _sub;

  Future<void> _onLevel(
      SettingsLevelChanged event, Emitter<SettingsState> emit) async {
    emit(state.copyWith(levelError: false));
    try {
      await _tests.setLevel(event.level);
    } catch (_) {
      emit(state.copyWith(levelError: true));
    }
  }

  @override
  Future<void> close() {
    _sub.cancel();
    return super.close();
  }
}
