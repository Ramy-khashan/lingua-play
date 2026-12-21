part of 'assessment_bloc.dart';

class AssessmentState extends Equatable {
  const AssessmentState({
    required this.kind,
    this.started = false,
    this.results = const [],
    this.loading = false,
    this.error = '',
    this.item,
    this.set,
    this.setAnswers = const {},
    this.setsDone = 0,
    this.answered = 0,
    this.task,
    this.speakingDone = 0,
    this.grading = false,
    this.finishing = false,
    this.notice = '',
    this.noticeId = 0,
    this.result,
  });

  final TestKind kind;

  /// Past the intro.
  final bool started;

  /// Finished sections.
  final List<SkillResult> results;
  final bool loading;
  final String error;

  /// Current multiple-choice question.
  final McqItem? item;

  /// Current reading/listening set, the picks and how many sets are done.
  final PassageSet? set;
  final Map<String, int> setAnswers;
  final int setsDone;

  /// Questions answered in the current multiple-choice section.
  final int answered;

  /// Current writing/speaking task and spoken answers already graded.
  final ProductionTask? task;
  final int speakingDone;
  final bool grading;
  final bool finishing;

  /// A message to show once (grading failed); [noticeId] changes each time.
  final String notice;
  final int noticeId;

  /// Set when the test is saved.
  final AssessmentResult? result;

  /// The first section not finished yet (null = all done).
  Skill? get section {
    for (final s in assessmentOrder) {
      if (!results.any((r) => r.skill == s)) return s;
    }
    return null;
  }

  bool isDone(Skill s) => results.any((r) => r.skill == s);

  bool get allSetAnswered =>
      set != null && set!.questions.every((q) => setAnswers.containsKey(q.id));

  AssessmentState copyWith({
    bool? started,
    List<SkillResult>? results,
    bool? loading,
    String? error,
    McqItem? Function()? item,
    PassageSet? Function()? set,
    Map<String, int>? setAnswers,
    int? setsDone,
    int? answered,
    ProductionTask? Function()? task,
    int? speakingDone,
    bool? grading,
    bool? finishing,
    String? notice,
    int? noticeId,
    AssessmentResult? Function()? result,
  }) =>
      AssessmentState(
        kind: kind,
        started: started ?? this.started,
        results: results ?? this.results,
        loading: loading ?? this.loading,
        error: error ?? this.error,
        item: item != null ? item() : this.item,
        set: set != null ? set() : this.set,
        setAnswers: setAnswers ?? this.setAnswers,
        setsDone: setsDone ?? this.setsDone,
        answered: answered ?? this.answered,
        task: task != null ? task() : this.task,
        speakingDone: speakingDone ?? this.speakingDone,
        grading: grading ?? this.grading,
        finishing: finishing ?? this.finishing,
        notice: notice ?? this.notice,
        noticeId: noticeId ?? this.noticeId,
        result: result != null ? result() : this.result,
      );

  @override
  List<Object?> get props => [
        kind,
        started,
        results,
        loading,
        error,
        item?.id,
        set?.id,
        setAnswers,
        setsDone,
        answered,
        task,
        speakingDone,
        grading,
        finishing,
        notice,
        noticeId,
        result,
      ];
}
