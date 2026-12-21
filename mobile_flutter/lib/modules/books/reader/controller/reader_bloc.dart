import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lingua_play/core/constants/app_constant.dart';
import 'package:lingua_play/core/constants/app_enum.dart';
import 'package:lingua_play/core/funcations/book_text.dart';
import 'package:lingua_play/core/repository/activity_repository.dart';
import 'package:lingua_play/core/repository/books_service.dart';
import 'package:lingua_play/core/repository/data_bus.dart';
import 'package:lingua_play/core/repository/models/models.dart';
import 'package:lingua_play/core/repository/repository.dart';
import 'package:lingua_play/core/repository/voice_service.dart';

part 'reader_event.dart';
part 'reader_state.dart';

/// One open book: its text, where the learner is, reading aloud, and
/// saving the place and the reading time.
class ReaderBloc extends Bloc<ReaderEvent, ReaderState> {
  ReaderBloc(
    this.book,
    this._books,
    this._repo,
    this._activity,
    this._tts,
    this._bus,
  ) : super(const ReaderState()) {
    on<ReaderStarted>(_onStarted);
    on<ReaderPositionChanged>(_onPosition);
    on<ReaderReadAloudPressed>(_onReadAloud);
    on<ReaderStopPressed>((event, emit) {
      _tts.stop();
      emit(state.copyWith(speaking: -1));
    });
    on<_ReaderWordsChanged>((event, emit) => _loadSaved(emit));
    _wordsSub = _bus
        .on(DataTopic.words)
        .listen((_) => add(const _ReaderWordsChanged()));
  }

  final BookMeta book;
  final BooksService _books;
  final Repository _repo;
  final ActivityRepository _activity;
  final TtsService _tts;
  final DataBus _bus;

  final _clock = Stopwatch();
  Timer? _saveTimer;
  late final StreamSubscription<DataTopic> _wordsSub;
  int _saved = -1;

  /// Reading speed used for "time left" (a learner reads slower).
  static const wordsPerMinute = 160;

  Future<void> _onStarted(
      ReaderStarted event, Emitter<ReaderState> emit) async {
    emit(state.copyWith(status: RequestStatus.loading, error: ''));
    try {
      final paragraphs = await _books.loadParagraphs(book);
      BookProgress? progress;
      try {
        progress = await _repo.getBookProgress(book.key);
      } catch (_) {/* start from the top */}
      var words = 0;
      final before = <int>[];
      for (final p in paragraphs) {
        before.add(words);
        words += countWords(p);
      }
      final start = (progress?.paragraph ?? 0)
          .clamp(0, paragraphs.isEmpty ? 0 : paragraphs.length - 1);
      emit(state.copyWith(
        status: RequestStatus.success,
        paragraphs: paragraphs,
        headings: [for (final p in paragraphs) isHeading(p)],
        wordsBefore: before,
        totalWords: words,
        initialIndex: start,
        visible: start,
      ));
      _clock.start();
      await _loadSaved(emit);
      _saveTimer = Timer.periodic(const Duration(seconds: 8), (_) => _save());
      _save();
    } catch (e) {
      emit(state.copyWith(status: RequestStatus.failed, error: '$e'));
    }
  }

  void _onPosition(ReaderPositionChanged event, Emitter<ReaderState> emit) {
    final last = state.paragraphs.length - 1;
    if (last < 0) return;
    emit(state.copyWith(visible: event.index.clamp(0, last)));
  }

  Future<void> _onReadAloud(
      ReaderReadAloudPressed event, Emitter<ReaderState> emit) async {
    emit(state.copyWith(speaking: event.index));
    await _tts.speak(state.paragraphs[event.index]);
    if (state.speaking == event.index) emit(state.copyWith(speaking: -1));
  }

  /// Words the learner saved get a dotted underline in the text.
  Future<void> _loadSaved(Emitter<ReaderState> emit) async {
    try {
      final words = await _repo.listWords(book.lang);
      emit(state.copyWith(saved: {
        for (final w in words) ...[w.lemma.toLowerCase(), w.word.toLowerCase()]
      }));
    } catch (_) {/* underlines are a bonus */}
  }

  Future<void> _save() async {
    final total = state.paragraphs.length;
    if (total == 0 || state.visible == _saved) return;
    _saved = state.visible;
    try {
      await _repo.saveBookProgress(book, state.visible, total);
    } catch (_) {/* saved on the next tick */}
  }

  @override
  Future<void> close() async {
    _saveTimer?.cancel();
    _wordsSub.cancel();
    _tts.stop();
    _clock.stop();
    final minutes = _clock.elapsed.inMinutes;
    if (minutes > 0) {
      _activity.add(minutes: minutes, xp: minutes * Xp.perMinute);
    }
    _saved = -1;
    _save().then((_) => _bus.notify(DataTopic.books));
    return super.close();
  }
}
