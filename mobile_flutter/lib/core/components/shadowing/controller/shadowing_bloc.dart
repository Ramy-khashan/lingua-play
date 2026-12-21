import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lingua_play/core/constants/app_constant.dart';
import 'package:lingua_play/core/funcations/text_utils.dart';
import 'package:lingua_play/core/repository/activity_repository.dart';
import 'package:lingua_play/core/repository/settings_repository.dart';
import 'package:lingua_play/core/repository/voice_service.dart';

part 'shadowing_event.dart';
part 'shadowing_state.dart';

/// Say a sentence: a live waveform while listening, then a score and each
/// word marked right, close or missed.
class ShadowingBloc extends Bloc<ShadowingEvent, ShadowingState> {
  ShadowingBloc(this._speech, this._activity, this._settings,
      {required this.sentence})
      : super(ShadowingState(levels: List.filled(bars, 0))) {
    on<ShadowingRecordPressed>(_onRecord);
    on<ShadowingStopPressed>((event, emit) => _speech.stop());
    on<_ShadowingLevel>((event, emit) =>
        emit(state.copyWith(levels: [...state.levels.skip(1), event.level])));
    on<_ShadowingHeard>(
        (event, emit) => emit(state.copyWith(heard: event.text)));
  }

  final SpeechService _speech;
  final ActivityRepository _activity;
  final SettingsRepository _settings;
  final String sentence;

  static const bars = 28;
  bool _rewarded = false;

  Future<void> _onRecord(
      ShadowingRecordPressed event, Emitter<ShadowingState> emit) async {
    emit(ShadowingState(listening: true, levels: List.filled(bars, 0)));
    try {
      final expected = wordsOf(sentence).length;
      final text = await _speech.listenContinuous(
        _settings.current.lang,
        // Time to read the sentence slowly, with room for false starts.
        maxDuration:
            Duration(seconds: (expected * 1.5 + 12).clamp(15, 60).round()),
        // Finish by itself once the whole sentence was said.
        isComplete: (t) {
          final m = matchWords(sentence, t);
          return m.isNotEmpty &&
              (m.every((x) => x) || (m.last && wordsOf(t).length >= expected));
        },
        onLevel: (v) {
          if (!isClosed) add(_ShadowingLevel(v));
        },
        onText: (t) {
          if (!isClosed) add(_ShadowingHeard(t));
        },
      );
      final score = similarityScore(sentence, text);
      emit(state.copyWith(heard: text, score: score));
      if (score >= 0.7 && !_rewarded) {
        _rewarded = true;
        _activity.add(xp: Xp.shadowingGood);
      }
    } catch (e) {
      emit(state.copyWith(error: '$e'));
    } finally {
      emit(state.copyWith(listening: false, levels: List.filled(bars, 0)));
    }
  }

  @override
  Future<void> close() {
    _speech.stop();
    return super.close();
  }
}
