import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lingua_play/core/constants/app_enum.dart';
import 'package:lingua_play/core/constants/storage_key.dart';
import 'package:lingua_play/core/funcations/preference_utils.dart';
import 'package:lingua_play/core/repository/repository.dart';
import 'package:lingua_play/core/repository/settings_repository.dart';

part 'welcome_event.dart';
part 'welcome_state.dart';

/// After sign-in, a learner with no level is asked to take the placement test.
class WelcomeBloc extends Bloc<WelcomeEvent, WelcomeState> {
  WelcomeBloc(this._repo, this._settings, this._prefs, {String error = ''})
      : super(WelcomeState(error: error)) {
    on<WelcomeStarted>(_onStarted);
    on<WelcomeLevelChecked>(_onCheck);
    on<WelcomeLaterPressed>(_onLater);
  }

  final Repository _repo;
  final SettingsRepository _settings;
  final PreferenceUtils _prefs;

  Future<void> _onStarted(
      WelcomeStarted event, Emitter<WelcomeState> emit) async {
    try {
      emit(state.copyWith(name: await _repo.myName()));
    } catch (_) {/* the greeting works without a name */}
  }

  /// After a retry or after the test screen closes.
  Future<void> _onCheck(
      WelcomeLevelChecked event, Emitter<WelcomeState> emit) async {
    emit(state.copyWith(status: RequestStatus.loading));
    try {
      final info = await _repo.myLevel(_settings.current.lang.code);
      if (info != null) _settings.setLevel(info.level);
      emit(state.copyWith(
          status: RequestStatus.success, error: '', goMain: info != null));
    } catch (e) {
      emit(state.copyWith(status: RequestStatus.failed, error: '$e'));
    }
  }

  void _onLater(WelcomeLaterPressed event, Emitter<WelcomeState> emit) {
    _prefs.setBool(StorageKeys.placementLater, true);
    emit(state.copyWith(goMain: true));
  }
}
