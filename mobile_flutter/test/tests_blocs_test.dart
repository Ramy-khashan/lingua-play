import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lingua_play/core/constants/app_enum.dart';
import 'package:lingua_play/core/constants/exam_styles.dart';
import 'package:lingua_play/core/constants/languages.dart';
import 'package:lingua_play/core/funcations/preference_utils.dart';
import 'package:lingua_play/core/repository/models/assessment.dart';
import 'package:lingua_play/core/repository/models/models.dart';
import 'package:lingua_play/core/repository/question_service.dart';
import 'package:lingua_play/core/repository/settings_repository.dart';
import 'package:lingua_play/core/repository/tests_repository.dart';
import 'package:lingua_play/modules/tests/assessment/controller/assessment_bloc.dart';
import 'package:lingua_play/modules/tests/practice/controller/practice_bloc.dart';

/// Answer is always option 0; ids never repeat.
class _FakeQuestions implements QuestionService {
  int _n = 0;
  final seen = <String>[];

  @override
  Future<List<McqItem>> mcq(Skill skill, String level, LearningLanguage lang,
          {ExamStyle? style,
          int want = 4,
          Set<String> exclude = const {}}) async =>
      [
        for (var i = 0; i < want; i++)
          McqItem(
              id: 'q${_n++}',
              level: level,
              prompt: 'p',
              options: const ['a', 'b', 'c', 'd'],
              answer: 0)
      ];

  @override
  Future<void> prefetch(Skill skill, LearningLanguage lang,
      {int want = 6}) async {}

  @override
  Future<PassageSet> passage(Skill skill, String level, LearningLanguage lang,
          {ExamStyle? style, Set<String> exclude = const {}}) async =>
      PassageSet(
        id: 's${_n++}',
        skill: skill,
        level: level,
        title: 't',
        text: 'text',
        questions: [
          for (var i = 0; i < 2; i++)
            McqItem(
                id: 'sq${_n++}',
                level: level,
                prompt: 'p',
                options: const ['a', 'b'],
                answer: 0)
        ],
      );

  @override
  ProductionTask builtInTask(Skill skill, String level, {int variant = -1}) =>
      ProductionTask(
          skill: skill, level: level, instructions: 'Do it', minWords: 10);

  @override
  Future<ProductionTask> task(Skill skill, String level, LearningLanguage lang,
          ExamStyle st) async =>
      builtInTask(skill, level);

  static const grade =
      ProductionGrade(level: 'B1', score: 2.5, criteria: {}, feedbackAr: 'ok');

  @override
  Future<ProductionGrade> gradeWriting(
          ProductionTask t, String text, LearningLanguage lang,
          {String? style}) async =>
      grade;

  @override
  Future<ProductionGrade> gradeSpeaking(ProductionTask t, String transcript,
          int seconds, LearningLanguage lang) async =>
      grade;

  @override
  void markSeen(Iterable<String> ids) => seen.addAll(ids);

  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

class _FakeTests implements TestsRepository {
  AssessmentResult? saved;
  final practice = <double>[];

  @override
  Future<LevelInfo?> myLevel() async => null;

  @override
  Future<void> saveFull(AssessmentResult result) async => saved = result;

  @override
  Future<void> savePractice({
    required Skill skill,
    required String style,
    required String level,
    required double score,
    required Map<String, dynamic> details,
    required bool passed,
  }) async =>
      practice.add(score);

  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

void main() {
  late SettingsRepository settings;
  late _FakeQuestions questions;
  late _FakeTests tests;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await PreferenceUtils.init();
    await PreferenceUtils().clearAll(); // the instance outlives each test
    settings = SettingsRepository(PreferenceUtils());
    questions = _FakeQuestions();
    tests = _FakeTests();
  });

  AssessmentBloc full(TestKind kind) =>
      AssessmentBloc(kind, questions, tests, settings, PreferenceUtils())
        ..add(const AssessmentOpened());

  Future<AssessmentState> until(
          AssessmentBloc b, bool Function(AssessmentState) test) =>
      b.stream.firstWhere(test).timeout(const Duration(seconds: 20));

  group('full test', () {
    test('skipping every section still saves a result', () async {
      final b = full(TestKind.placement)..add(const AssessmentStartPressed());
      for (final s in assessmentOrder) {
        await until(b, (st) => st.section == s && !st.loading);
        b.add(const AssessmentSkipPressed());
      }
      final st = await until(b, (st) => st.result != null);
      expect(st.result!.skills.every((r) => r.skipped), isTrue);
      expect(tests.saved, isNotNull);
      await b.close();
    });

    test('all-right grammar answers end high, and progress is kept', () async {
      final b = full(TestKind.weekly)..add(const AssessmentStartPressed());
      var st = await until(b, (st) => st.item != null);
      while (st.section == Skill.grammar) {
        final id = st.item!.id;
        b.add(const AssessmentMcqAnswered(0));
        st = await until(
            b,
            (n) =>
                n.section != Skill.grammar ||
                (n.item != null && n.item!.id != id && !n.loading));
      }
      final grammar = st.results.firstWhere((r) => r.skill == Skill.grammar);
      expect(grammar.correct, grammar.total);
      expect(
          grammar.total,
          inInclusiveRange(
              AssessmentPlan.weekly.mcqMin, AssessmentPlan.weekly.mcqMax));
      expect(grammar.score, greaterThan(3.5));
      await b.close();

      // A new visit continues after grammar.
      final again = full(TestKind.weekly);
      final restored = await until(again, (s) => s.results.isNotEmpty);
      expect(restored.section, Skill.vocabulary);
      await again.close();
    });

    test('reading needs every answer, then moves on', () async {
      final b = full(TestKind.weekly)..add(const AssessmentStartPressed());
      await until(b, (st) => st.section == Skill.grammar && !st.loading);
      b.add(const AssessmentSkipPressed());
      await until(b, (st) => st.section == Skill.vocabulary && !st.loading);
      b.add(const AssessmentSkipPressed());
      var st = await until(b, (st) => st.set != null);
      final first = st.set!;
      b.add(AssessmentSetAnswered(first.questions[0].id, 0));
      await Future<void>.delayed(const Duration(milliseconds: 20));
      b.add(const AssessmentSetSubmitted()); // ignored: one unanswered
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(b.state.setsDone, 0);
      b.add(AssessmentSetAnswered(first.questions[1].id, 1));
      await until(b, (s) => s.allSetAnswered);
      b.add(const AssessmentSetSubmitted());
      st = await until(b, (s) => s.set != null && s.set!.id != first.id);
      expect(st.setsDone, 1);
      expect(questions.seen, contains(first.id));
      await b.close();
    });

    test('placement asks two speaking questions', () async {
      final b = full(TestKind.placement)..add(const AssessmentStartPressed());
      for (final s in assessmentOrder.take(4)) {
        await until(b, (st) => st.section == s && !st.loading);
        b.add(const AssessmentSkipPressed());
      }
      await until(b, (st) => st.section == Skill.writing && st.task != null);
      b.add(const AssessmentWritingSubmitted('some text'));
      await until(b, (st) => st.section == Skill.speaking && st.task != null);
      b.add(const AssessmentSpeakingSubmitted('one two three', 40));
      await until(b, (st) => st.speakingDone == 1);
      b.add(const AssessmentSpeakingSubmitted('one two three', 50));
      final st = await until(b, (st) => st.result != null);
      final speaking =
          st.result!.skills.firstWhere((r) => r.skill == Skill.speaking);
      expect(speaking.total, 2);
      expect(speaking.correct, 90); // seconds spoken
      expect(st.result!.level, 'B1');
      await b.close();
    });
  });

  group('practice', () {
    PracticeBloc practice(Skill skill, String level) => PracticeBloc(
        PracticeArgs(generalStyle(skill), level), questions, tests, settings)
      ..add(const PracticeStarted());

    test('ten questions, then a saved summary', () async {
      final b = practice(Skill.grammar, 'B1');
      await b.stream.firstWhere((s) => s.status == RequestStatus.success);
      for (var i = 0; i < 10; i++) {
        b.add(PracticeMcqAnswered(i < 7 ? 0 : 1));
        await b.stream.firstWhere((s) => s.picked >= 0);
        b.add(const PracticeNextPressed());
        await b.stream.firstWhere((s) => s.picked < 0 || s.done);
      }
      expect(b.state.done, isTrue);
      expect((b.state.correct, b.state.total), (7, 10));
      await Future<void>.delayed(Duration.zero);
      expect(tests.practice.single, closeTo(2 - 0.6 + 0.7 * 1.5, 1e-9));
      await b.close();
    });

    test('an answer can only be picked once', () async {
      final b = practice(Skill.vocabulary, 'A2');
      await b.stream.firstWhere((s) => s.status == RequestStatus.success);
      b
        ..add(const PracticeMcqAnswered(1))
        ..add(const PracticeMcqAnswered(0));
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect((b.state.correct, b.state.total), (0, 1));
      await b.close();
    });

    test('writing is graded and saved', () async {
      final b = practice(Skill.writing, 'B2');
      await b.stream.firstWhere((s) => s.task != null);
      b.add(const PracticeWritingSubmitted('my essay'));
      final s = await b.stream.firstWhere((s) => s.done);
      expect(s.grade!.level, 'B1');
      await Future<void>.delayed(Duration.zero);
      expect(tests.practice.single, 2.5);
      await b.close();
    });
  });

  group('tests repository helpers', () {
    TestRecord rec(String kind, DateTime at, [Map<String, dynamic>? d]) =>
        TestRecord(id: kind, kind: kind, createdAt: at, details: d ?? {});

    test('weekly test is due seven days after the last full test', () {
      final now = DateTime(2026, 12, 8, 12);
      expect(TestsRepository.weeklyInDays(const [], now: now), isNull);
      final h = [
        rec('practice', now),
        rec('placement', now.subtract(const Duration(days: 3))),
      ];
      expect(TestsRepository.weeklyInDays(h, now: now), 4);
      expect(
          TestsRepository.weeklyInDays(
              [rec('weekly', now.subtract(const Duration(days: 9)))],
              now: now),
          0);
    });

    test('weakest skill ignores skipped ones', () {
      final h = [
        rec('weekly', DateTime(2026), {
          'skills': [
            const SkillResult(
                    skill: Skill.reading, score: 3, correct: 0, total: 0)
                .toJson(),
            const SkillResult(
                    skill: Skill.speaking,
                    score: 0,
                    correct: 0,
                    total: 0,
                    skipped: true)
                .toJson(),
            const SkillResult(
                    skill: Skill.vocabulary, score: 1.2, correct: 0, total: 0)
                .toJson(),
          ]
        }),
      ];
      expect(TestsRepository.weakestSkill(h), Skill.vocabulary);
      expect(TestsRepository.weakestSkill(const []), Skill.grammar);
    });
  });

  test('every CEFR level has a description key', () {
    for (final l in cefrLevels) {
      expect('cefr_desc_${l.toLowerCase()}', matches(RegExp(r'^[a-z0-9_]+$')));
    }
  });
}
