import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lingua_play/core/constants/languages.dart';
import 'package:lingua_play/core/repository/quick_translator.dart';
import 'package:lingua_play/core/repository/settings_repository.dart';

part 'on_boarding_event.dart';
part 'on_boarding_state.dart';

/// First launch: which language you speak, which one you learn.
class OnBoardingBloc extends Bloc<OnBoardingEvent, OnBoardingState> {
  OnBoardingBloc(this._settings, this._translator)
      : super(OnBoardingState(
            native: _settings.current.native, learn: _settings.current.lang)) {
    on<OnBoardingStepChanged>(
        (event, emit) => emit(state.copyWith(step: event.step)));
    on<OnBoardingNativePicked>(
        (event, emit) => emit(state.copyWith(native: event.language)));
    on<OnBoardingLearnPicked>(
        (event, emit) => emit(state.copyWith(learn: event.language)));
    on<OnBoardingFinished>(_onFinished);
  }

  final SettingsRepository _settings;
  final QuickTranslator _translator;

  void _onFinished(OnBoardingFinished event, Emitter<OnBoardingState> emit) {
    if (state.sameLanguage) return;
    _settings.setLang(state.learn);
    _settings.setNative(state.native); // marks onboarding as done
    _translator.prepare(state.learn.code, state.native.code);
    emit(state.copyWith(done: true));
  }
}
