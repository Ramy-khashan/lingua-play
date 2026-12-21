import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lingua_play/core/constants/app_strings.dart';
import 'package:lingua_play/core/funcations/translation.dart';
import 'package:lingua_play/modules/videos/library/controller/video_library_bloc.dart';

/// All / YouTube / on my phone / not finished.
class VideoFilterChips extends StatelessWidget {
  const VideoFilterChips({super.key});

  static String _label(VideoFilter f) => switch (f) {
        VideoFilter.all => AppStrings.videosFilterAll.trans,
        VideoFilter.youtube => AppStrings.videosFilterYoutube.trans,
        VideoFilter.local => AppStrings.videosFilterLocal.trans,
        VideoFilter.unfinished => AppStrings.videosFilterUnfinished.trans,
      };

  @override
  Widget build(BuildContext context) {
    final selected = context.select((VideoLibraryBloc b) => b.state.filter);
    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: VideoFilter.values.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final f = VideoFilter.values[i];
          return ChoiceChip(
            label: Text(_label(f)),
            selected: selected == f,
            onSelected: (_) =>
                context.read<VideoLibraryBloc>().add(VideoFilterChanged(f)),
          );
        },
      ),
    );
  }
}
