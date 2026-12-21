part of 'listening_bloc.dart';

sealed class ListeningEvent extends Equatable {
  const ListeningEvent();

  @override
  List<Object> get props => [];
}

final class ListeningPlayPressed extends ListeningEvent {
  const ListeningPlayPressed();
}
