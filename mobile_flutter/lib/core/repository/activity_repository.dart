import 'package:lingua_play/core/repository/data_bus.dart';
import 'package:lingua_play/core/repository/repository.dart';

/// Records XP, minutes, words and reviews for today's stats.
class ActivityRepository {
  ActivityRepository(this._repo, this._bus);

  final Repository _repo;
  final DataBus _bus;

  Future<void> add(
      {int xp = 0, int minutes = 0, int words = 0, int reviews = 0}) async {
    try {
      await _repo.addActivity(
          xp: xp, minutes: minutes, words: words, reviews: reviews);
      _bus.notify(DataTopic.activity);
    } catch (_) {/* never block learning because of stats */}
  }
}
