import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lingua_play/core/constants/app_enum.dart';
import 'package:lingua_play/core/repository/data_bus.dart';
import 'package:lingua_play/core/repository/models/models.dart';
import 'package:lingua_play/core/repository/settings_repository.dart';
import 'package:lingua_play/core/repository/words_repository.dart';

part 'words_event.dart';
part 'words_state.dart';

/// All saved words: search, filter by review state, delete.
class WordsBloc extends Bloc<WordsEvent, WordsState> {
  WordsBloc(this._words, SettingsRepository settings, DataBus bus)
      : super(const WordsState()) {
    on<WordsStarted>((event, emit) => _load(emit));
    on<WordsRefreshed>((event, emit) => _load(emit, quiet: true));
    on<WordsQueryChanged>((event, emit) =>
        emit(state.copyWith(query: event.query.trim().toLowerCase())));
    on<WordsFilterChanged>(
        (event, emit) => emit(state.copyWith(filter: event.filter)));
    on<WordsDeleted>(_onDelete);
    _subs = [
      bus.on(DataTopic.words).listen((_) => add(const WordsRefreshed())),
      settings.changes
          .map((s) => s.lang)
          .distinct()
          .skip(1)
          .listen((_) => add(const WordsStarted())),
    ];
  }

  final WordsRepository _words;
  late final List<StreamSubscription<Object>> _subs;

  Future<void> _load(Emitter<WordsState> emit, {bool quiet = false}) async {
    if (!quiet || state.status != RequestStatus.success) {
      emit(state.copyWith(status: RequestStatus.loading, error: ''));
    }
    try {
      final list = await _words.all();
      emit(state.copyWith(status: RequestStatus.success, words: list));
    } catch (e) {
      emit(state.copyWith(status: RequestStatus.failed, error: '$e'));
    }
  }

  Future<void> _onDelete(WordsDeleted event, Emitter<WordsState> emit) async {
    final before = state.words;
    emit(state.copyWith(words: before.where((w) => w.id != event.id).toList()));
    try {
      await _words.delete(event.id);
    } catch (e) {
      emit(state.copyWith(words: before));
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
