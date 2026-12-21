import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lingua_play/core/constants/app_enum.dart';
import 'package:lingua_play/core/constants/languages.dart';
import 'package:lingua_play/core/repository/models/app_settings.dart';
import 'package:lingua_play/core/repository/settings_repository.dart';

part 'app_controller_event.dart';
part 'app_controller_state.dart';

/// App-wide settings (theme, languages, reader prefs) for every screen.
class AppControllerBloc extends Bloc<AppControllerEvent, AppControllerState> {
  AppControllerBloc(this._settings)
      : super(AppControllerState(settings: _settings.current)) {
    on<AppSettingsUpdated>(
        (event, emit) => emit(AppControllerState(settings: event.settings)));
    on<AppThemeModeChanged>((event, _) => _settings.setTheme(event.mode));
    on<AppLanguagesChosen>((event, _) {
      _settings.setLang(event.learn);
      _settings.setNative(event.native);
    });
    on<AppReaderStyleChanged>(_onReaderStyle);
    _sub = _settings.changes.listen((s) => add(AppSettingsUpdated(s)));
  }

  final SettingsRepository _settings;
  late final StreamSubscription<AppSettings> _sub;

  void _onReaderStyle(
      AppReaderStyleChanged event, Emitter<AppControllerState> _) {
    if (event.theme != null) _settings.setReaderTheme(event.theme!);
    if (event.fontSize != null) _settings.setFont(event.fontSize!);
    if (event.lineHeight != null) {
      _settings.setReaderLineHeight(event.lineHeight!);
    }
    if (event.margins != null) _settings.setReaderMargins(event.margins!);
    if (event.brightness != null) {
      _settings.setReaderBrightness(event.brightness!);
    }
  }

  @override
  Future<void> close() {
    _sub.cancel();
    return super.close();
  }
}
