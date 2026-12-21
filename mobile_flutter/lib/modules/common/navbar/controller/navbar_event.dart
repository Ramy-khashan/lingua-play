part of 'navbar_bloc.dart';

sealed class NavbarEvent extends Equatable {
  const NavbarEvent();

  @override
  List<Object> get props => [];
}

final class NavbarTabSelected extends NavbarEvent {
  const NavbarTabSelected(this.index);
  final int index;

  @override
  List<Object> get props => [index];
}
