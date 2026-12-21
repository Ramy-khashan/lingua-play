import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lingua_play/core/components/adaptive_page.dart';
import 'package:lingua_play/core/components/status_views.dart';
import 'package:lingua_play/core/constants/app_icons.dart';
import 'package:lingua_play/core/constants/app_strings.dart';
import 'package:lingua_play/core/funcations/translation.dart';
import 'package:lingua_play/core/repository/models/song.dart';
import 'package:lingua_play/modules/videos/songs/controller/songs_bloc.dart';
import 'package:lingua_play/modules/videos/songs/view/widget/song_tile.dart';

/// The catalogue for the learner's level, or the search results.
/// Two columns from 640 wide.
class LevelSongsList extends StatelessWidget {
  const LevelSongsList({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<SongsBloc>().state;
    final songs = state.inSearch ? state.results : state.catalog;
    final title = state.inSearch
        ? AppStrings.songsResults.trans
        : AppStrings.songsForLevel.trans;

    if (state.inSearch && !state.searching && state.error.isNotEmpty) {
      return ErrorBox(message: state.error);
    }
    if (state.inSearch && !state.searching && songs.isEmpty) {
      return EmptyState(
          icon: AppIcons.musicNotes, title: AppStrings.songsNoResults.trans);
    }
    return LayoutBuilder(builder: (context, c) {
      final columns = c.maxWidth >= 640 ? 2 : 1;
      return CustomScrollView(slivers: [
        SliverToBoxAdapter(
          child: AdaptivePage(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: SectionTitle(title),
          ),
        ),
        SliverToBoxAdapter(
          child: AdaptivePage(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 96),
            child: _Grid(columns: columns, songs: songs, bests: state.bests),
          ),
        ),
      ]);
    });
  }
}

class _Grid extends StatelessWidget {
  const _Grid(
      {required this.columns, required this.songs, required this.bests});
  final int columns;
  final List<SongRef> songs;
  final Map<String, int> bests;

  @override
  Widget build(BuildContext context) {
    return Wrap(children: [
      for (final s in songs)
        FractionallySizedBox(
          widthFactor: 1 / columns,
          child: SongTile(song: s, best: bests[s.key]),
        ),
    ]);
  }
}
