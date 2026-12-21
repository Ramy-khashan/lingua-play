part of 'listening_bloc.dart';

class ListeningState extends Equatable {
  const ListeningState({this.plays = 0, this.playing = false});

  final int plays;
  final bool playing;

  ListeningState copyWith({int? plays, bool? playing}) => ListeningState(
      plays: plays ?? this.plays, playing: playing ?? this.playing);

  @override
  List<Object> get props => [plays, playing];
}
