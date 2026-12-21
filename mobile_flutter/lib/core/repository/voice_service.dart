import 'dart:async';

import 'package:flutter_tts/flutter_tts.dart';
import 'package:speech_to_text/speech_to_text.dart';

import 'package:lingua_play/core/constants/languages.dart';
import 'package:lingua_play/core/constants/app_strings.dart';
import 'package:lingua_play/core/funcations/translation.dart';

/// Text-to-speech (app reads words/sentences aloud).
class TtsService {
  final FlutterTts _tts = FlutterTts();
  String? _lang;
  double _rate = 0.45;

  Future<void> configure(LearningLanguage lang, double rate) async {
    _rate = rate;
    if (_lang != lang.ttsLocale) {
      _lang = lang.ttsLocale;
      await _tts.setLanguage(lang.ttsLocale);
    }
    await _tts.setSpeechRate(rate);
    await _tts.awaitSpeakCompletion(true);
  }

  Future<void> speak(String text, {double? rate}) async {
    await _tts.stop();
    if (rate != null) await _tts.setSpeechRate(rate);
    await _tts.speak(text);
    if (rate != null) await _tts.setSpeechRate(_rate);
  }

  Future<void> stop() => _tts.stop();
}

/// Speech-to-text (shadowing / pronunciation practice).
class SpeechService {
  final SpeechToText _stt = SpeechToText();
  bool _ready = false;

  Future<bool> init() async {
    if (_ready) return true;
    _ready = await _stt.initialize(
      onError: (_) => _endSession(),
      onStatus: (s) {
        if (s == SpeechToText.doneStatus) _endSession();
      },
    );
    return _ready;
  }

  bool get isListening => _stt.isListening;

  /// Listens once; calls [onText] with partial results; completes with final text.
  Future<String> listenOnce(LearningLanguage lang,
      {required void Function(String) onText,
      Duration listenFor = const Duration(seconds: 20),
      Duration pauseFor = const Duration(seconds: 3)}) async {
    if (!await init()) {
      throw Exception(AppStrings.speechUnavailable.trans);
    }
    final done = Completer<String>();
    var last = '';
    await _stt.listen(
      listenOptions: SpeechListenOptions(
        localeId: lang.sttLocale,
        listenFor: listenFor,
        pauseFor: pauseFor,
        partialResults: true,
        cancelOnError: true,
      ),
      onResult: (r) {
        last = r.recognizedWords;
        onText(last);
        if (r.finalResult && !done.isCompleted) done.complete(last);
      },
    );
    // Safety net if no final result arrives.
    Future.delayed(listenFor + const Duration(seconds: 4), () {
      if (!done.isCompleted) done.complete(last);
    });
    return done.future;
  }

  // ---- continuous listening

  Completer<void>? _session;
  bool _stopRequested = false;

  void _endSession() {
    final s = _session;
    if (s != null && !s.isCompleted) s.complete();
  }

  /// Android's recognizer ends at the first short pause. This keeps
  /// listening across pauses (restarting the recognizer and joining the
  /// pieces) until [stop] is called, [maxDuration] passes, or [isComplete]
  /// says what was heard is enough.
  Future<String> listenContinuous(
    LearningLanguage lang, {
    required void Function(String) onText,
    Duration maxDuration = const Duration(seconds: 60),
    bool Function(String text)? isComplete,
    void Function(double level)? onLevel,
  }) async {
    if (!await init()) {
      throw Exception(AppStrings.speechUnavailable.trans);
    }
    _stopRequested = false;
    final parts = <String>[];
    var live = '';
    String all() => [...parts, if (live.isNotEmpty) live].join(' ').trim();
    final deadline = DateTime.now().add(maxDuration);
    var sessionId = 0;

    while (!_stopRequested) {
      final left = deadline.difference(DateTime.now());
      if (left <= const Duration(seconds: 1)) break;
      final id = ++sessionId;
      final session = _session = Completer<void>();
      live = '';
      try {
        await _stt.listen(
          listenOptions: SpeechListenOptions(
            localeId: lang.sttLocale,
            listenFor: left,
            pauseFor: const Duration(seconds: 10),
            partialResults: true,
            cancelOnError: false,
            listenMode: ListenMode.dictation,
          ),
          // Roughly -2..10 dB on Android → 0..1.
          onSoundLevelChange: onLevel == null
              ? null
              : (db) => onLevel(((db + 2) / 12).clamp(0.0, 1.0)),
          onResult: (r) {
            if (id != sessionId) return;
            live = r.recognizedWords;
            onText(all());
            if (r.finalResult) {
              if (live.trim().isNotEmpty) parts.add(live.trim());
              live = '';
              _endSession();
            }
          },
        );
      } catch (_) {
        _endSession();
      }
      await session.future
          .timeout(left + const Duration(seconds: 2), onTimeout: () {});
      sessionId++; // ignore late results from the finished session
      if (live.trim().isNotEmpty) parts.add(live.trim());
      live = '';
      onText(all());
      if (isComplete?.call(all()) ?? false) break;
      if (!_stopRequested) {
        await Future.delayed(const Duration(milliseconds: 200));
      }
    }
    if (_stt.isListening) await _stt.stop();
    return all();
  }

  /// Stops [listenOnce] / [listenContinuous].
  Future<void> stop() async {
    _stopRequested = true;
    await _stt.stop();
    _endSession();
  }
}
