part of 'add_video_bloc.dart';

sealed class AddVideoEvent extends Equatable {
  const AddVideoEvent();

  @override
  List<Object?> get props => [];
}

final class AddYoutubeFetched extends AddVideoEvent {
  const AddYoutubeFetched(this.url);
  final String url;

  @override
  List<Object?> get props => [url];
}

/// Empty clears the level.
final class AddLevelPicked extends AddVideoEvent {
  const AddLevelPicked(this.level);
  final String level;

  @override
  List<Object?> get props => [level];
}

final class AddSharedToggled extends AddVideoEvent {
  const AddSharedToggled(this.shared);
  final bool shared;

  @override
  List<Object?> get props => [shared];
}

final class AddYoutubeSaved extends AddVideoEvent {
  const AddYoutubeSaved();
}

final class AddVideoPicked extends AddVideoEvent {
  const AddVideoPicked(this.path);
  final String path;

  @override
  List<Object?> get props => [path];
}

final class AddSubsPicked extends AddVideoEvent {
  const AddSubsPicked({required this.name, required this.path});
  final String name;
  final String path;

  @override
  List<Object?> get props => [name, path];
}

final class AddLocalSaved extends AddVideoEvent {
  const AddLocalSaved(this.title);
  final String title;

  @override
  List<Object?> get props => [title];
}

final class _AddProgress extends AddVideoEvent {
  const _AddProgress(this.status, this.fraction);
  final String status;
  final double? fraction;

  @override
  List<Object?> get props => [status, fraction];
}
