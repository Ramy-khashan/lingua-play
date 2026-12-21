import 'package:lingua_play/core/constants/app_constant.dart';
import 'package:lingua_play/core/funcations/srs.dart';
import 'package:lingua_play/core/repository/activity_repository.dart';
import 'package:lingua_play/core/repository/data_bus.dart';
import 'package:lingua_play/core/repository/models/models.dart';
import 'package:lingua_play/core/repository/repository.dart';
import 'package:lingua_play/core/repository/settings_repository.dart';

/// The learner's saved words in the language being learned. Changes
/// announce [DataTopic.words].
class WordsRepository {
  WordsRepository(this._repo, this._settings, this._activity, this._bus);

  final Repository _repo;
  final SettingsRepository _settings;
  final ActivityRepository _activity;
  final DataBus _bus;

  String get _lang => _settings.current.lang.code;

  Future<List<SavedWord>> all() => _repo.listWords(_lang);

  Future<List<SavedWord>> due() => _repo.dueWords(_lang);

  Future<void> delete(String id) async {
    await _repo.deleteWord(id);
    _bus.notify(DataTopic.words);
  }

  /// Schedules the word's next review and earns review XP. The lists
  /// reload when the review session ends ([reviewed]).
  Future<void> grade(SavedWord word, ReviewGrade grade) async {
    await _repo.updateSrs(word.id, scheduleNext(SrsState.of(word), grade));
    _activity.add(xp: Xp.review, reviews: 1);
  }

  void reviewed() => _bus.notify(DataTopic.words);

  /// A correct quiz answer or a good dictation.
  void earn(int xp) => _activity.add(xp: xp);
}
