import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lingua_play/core/constants/languages.dart';
import 'package:lingua_play/core/repository/voice_service.dart';

part 'listening_event.dart';
part 'listening_state.dart';

/// Reads a listening script aloud, turn by turn (speaker labels like
/// "Emma:" are skipped), at a pace that suits its level. Limited plays.
class ListeningBloc extends Bloc<ListeningEvent, ListeningState> {
  ListeningBloc(this._tts,
      {required this.script, required this.level, this.maxPlays = 2})
      : super(const ListeningState()) {
    on<ListeningPlayPressed>(_onPlay);
  }

  final TtsService _tts;
  final String script;
  final String level;
  final int maxPlays;

  static final _label =
      RegExp(r"(^|\s)([A-Z][A-Za-z'.]{0,20}( [A-Z][a-z]+)?):\s");

  /// The spoken turns, without the speakers' names.
  List<String> get turns => script
      .replaceAllMapped(_label, (m) => '\n')
      .split('\n')
      .map((t) => t.trim())
      .where((t) => t.isNotEmpty)
      .toList();

  double get _rate => switch (cefrIndex(level)) {
        0 => 0.38,
        1 => 0.42,
        2 => 0.47,
        _ => 0.52,
      };

  Future<void> _onPlay(
      ListeningPlayPressed event, Emitter<ListeningState> emit) async {
    if (state.playing || state.plays >= maxPlays) return;
    emit(ListeningState(plays: state.plays + 1, playing: true));
    for (final t in turns) {
      if (isClosed) return;
      await _tts.speak(t, rate: _rate);
      await Future<void>.delayed(const Duration(milliseconds: 350));
    }
    if (!isClosed) emit(state.copyWith(playing: false));
  }

  @override
  Future<void> close() {
    _tts.stop();
    return super.close();
  }
}
