import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lingua_play/modules/tests/hub/view/tests_screen.dart';
import 'package:lingua_play/modules/profile/profile/view/profile_screen.dart';
import 'package:lingua_play/modules/videos/library/view/videos_screen.dart';
import 'package:lingua_play/modules/books/library/view/library_screen.dart';
import 'package:lingua_play/modules/common/navbar/controller/navbar_bloc.dart';
import 'package:lingua_play/modules/common/navbar/view/widget/lp_bottom_nav.dart';
import 'package:lingua_play/modules/common/navbar/view/widget/lp_nav_rail.dart';

class NavbarScreen extends StatelessWidget {
  const NavbarScreen({super.key});

  // Keeps each tab's state (scroll, sub-tabs) when the phone turns and the
  // pages move between the portrait and landscape layouts.
  static final _pagesKey = GlobalKey();

  @override
  Widget build(BuildContext context) {
    final index = context.select((NavbarBloc b) => b.state.index);
    // Sideways there's little height: the tabs move to a rail on the side.
    final rail = MediaQuery.sizeOf(context).aspectRatio > 1;
    final pages = IndexedStack(
      key: _pagesKey,
      index: index,
      children: const [
        LibraryScreen(),
        VideosScreen(),
        TestsScreen(),
        ProfileScreen(),
      ],
    );
    // Back on another tab goes to the first tab; back there leaves the app.
    return PopScope(
      canPop: index == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) context.read<NavbarBloc>().add(const NavbarTabSelected(0));
      },
      child: Scaffold(
        body: rail
            ? Row(children: [const LpNavRail(), Expanded(child: pages)])
            : pages,
        bottomNavigationBar: rail ? null : const LpBottomNav(),
      ),
    );
  }
}
