import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'navbar_event.dart';
part 'navbar_state.dart';

/// The main tabs: 0 Read, 1 Watch, 2 Tests, 3 Profile.
class NavbarBloc extends Bloc<NavbarEvent, NavbarState> {
  NavbarBloc() : super(const NavbarState()) {
    on<NavbarTabSelected>(
        (event, emit) => emit(NavbarState(index: event.index)));
  }
}
