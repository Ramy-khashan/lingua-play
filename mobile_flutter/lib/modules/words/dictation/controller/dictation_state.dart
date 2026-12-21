part of 'dictation_bloc.dart';

class DictationState extends Equatable {
  const DictationState({
    this.status = RequestStatus.init,
    this.error = '',
    this.items = const [],
    this.index = 0,
    this.marks = const [],
    this.score = -1,
    this.good = 0,
  });

  final RequestStatus status;
  final String error;
  final List<String> items;
  final int index;

  /// Per word of the sentence: typed right or not (after checking).
  final List<bool> marks;

  /// 0..1 similarity of the answer; -1 = not checked yet.
  final double score;

  /// Sentences typed well enough.
  final int good;

  String? get current => index < items.length ? items[index] : null;

  bool get checked => score >= 0;

  bool get noWords => status == RequestStatus.success && items.isEmpty;

  bool get finished =>
      status == RequestStatus.success &&
      items.isNotEmpty &&
      index >= items.length;

  DictationState next() => DictationState(
      status: status, items: items, index: index + 1, good: good);

  DictationState copyWith({
    RequestStatus? status,
    String? error,
    List<bool>? marks,
    double? score,
    int? good,
  }) =>
      DictationState(
        status: status ?? this.status,
        error: error ?? this.error,
        items: items,
        index: index,
        marks: marks ?? this.marks,
        score: score ?? this.score,
        good: good ?? this.good,
      );

  @override
  List<Object> get props => [status, error, items, index, marks, score, good];
}
