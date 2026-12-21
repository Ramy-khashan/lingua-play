import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lingua_play/config/router/app_router_key.dart';
import 'package:lingua_play/core/constants/storage_key.dart';
import 'package:lingua_play/core/funcations/preference_utils.dart';
import 'package:lingua_play/core/repository/auth_repository.dart';
import 'package:lingua_play/core/repository/quick_translator.dart';
import 'package:lingua_play/core/repository/repository.dart';
import 'package:lingua_play/core/repository/settings_repository.dart';

part 'splash_event.dart';
part 'splash_state.dart';

/// Decides the first screen: sign in, pick languages, placement test or home.
class SplashBloc extends Bloc<SplashEvent, SplashState> {
  SplashBloc(
      this._auth, this._settings, this._repo, this._translator, this._prefs)
      : super(const SplashState()) {
    on<SplashStarted>(_onStarted);
  }

  final AuthRepository _auth;
  final SettingsRepository _settings;
  final Repository _repo;
  final QuickTranslator _translator;
  final PreferenceUtils _prefs;

  Future<void> _onStarted(
      SplashStarted event, Emitter<SplashState> emit) async {
    if (!_auth.hasSession) {
      return emit(const SplashState(route: AppRouterKeys.login));
    }
    final s = _settings.current;
    if (!s.onboarded) {
      return emit(const SplashState(route: AppRouterKeys.onBoarding));
    }
    // Start the offline dictionary download early (no-op once on the phone).
    _translator.prepare(s.lang.code, s.native.code);
    if (_prefs.getBool(StorageKeys.placementLater) ?? false) {
      return emit(const SplashState(route: AppRouterKeys.mainLayout));
    }
    try {
      final info = await _repo.myLevel(s.lang.code);
      if (info == null) {
        return emit(const SplashState(route: AppRouterKeys.welcome));
      }
      if (info.level != s.level) _settings.setLevel(info.level);
      emit(const SplashState(route: AppRouterKeys.mainLayout));
    } catch (e) {
      emit(SplashState(route: AppRouterKeys.welcome, error: '$e'));
    }
  }
}
