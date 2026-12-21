import 'package:flutter/material.dart';

import 'package:lingua_play/modules/videos/songs/view/widget/headphones_note.dart';
import 'package:lingua_play/modules/videos/songs/view/widget/level_songs_list.dart';
import 'package:lingua_play/modules/videos/songs/view/widget/song_search_field.dart';

/// Sing along: songs for the learner's level, or any song by search.
class SongsTab extends StatelessWidget {
  const SongsTab({super.key});

  @override
  Widget build(BuildContext context) => const Column(children: [
        SongSearchField(),
        HeadphonesNote(),
        Expanded(child: LevelSongsList()),
      ]);
}
