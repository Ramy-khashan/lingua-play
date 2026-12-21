import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lingua_play/config/router/app_router_key.dart';
import 'package:lingua_play/config/theme/app_theme.dart';
import 'package:lingua_play/core/components/native_direction.dart';
import 'package:lingua_play/core/components/top_bar/cefr_badge.dart';
import 'package:lingua_play/core/constants/app_icons.dart';
import 'package:lingua_play/core/constants/app_strings.dart';
import 'package:lingua_play/core/funcations/router_handler.dart';
import 'package:lingua_play/core/funcations/translation.dart';
import 'package:lingua_play/core/repository/models/song.dart';
import 'package:lingua_play/modules/videos/songs/controller/songs_bloc.dart';

/// A song: title, artist, level and the best score so far.
class SongTile extends StatelessWidget {
  const SongTile({super.key, required this.song, this.best});
  final SongRef song;
  final int? best;

  Future<void> _open(BuildContext context) async {
    final bloc = context.read<SongsBloc>();
    await RouterHandler.navigate(context, AppRouterKeys.karaoke, extra: song);
    bloc.add(const SongsBestsRefreshed());
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      child: ListTile(
        onTap: () => _open(context),
        leading: CircleAvatar(
          backgroundColor: scheme.primaryContainer,
          foregroundColor: scheme.onPrimaryContainer,
          child: const Icon(AppIcons.musicNotes),
        ),
        title: Text(song.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textDirection: TextDirection.ltr,
            textAlign: context.startAlign,
            style: const TextStyle(
                fontWeight: FontWeight.w700, fontFamily: Brand.readingFont)),
        subtitle: Text(song.artist,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textDirection: TextDirection.ltr,
            textAlign: context.startAlign),
        trailing: Row(mainAxisSize: MainAxisSize.min, children: [
          if (best != null)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 8),
              child: Text(AppStrings.songsBest.transNamed({'score': '$best'}),
                  style: Theme.of(context)
                      .textTheme
                      .labelMedium
                      ?.copyWith(color: scheme.primary)),
            ),
          if (song.level != null) CefrBadge(song.level!, small: true),
        ]),
      ),
    );
  }
}
