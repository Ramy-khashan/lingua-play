part of 'practice_bloc.dart';

class PracticeState extends Equatable {
  const PracticeState({
    this.status = RequestStatus.init,
    this.error = '',
    this.items = const [],
    this.index = 0,
    this.picked = -1,
    this.correct = 0,
    this.total = 0,
    this.set,
    this.answers = const {},
    this.revealed = false,
    this.setsDone = 0,
    this.task,
    this.grade,
    this.grading = false,
    this.done = false,
    this.notice = '',
    this.noticeId = 0,
  });

  final RequestStatus status;
  final String error;

  /// Multiple choice: the questions, the current one and its pick (-1 =
  /// not answered yet).
  final List<McqItem> items;
  final int index;
  final int picked;

  /// Right answers out of answered, across the whole practice.
  final int correct;
  final int total;

  /// Reading/listening: the text, the picks, whether they're checked.
  final PassageSet? set;
  final Map<String, int> answers;
  final bool revealed;
  final int setsDone;

  /// Writing/speaking: the task and the AI's verdict.
  final ProductionTask? task;
  final ProductionGrade? grade;
  final bool grading;

  /// Showing the summary.
  final bool done;

  /// A message to show once (grading failed); [noticeId] changes each time.
  final String notice;
  final int noticeId;

  double get ratio => total == 0 ? 0 : correct / total;

  bool get allSetAnswered =>
      set != null && set!.questions.every((q) => answers.containsKey(q.id));

  PracticeState copyWith({
    RequestStatus? status,
    String? error,
    List<McqItem>? items,
    int? index,
    int? picked,
    int? correct,
    int? total,
    PassageSet? Function()? set,
    Map<String, int>? answers,
    bool? revealed,
    int? setsDone,
    ProductionTask? Function()? task,
    ProductionGrade? Function()? grade,
    bool? grading,
    bool? done,
    String? notice,
    int? noticeId,
  }) =>
      PracticeState(
        status: status ?? this.status,
        error: error ?? this.error,
        items: items ?? this.items,
        index: index ?? this.index,
        picked: picked ?? this.picked,
        correct: correct ?? this.correct,
        total: total ?? this.total,
        set: set != null ? set() : this.set,
        answers: answers ?? this.answers,
        revealed: revealed ?? this.revealed,
        setsDone: setsDone ?? this.setsDone,
        task: task != null ? task() : this.task,
        grade: grade != null ? grade() : this.grade,
        grading: grading ?? this.grading,
        done: done ?? this.done,
        notice: notice ?? this.notice,
        noticeId: noticeId ?? this.noticeId,
      );

  @override
  List<Object?> get props => [
        status,
        error,
        items,
        index,
        picked,
        correct,
        total,
        set?.id,
        answers,
        revealed,
        setsDone,
        task,
        grade,
        grading,
        done,
        notice,
        noticeId,
      ];
}
