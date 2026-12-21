part of 'navbar_bloc.dart';

class NavbarState extends Equatable {
  const NavbarState({this.index = 0});
  final int index;

  @override
  List<Object> get props => [index];
}
