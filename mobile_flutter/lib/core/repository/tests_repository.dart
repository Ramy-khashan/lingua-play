import 'package:lingua_play/core/constants/languages.dart';
import 'package:lingua_play/core/repository/activity_repository.dart';
import 'package:lingua_play/core/repository/data_bus.dart';
import 'package:lingua_play/core/repository/models/assessment.dart';
import 'package:lingua_play/core/repository/models/models.dart';
import 'package:lingua_play/core/repository/repository.dart';
import 'package:lingua_play/core/repository/settings_repository.dart';

/// The learner's level and test results in the language being learned.
/// Saving a result announces [DataTopic.tests].
class TestsRepository {
  TestsRepository(this._repo, this._settings, this._activity, this._bus);

  final Repository _repo;
  final SettingsRepository _settings;
  final ActivityRepository _activity;
  final DataBus _bus;

  String get lang => _settings.current.lang.code;

  /// Saved level (null = no placement test yet). Keeps the settings' level,
  /// which the AI features use, in step with it.
  Future<LevelInfo?> myLevel() async {
    final info = await _repo.myLevel(lang);
    if (info != null && _settings.current.level != info.level) {
      _settings.setLevel(info.level);
    }
    return info;
  }

  /// Past tests, newest first.
  Future<List<TestRecord>> history() => _repo.testHistory(lang);

  /// The learner picks a level by hand: the middle of that level.
  Future<void> setLevel(String level) async {
    _settings.setLevel(level);
    await _repo.saveLevel(lang, level, cefrIndex(level) + 0.5);
    _bus.notify(DataTopic.tests);
  }

  /// Saves a full test: the new level, the record and its XP.
  Future<void> saveFull(AssessmentResult result) async {
    await _repo.saveLevel(lang, result.level, result.score);
    await _repo.saveTestResult(
      lang: lang,
      kind: result.kind.name,
      level: result.level,
      score: result.score,
      details: {
        'skills': result.skills.map((r) => r.toJson()).toList(),
        if (result.previousLevel != null)
          'previous_level': result.previousLevel,
      },
    );
    _settings.setLevel(result.level);
    _activity.add(xp: result.kind == TestKind.placement ? 50 : 40);
    _bus.notify(DataTopic.tests);
  }

  /// Saves a practice test; [passed] earns more XP.
  Future<void> savePractice({
    required Skill skill,
    required String style,
    required String level,
    required double score,
    required Map<String, dynamic> details,
    required bool passed,
  }) async {
    await _repo.saveTestResult(
      lang: lang,
      kind: TestKind.practice.name,
      skill: skill.name,
      style: style,
      level: level,
      score: score,
      details: details,
    );
    _activity.add(xp: passed ? 15 : 8);
    _bus.notify(DataTopic.tests);
  }

  /// Last placement or weekly test.
  static TestRecord? lastFull(List<TestRecord> history) {
    for (final t in history) {
      if (t.kind == TestKind.placement.name || t.kind == TestKind.weekly.name) {
        return t;
      }
    }
    return null;
  }

  /// Days until the next weekly test (0 = due now; null = no full test yet).
  static int? weeklyInDays(List<TestRecord> history, {DateTime? now}) {
    final last = lastFull(history);
    if (last == null) return null;
    final next = last.createdAt.add(const Duration(days: 7));
    final diff = next.difference(now ?? DateTime.now());
    return diff.isNegative ? 0 : (diff.inHours / 24).ceil();
  }

  /// Weakest skill in the last full test (grammar if unknown).
  static Skill weakestSkill(List<TestRecord> history) {
    final raw = lastFull(history)?.details['skills'];
    if (raw is! List) return Skill.grammar;
    final results = [
      for (final r in raw)
        if (r is Map) SkillResult.fromJson(Map<String, dynamic>.from(r))
    ].where((r) => !r.skipped).toList()
      ..sort((a, b) => a.score.compareTo(b.score));
    return results.isEmpty ? Skill.grammar : results.first.skill;
  }
}
