import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lingua_play/core/constants/app_enum.dart';
import 'package:lingua_play/core/constants/app_icons.dart';
import 'package:lingua_play/core/constants/app_strings.dart';
import 'package:lingua_play/core/funcations/translation.dart';
import 'package:lingua_play/modules/videos/add_video/view/add_video_sheet.dart';
import 'package:lingua_play/modules/videos/discover/view/discover_view.dart';
import 'package:lingua_play/modules/videos/library/controller/video_library_bloc.dart';
import 'package:lingua_play/modules/videos/library/view/widget/video_library_tab.dart';
import 'package:lingua_play/modules/videos/songs/view/songs_tab.dart';
import 'package:lingua_play/core/components/top_bar/lp_top_bar.dart';

/// The watch tab: the learner's videos and ready-made shelves to discover.
class VideosScreen extends StatefulWidget {
  const VideosScreen({super.key});

  @override
  State<VideosScreen> createState() => _VideosScreenState();
}

class _VideosScreenState extends State<VideosScreen>
    with SingleTickerProviderStateMixin {
  late final _tabs = TabController(length: 3, vsync: this)
    ..addListener(_onTab);
  bool _songs = false;

  // Adding a video makes no sense on the Songs tab.
  void _onTab() {
    final songs = _tabs.index == 2;
    if (songs != _songs) setState(() => _songs = songs);
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Sideways the tabs drop their icons to leave room for the videos.
    final size = MediaQuery.sizeOf(context);
    final wide = size.width > size.height;
    return BlocListener<VideoLibraryBloc, VideoLibraryState>(
      // Nothing in the library yet → show the ready-made videos.
      listenWhen: (previous, current) =>
          previous.status != RequestStatus.success &&
          current.status == RequestStatus.success &&
          current.videos.isEmpty,
      listener: (context, state) => _tabs.animateTo(1),
      child: Scaffold(
        appBar: LpTopBar(
          subtitle: AppStrings.videosSubtitle.trans,
          bottom: TabBar(controller: _tabs, tabs: [
            Tab(
                icon: wide ? null : const Icon(AppIcons.filmStrip),
                text: AppStrings.videosTabLibrary.trans),
            Tab(
                icon: wide ? null : const Icon(AppIcons.compass),
                text: AppStrings.videosTabDiscover.trans),
            Tab(
                icon: wide ? null : const Icon(AppIcons.musicNotes),
                text: AppStrings.songsTab.trans),
          ]),
        ),
        floatingActionButton: _songs
            ? null
            : FloatingActionButton.extended(
                onPressed: () => showAddVideoSheet(context),
                icon: const Icon(AppIcons.plus),
                label: Text(AppStrings.videosAdd.trans),
              ),
        body: TabBarView(controller: _tabs, children: [
          VideoLibraryTab(onDiscover: () => _tabs.animateTo(1)),
          const DiscoverView(),
          const SongsTab(),
        ]),
      ),
    );
  }
}
