part of 'speaking_bloc.dart';

class SpeakingState extends Equatable {
  const SpeakingState({
    this.parts = const [],
    this.live = '',
    this.recording = false,
    this.seconds = 0,
    this.error = '',
  });

  /// What each finished recording heard.
  final List<String> parts;

  /// What the recording in progress has heard so far.
  final String live;
  final bool recording;
  final int seconds;
  final String error;

  /// The whole answer so far.
  String get text => [...parts, if (live.isNotEmpty) live].join(' ').trim();

  bool get canSubmit =>
      !recording && text.split(' ').where((w) => w.isNotEmpty).length >= 3;

  SpeakingState copyWith({
    List<String>? parts,
    String? live,
    bool? recording,
    int? seconds,
    String? error,
  }) =>
      SpeakingState(
        parts: parts ?? this.parts,
        live: live ?? this.live,
        recording: recording ?? this.recording,
        seconds: seconds ?? this.seconds,
        error: error ?? this.error,
      );

  @override
  List<Object> get props => [parts, live, recording, seconds, error];
}
