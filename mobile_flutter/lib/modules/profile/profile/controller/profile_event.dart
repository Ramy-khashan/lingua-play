part of 'profile_bloc.dart';

sealed class ProfileEvent extends Equatable {
  const ProfileEvent();

  @override
  List<Object> get props => [];
}

final class ProfileStarted extends ProfileEvent {
  const ProfileStarted();
}

/// Pull to refresh, or the learner's data changed elsewhere.
final class ProfileRefreshed extends ProfileEvent {
  const ProfileRefreshed();
}

final class ProfileNameChanged extends ProfileEvent {
  const ProfileNameChanged(this.name);
  final String name;

  @override
  List<Object> get props => [name];
}
