import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lingua_play/core/constants/app_constant.dart';
import 'package:lingua_play/core/constants/app_enum.dart';
import 'package:lingua_play/core/repository/activity_repository.dart';
import 'package:lingua_play/core/repository/ai_tutor.dart';
import 'package:lingua_play/core/repository/data_bus.dart';
import 'package:lingua_play/core/repository/models/models.dart';
import 'package:lingua_play/core/repository/quick_translator.dart';
import 'package:lingua_play/core/repository/repository.dart';
import 'package:lingua_play/core/repository/settings_repository.dart';

part 'word_card_event.dart';
part 'word_card_state.dart';

/// The meaning of one tapped word: a quick on-device guess first, then the
/// AI's meaning in context, and saving it to the learner's words.
class WordCardBloc extends Bloc<WordCardEvent, WordCardState> {
  WordCardBloc(
    this._quick,
    this._tutor,
    this._repo,
    this._settings,
    this._activity,
    this._bus, {
    required this.word,
    required this.sentence,
    required this.sourceType,
    this.sourceTitle,
  }) : super(const WordCardState()) {
    on<WordCardStarted>(_onStarted);
    on<_WordCardQuickArrived>(
        (event, emit) => emit(state.copyWith(quick: event.meaning)));
    on<WordCardSavePressed>(_onSave);
    on<WordCardNoticeConsumed>(
        (event, emit) => emit(state.copyWith(notice: WordNotice.none)));
  }

  final QuickTranslator _quick;
  final AiTutor _tutor;
  final Repository _repo;
  final SettingsRepository _settings;
  final ActivityRepository _activity;
  final DataBus _bus;

  final String word;
  final String sentence;
  final String sourceType;
  final String? sourceTitle;

  Future<void> _onStarted(
      WordCardStarted event, Emitter<WordCardState> emit) async {
    emit(state.copyWith(status: RequestStatus.loading, error: ''));
    final s = _settings.current;
    _quick.translate(word, s.lang.code, s.native.code).then((q) {
      if (isClosed || q == null || q.toLowerCase() == word.toLowerCase()) {
        return;
      }
      add(_WordCardQuickArrived(q));
    }).catchError((_) {});
    try {
      final entry = await _tutor.lookupWord(word, sentence, s.lang);
      emit(state.copyWith(status: RequestStatus.success, entry: entry));
      final saved = await _repo.isSaved(s.lang.code, entry.lemma);
      emit(state.copyWith(saved: saved));
    } catch (e) {
      if (state.entry == null) {
        emit(state.copyWith(status: RequestStatus.failed, error: '$e'));
      }
    }
  }

  Future<void> _onSave(
      WordCardSavePressed event, Emitter<WordCardState> emit) async {
    final entry = state.entry;
    if (entry == null || state.saving) return;
    emit(state.copyWith(saving: true));
    try {
      final added = await _repo.saveWord(
        lang: _settings.current.lang.code,
        entry: entry,
        context: sentence,
        sourceType: sourceType,
        sourceTitle: sourceTitle,
      );
      if (added) {
        _activity.add(xp: Xp.saveWord, words: 1);
        _bus.notify(DataTopic.words);
      }
      emit(state.copyWith(
          saving: false,
          saved: true,
          notice: added ? WordNotice.saved : WordNotice.already));
    } catch (e) {
      emit(state.copyWith(
          saving: false, notice: WordNotice.failed, error: '$e'));
    }
  }
}
