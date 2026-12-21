part of 'shadowing_bloc.dart';

class ShadowingState extends Equatable {
  const ShadowingState({
    this.heard = '',
    this.listening = false,
    this.score = -1,
    this.error = '',
    this.levels = const [],
  });

  /// What the recogniser heard so far.
  final String heard;
  final bool listening;

  /// 0..1 after a try, -1 before.
  final double score;
  final String error;

  /// Recent input levels, newest last.
  final List<double> levels;

  bool get scored => score >= 0;

  ShadowingState copyWith({
    String? heard,
    bool? listening,
    double? score,
    String? error,
    List<double>? levels,
  }) =>
      ShadowingState(
        heard: heard ?? this.heard,
        listening: listening ?? this.listening,
        score: score ?? this.score,
        error: error ?? this.error,
        levels: levels ?? this.levels,
      );

  @override
  List<Object> get props => [heard, listening, score, error, levels];
}
