part of 'review_bloc.dart';

class ReviewState extends Equatable {
  const ReviewState({
    this.status = RequestStatus.init,
    this.error = '',
    this.queue = const [],
    this.index = 0,
    this.flipped = false,
    this.done = 0,
    this.forgot = 0,
  });

  final RequestStatus status;
  final String error;

  /// Due words; forgotten ones are added again at the end.
  final List<SavedWord> queue;
  final int index;
  final bool flipped;

  /// Cards graded and how many of them were forgotten.
  final int done;
  final int forgot;

  SavedWord? get current => index < queue.length ? queue[index] : null;

  bool get finished => status == RequestStatus.success && current == null;

  double get progress =>
      queue.isEmpty ? 0 : (index / queue.length).clamp(0.0, 1.0);

  ReviewState copyWith({
    RequestStatus? status,
    String? error,
    List<SavedWord>? queue,
    int? index,
    bool? flipped,
    int? done,
    int? forgot,
  }) =>
      ReviewState(
        status: status ?? this.status,
        error: error ?? this.error,
        queue: queue ?? this.queue,
        index: index ?? this.index,
        flipped: flipped ?? this.flipped,
        done: done ?? this.done,
        forgot: forgot ?? this.forgot,
      );

  @override
  List<Object> get props =>
      [status, error, queue, index, flipped, done, forgot];
}
