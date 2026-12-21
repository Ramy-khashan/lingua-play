import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lingua_play/core/constants/app_enum.dart';
import 'package:lingua_play/core/repository/data_bus.dart';
import 'package:lingua_play/core/repository/models/models.dart';
import 'package:lingua_play/core/repository/settings_repository.dart';
import 'package:lingua_play/core/repository/tests_repository.dart';

part 'tests_hub_event.dart';
part 'tests_hub_state.dart';

/// The Tests tab: full tests, practice formats at a chosen level, and the
/// learner's past tests.
class TestsHubBloc extends Bloc<TestsHubEvent, TestsHubState> {
  TestsHubBloc(this._tests, this._settings, DataBus bus)
      : super(TestsHubState(settingsLevel: _settings.current.level)) {
    on<TestsHubStarted>((event, emit) => _load(emit));
    on<TestsHubRefreshed>((event, emit) => _load(emit, quiet: true));
    on<TestsLevelPicked>(
        (event, emit) => emit(state.copyWith(picked: event.level)));
    on<_TestsHubLanguageChanged>((event, emit) {
      emit(TestsHubState(settingsLevel: _settings.current.level));
      return _load(emit);
    });

    _subs = [
      bus.on(DataTopic.tests).listen((_) => add(const TestsHubRefreshed())),
      _settings.changes
          .map((s) => s.lang)
          .distinct()
          .skip(1)
          .listen((_) => add(const _TestsHubLanguageChanged())),
    ];
  }

  final TestsRepository _tests;
  final SettingsRepository _settings;
  late final List<StreamSubscription<Object>> _subs;

  Future<void> _load(Emitter<TestsHubState> emit, {bool quiet = false}) async {
    if (!quiet || state.status != RequestStatus.success) {
      emit(state.copyWith(status: RequestStatus.loading, error: ''));
    }
    try {
      final results =
          await Future.wait<Object?>([_tests.myLevel(), _tests.history()]);
      emit(state.copyWith(
        status: RequestStatus.success,
        myLevel: () => results[0] as LevelInfo?,
        history: results[1]! as List<TestRecord>,
        settingsLevel: _settings.current.level,
      ));
    } catch (e) {
      emit(state.copyWith(status: RequestStatus.failed, error: '$e'));
    }
  }

  @override
  Future<void> close() {
    for (final s in _subs) {
      s.cancel();
    }
    return super.close();
  }
}
