import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lingua_play/core/repository/models/models.dart';
import 'package:lingua_play/modules/videos/library/controller/video_library_bloc.dart';
import 'package:lingua_play/modules/videos/library/view/widget/delete_video_dialog.dart';
import 'package:lingua_play/modules/videos/library/view/widget/video_card.dart';

/// One column of cards on a phone, a grid of up to four on wider screens.
class VideoGrid extends StatelessWidget {
  const VideoGrid({super.key, required this.videos, required this.state});
  final List<VideoItem> videos;
  final VideoLibraryState state;

  static const _pad = EdgeInsets.fromLTRB(16, 8, 16, 96);
  static const _gap = 12.0;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<VideoLibraryBloc>();
    Widget card(int i) {
      final v = videos[i];
      return VideoCard(
        video: v,
        progress: state.progress[v.id],
        onLongPress: v.ownerId != state.myId
            ? null
            : () async {
                if (await confirmDeleteVideo(context)) {
                  bloc.add(VideoDeletePressed(v.id));
                }
              },
      );
    }

    return LayoutBuilder(builder: (context, box) {
      final avail = box.maxWidth - _pad.horizontal;
      final cols = (avail / 380).ceil().clamp(1, 4);
      if (cols == 1) {
        return ListView.separated(
          padding: _pad,
          itemCount: videos.length,
          separatorBuilder: (_, __) => const SizedBox(height: _gap),
          itemBuilder: (_, i) => card(i),
        );
      }
      // Each cell as tall as its card: 16:9 thumbnail + two title lines +
      // the meta row.
      final colWidth = (avail - _gap * (cols - 1)) / cols;
      final textBlock = MediaQuery.textScalerOf(context).scale(16) / 16 * 104;
      return GridView.builder(
        padding: _pad,
        itemCount: videos.length,
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: cols,
          mainAxisSpacing: _gap,
          crossAxisSpacing: _gap,
          mainAxisExtent: colWidth * 9 / 16 + textBlock,
        ),
        itemBuilder: (_, i) => card(i),
      );
    });
  }
}
