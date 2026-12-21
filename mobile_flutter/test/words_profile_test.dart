import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lingua_play/core/constants/app_enum.dart';
import 'package:lingua_play/core/funcations/preference_utils.dart';
import 'package:lingua_play/core/funcations/srs.dart';
import 'package:lingua_play/core/funcations/stats.dart';
import 'package:lingua_play/core/repository/auth_repository.dart';
import 'package:lingua_play/core/repository/data_bus.dart';
import 'package:lingua_play/core/repository/models/models.dart';
import 'package:lingua_play/core/repository/quick_translator.dart';
import 'package:lingua_play/core/repository/repository.dart';
import 'package:lingua_play/core/repository/settings_repository.dart';
import 'package:lingua_play/core/repository/tests_repository.dart';
import 'package:lingua_play/core/repository/voice_service.dart';
import 'package:lingua_play/core/repository/words_repository.dart';
import 'package:lingua_play/modules/profile/profile/controller/profile_bloc.dart';
import 'package:lingua_play/modules/profile/settings/controller/settings_bloc.dart';
import 'package:lingua_play/modules/words/dictation/controller/dictation_bloc.dart';
import 'package:lingua_play/modules/words/list/controller/words_bloc.dart';
import 'package:lingua_play/modules/words/quiz/controller/quiz_bloc.dart';
import 'package:lingua_play/modules/words/review/controller/review_bloc.dart';

SavedWord _word(String id,
        {int interval = 0,
        int reps = 1,
        bool due = false,
        String? meaning,
        String? context}) =>
    SavedWord(
      id: id,
      lang: 'en',
      word: id,
      lemma: id,
      meaningAr: meaning ?? 'm-$id',
      context: context,
      intervalDays: interval,
      reps: reps,
      dueAt: due
          ? DateTime.now().subtract(const Duration(hours: 1))
          : DateTime.now().add(const Duration(days: 3)),
    );

class _FakeWords implements WordsRepository {
  _FakeWords(this.words);
  List<SavedWord> words;
  final graded = <(String, ReviewGrade)>[];
  final deleted = <String>[];
  int xp = 0;
  int reviewedCalls = 0;
  bool failDelete = false;

  @override
  Future<List<SavedWord>> all() async => List.of(words);

  @override
  Future<List<SavedWord>> due() async => words.where((w) => w.isDue).toList();

  @override
  Future<void> delete(String id) async {
    if (failDelete) throw Exception('offline');
    deleted.add(id);
  }

  @override
  Future<void> grade(SavedWord word, ReviewGrade grade) async =>
      graded.add((word.id, grade));

  @override
  void reviewed() => reviewedCalls++;

  @override
  void earn(int xp) => this.xp += xp;
}

class _FakeTts implements TtsService {
  final spoken = <String>[];

  @override
  Future<void> speak(String text, {double? rate}) async => spoken.add(text);

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class _FakeRepo implements Repository {
  List<DayActivity> days = const [];

  @override
  Future<String> myName() async => 'Rami';

  @override
  Future<List<DayActivity>> activity({int days = 120}) async => this.days;

  @override
  Future<List<LeaderRow>> leaderboard() async =>
      const [LeaderRow(userId: 'u1', name: 'Rami', xp: 30)];

  @override
  Future<List<VideoItem>> listVideos(String lang) async => const [];

  @override
  Future<Map<String, VideoProgress>> videoProgress() async => const {};

  @override
  Future<List<BookProgress>> bookProgress(String lang) async => const [];

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class _FakeTests implements TestsRepository {
  List<TestRecord> records = const [];
  final levels = <String>[];
  bool fail = false;

  @override
  String get lang => 'en';

  @override
  Future<List<TestRecord>> history() async => records;

  @override
  Future<LevelInfo?> myLevel() async =>
      const LevelInfo(level: 'B1', score: 2.4);

  @override
  Future<void> setLevel(String level) async {
    if (fail) throw Exception('offline');
    levels.add(level);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class _FakeAuth implements AuthRepository {
  int signOuts = 0;

  @override
  String get email => 'r@example.com';

  @override
  String? get userId => 'u1';

  @override
  Future<void> signOut() async => signOuts++;

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class _FakeTranslator implements QuickTranslator {
  final prepared = <String>[];

  @override
  void prepare(String from, String to) => prepared.add('$from>$to');

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

Future<void> _settle() =>
    Future<void>.delayed(const Duration(milliseconds: 20));

void main() {
  late SettingsRepository settings;
  late DataBus bus;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await PreferenceUtils.init();
    await PreferenceUtils().clearAll();
    settings = SettingsRepository(PreferenceUtils());
    bus = DataBus();
  });

  group('Stats', () {
    final now = DateTime(2026, 12, 9, 15);
    DayActivity day(int back, int xp, {int minutes = 0}) => DayActivity(
        day: DateTime(2026, 12, 9 - back), xp: xp, minutes: minutes);

    test('streak counts back from today, or yesterday before any XP today', () {
      expect(
          Stats.from([day(0, 5), day(1, 3), day(2, 1), day(4, 9)], now: now)
              .streak,
          3);
      expect(Stats.from([day(1, 3), day(2, 1)], now: now).streak, 2);
      expect(Stats.from([day(2, 3)], now: now).streak, 0);
    });

    test('best streak, totals, today and the last seven days', () {
      final s = Stats.from([
        day(0, 5, minutes: 12),
        day(10, 1),
        day(11, 1),
        day(12, 1),
        day(13, 1),
      ], now: now);
      expect(s.bestStreak, 4);
      expect(s.totalXp, 9);
      expect(s.todayXp, 5);
      expect(s.todayMinutes, 12);
      expect(s.last7.length, 7);
      expect(s.last7.last.xp, 5);
      expect(s.last7.first.day, DateTime(2026, 12, 3));
    });
  });

  test('interval units read naturally', () {
    final now = DateTime(2026, 12, 9);
    SrsState at(Duration d) => SrsState(
        ease: 2.5, intervalDays: 0, reps: 0, lapses: 0, dueAt: now.add(d));
    expect(intervalOf(at(const Duration(minutes: 10)), now: now),
        (10, IntervalUnit.minutes));
    expect(intervalOf(at(const Duration(hours: 5)), now: now),
        (5, IntervalUnit.hours));
    expect(intervalOf(at(const Duration(days: 3)), now: now),
        (3, IntervalUnit.days));
    expect(intervalOf(at(const Duration(days: 90)), now: now),
        (3, IntervalUnit.months));
  });

  group('WordsBloc', () {
    test('filters, searches, and deletes (restoring on failure)', () async {
      final repo = _FakeWords([
        _word('apple', due: true),
        _word('house', interval: 30),
        _word('river', meaning: 'نهر'),
      ]);
      final bloc = WordsBloc(repo, settings, bus)..add(const WordsStarted());
      await _settle();
      expect(bloc.state.status, RequestStatus.success);
      expect(bloc.state.dueCount, 1);

      bloc.add(const WordsFilterChanged(WordFilter.mastered));
      await _settle();
      expect(bloc.state.shown.map((w) => w.id), ['house']);

      bloc
        ..add(const WordsFilterChanged(WordFilter.all))
        ..add(const WordsQueryChanged(' نهر '));
      await _settle();
      expect(bloc.state.shown.map((w) => w.id), ['river']);

      bloc.add(const WordsDeleted('apple'));
      await _settle();
      expect(repo.deleted, ['apple']);
      expect(bloc.state.words.length, 2);

      repo.failDelete = true;
      bloc.add(const WordsDeleted('house'));
      await _settle();
      expect(bloc.state.words.map((w) => w.id), contains('house'));
      await bloc.close();
    });

    test('reloads when words change elsewhere', () async {
      final repo = _FakeWords([_word('a')]);
      final bloc = WordsBloc(repo, settings, bus)..add(const WordsStarted());
      await _settle();
      repo.words = [_word('a'), _word('b')];
      bus.notify(DataTopic.words);
      await _settle();
      expect(bloc.state.words.length, 2);
      await bloc.close();
    });
  });

  test('ReviewBloc: grades after flipping; forgotten words come back',
      () async {
    final repo = _FakeWords([_word('a', due: true), _word('b', due: true)]);
    final bloc = ReviewBloc(repo)..add(const ReviewStarted());
    await _settle();
    expect(bloc.state.queue.length, 2);

    // Grading before the card is flipped does nothing.
    bloc.add(const ReviewGraded(ReviewGrade.good));
    await _settle();
    expect(bloc.state.done, 0);

    final first = bloc.state.current!.id;
    bloc
      ..add(const ReviewFlipped())
      ..add(const ReviewGraded(ReviewGrade.again));
    await _settle();
    expect(bloc.state.queue.length, 3);
    expect(bloc.state.queue.last.id, first);
    expect(bloc.state.forgot, 1);

    for (var i = 0; i < 2; i++) {
      bloc
        ..add(const ReviewFlipped())
        ..add(const ReviewGraded(ReviewGrade.good));
      await _settle();
    }
    expect(bloc.state.finished, isTrue);
    expect(bloc.state.done, 3);
    expect(repo.graded.length, 3);
    await bloc.close();
    expect(repo.reviewedCalls, 1);
  });

  group('QuizBloc', () {
    test('needs four words with a meaning', () {
      expect(
          QuizBloc.build(
              [_word('a'), _word('b'), _word('c'), _word('d', meaning: '')],
              Random(1)),
          isEmpty);
    });

    test('ten questions; one answer each, scored and rewarded', () async {
      final repo =
          _FakeWords([for (var i = 0; i < 12; i++) _word('w$i', interval: i)]);
      final tts = _FakeTts();
      final bloc = QuizBloc(repo, tts, random: Random(3))
        ..add(const QuizStarted());
      await _settle();
      expect(bloc.state.questions.length, QuizBloc.length);
      for (final q in bloc.state.questions) {
        expect(q.options.length, 4);
        final right = q.options[q.correct];
        expect(right, q.reverse ? q.word.lemma : q.word.meaningAr);
      }

      final q = bloc.state.current!;
      bloc
        ..add(QuizAnswered(q.correct))
        ..add(QuizAnswered((q.correct + 1) % 4));
      await _settle();
      expect(bloc.state.score, 1);
      expect(bloc.state.picked, q.correct);
      expect(repo.xp, 1);
      expect(tts.spoken.isEmpty, q.reverse);

      for (var i = 0; i < QuizBloc.length; i++) {
        bloc.add(const QuizNextPressed());
      }
      await _settle();
      expect(bloc.state.finished, isTrue);

      bloc.add(const QuizRestarted());
      await _settle();
      expect(bloc.state.index, 0);
      expect(bloc.state.score, 0);
      await bloc.close();
    });
  });

  test('DictationBloc: plays, marks words, counts good answers', () async {
    final repo = _FakeWords([
      _word('cat', context: 'The cat sleeps'),
      _word('dog', context: 'The cat sleeps'),
    ]);
    final tts = _FakeTts();
    final bloc = DictationBloc(repo, tts, random: Random(1))
      ..add(const DictationStarted());
    await _settle();
    expect(bloc.state.items, ['The cat sleeps']);
    expect(tts.spoken, ['The cat sleeps']);

    bloc.add(const DictationChecked('the cat sleeps'));
    await _settle();
    expect(bloc.state.marks, [true, true, true]);
    expect(bloc.state.good, 1);
    expect(repo.xp, greaterThan(0));

    bloc.add(const DictationNextPressed());
    await _settle();
    expect(bloc.state.finished, isTrue);
    await bloc.close();
  });

  group('ProfileBloc', () {
    test('loads everything and derives the plan and chart', () async {
      final repo = _FakeRepo()
        ..days = [DayActivity(day: DateTime.now(), xp: 12, reviews: 2)];
      final tests = _FakeTests()
        ..records = [
          TestRecord(
              id: 'p',
              kind: 'practice',
              createdAt: DateTime.now(),
              skill: 'grammar'),
          TestRecord(
              id: 'w',
              kind: 'weekly',
              createdAt: DateTime.now().subtract(const Duration(days: 2)),
              level: 'B1',
              score: 2.6),
          TestRecord(
              id: 'pl',
              kind: 'placement',
              createdAt: DateTime.now().subtract(const Duration(days: 9)),
              level: 'A2',
              score: 9),
        ];
      final words = _FakeWords([_word('a', due: true), _word('b')]);
      final bloc = ProfileBloc(repo, tests, words, _FakeAuth(), settings, bus)
        ..add(const ProfileStarted());
      await _settle();
      final s = bloc.state;
      expect(s.status, RequestStatus.success);
      expect(s.name, 'Rami');
      expect(s.email, 'r@example.com');
      expect(s.stats.todayXp, 12);
      expect(s.dueCount, 1);
      expect(s.board.length, 1);
      expect(s.practicedOn(DateTime.now()), isTrue);
      expect(s.weeklyIn, 5);
      // Oldest first; an out-of-range score falls back to mid-level.
      expect(s.levelPoints.map((p) => p.level), ['A2', 'B1']);
      expect(s.levelPoints.first.score, 1.5);
      expect(s.levelPoints.last.score, 2.6);
      expect(s.wordOfDay(DateTime(2026, 12, 9)), isNotNull);
      await bloc.close();
    });

    test('reloads when activity changes', () async {
      final repo = _FakeRepo();
      final bloc = ProfileBloc(
          repo, _FakeTests(), _FakeWords(const []), _FakeAuth(), settings, bus)
        ..add(const ProfileStarted());
      await _settle();
      expect(bloc.state.stats.todayXp, 0);
      repo.days = [DayActivity(day: DateTime.now(), xp: 7)];
      bus.notify(DataTopic.activity);
      await _settle();
      expect(bloc.state.stats.todayXp, 7);
      await bloc.close();
    });
  });

  group('SettingsBloc', () {
    test('saves choices and prepares offline translation', () async {
      final tests = _FakeTests();
      final translator = _FakeTranslator();
      final auth = _FakeAuth();
      final bloc = SettingsBloc(settings, tests, translator, auth);
      bloc
        ..add(const SettingsGoalChanged(100))
        ..add(const SettingsLevelChanged('C1'))
        ..add(const SettingsAutoPauseChanged(true))
        ..add(const SettingsSignOutPressed());
      await _settle();
      expect(settings.current.dailyGoalXp, 100);
      expect(settings.current.autoPause, isTrue);
      expect(bloc.state.settings.dailyGoalXp, 100);
      expect(tests.levels, ['C1']);
      expect(auth.signOuts, 1);

      tests.fail = true;
      bloc.add(const SettingsLevelChanged('A1'));
      await _settle();
      expect(bloc.state.levelError, isTrue);
      await bloc.close();
    });
  });
}
