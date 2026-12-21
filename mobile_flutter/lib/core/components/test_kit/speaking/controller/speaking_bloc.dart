import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lingua_play/core/repository/settings_repository.dart';
import 'package:lingua_play/core/repository/voice_service.dart';

part 'speaking_event.dart';
part 'speaking_state.dart';

/// Records a spoken answer. Several recordings (the learner may pause and
/// tap again) are joined into one answer; a clock counts speaking time.
class SpeakingBloc extends Bloc<SpeakingEvent, SpeakingState> {
  SpeakingBloc(this._speech, this._settings) : super(const SpeakingState()) {
    on<SpeakingRecordPressed>(_onRecord);
    on<SpeakingStopPressed>((event, emit) => _speech.stop());
    on<SpeakingResetPressed>((event, emit) => emit(const SpeakingState()));
    on<_SpeakingTicked>(
        (event, emit) => emit(state.copyWith(seconds: state.seconds + 1)));
    on<_SpeakingHeard>((event, emit) => emit(state.copyWith(live: event.text)));
  }

  final SpeechService _speech;
  final SettingsRepository _settings;
  Timer? _timer;

  Future<void> _onRecord(
      SpeakingRecordPressed event, Emitter<SpeakingState> emit) async {
    if (state.recording) return;
    emit(state.copyWith(recording: true, live: '', error: ''));
    _timer = Timer.periodic(
        const Duration(seconds: 1), (_) => add(const _SpeakingTicked()));
    var parts = state.parts;
    var error = '';
    try {
      final heard = await _speech.listenContinuous(
        _settings.current.lang,
        maxDuration: const Duration(seconds: 150),
        onText: (t) {
          if (!isClosed) add(_SpeakingHeard(t));
        },
      );
      if (heard.trim().isNotEmpty) parts = [...parts, heard.trim()];
    } catch (e) {
      error = '$e';
    } finally {
      _timer?.cancel();
    }
    if (!isClosed) {
      emit(state.copyWith(
          recording: false, live: '', parts: parts, error: error));
    }
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    if (state.recording) _speech.stop();
    return super.close();
  }
}
