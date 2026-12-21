import 'dart:async';

/// What kind of user data changed.
enum DataTopic { words, activity, books, videos, tests }

/// Tells every screen that some user data changed, so lists reload without
/// screens knowing about each other. One instance (get_it).
class DataBus {
  final _changes = StreamController<DataTopic>.broadcast();

  void notify(DataTopic topic) => _changes.add(topic);

  Stream<DataTopic> on(DataTopic topic) =>
      _changes.stream.where((t) => t == topic);
}
