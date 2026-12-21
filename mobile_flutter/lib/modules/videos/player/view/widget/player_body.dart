import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lingua_play/modules/videos/player/controller/player_bloc.dart';
import 'package:lingua_play/modules/videos/player/view/widget/current_cue_panel.dart';
import 'package:lingua_play/modules/videos/player/view/widget/player_controls.dart';
import 'package:lingua_play/modules/videos/player/view/widget/shadow_bar.dart';
import 'package:lingua_play/modules/videos/player/view/widget/transcript_list.dart';

/// Upright: video, current line, controls, transcript, shadow bar.
/// Sideways: video and controls beside the transcript.
class PlayerBody extends StatefulWidget {
  const PlayerBody({super.key});

  @override
  State<PlayerBody> createState() => _PlayerBodyState();
}

class _PlayerBodyState extends State<PlayerBody> {
  // The same element moves between layouts, so turning the phone doesn't
  // reload the video.
  final _videoKey = GlobalKey();
  late final Widget _view = context.read<PlayerBloc>().player.view();

  @override
  Widget build(BuildContext context) {
    final video = KeyedSubtree(key: _videoKey, child: _view);
    return LayoutBuilder(builder: (context, box) {
      if (box.maxWidth <= box.maxHeight) {
        return Column(children: [
          video,
          const CurrentCuePanel(),
          const PlayerControls(),
          const Divider(height: 1),
          const Expanded(child: TranscriptList()),
          const ShadowBar(),
        ]);
      }
      const controlsHeight = 56.0;
      final paneWidth = box.maxWidth * 0.55;
      final videoHeight =
          (box.maxHeight - controlsHeight).clamp(0.0, paneWidth * 9 / 16);
      return Row(children: [
        SizedBox(
          width: paneWidth,
          child: Column(children: [
            Expanded(
              child: ColoredBox(
                color: Colors.black,
                child: Center(
                  child: SizedBox(
                    width: videoHeight * 16 / 9,
                    height: videoHeight,
                    child: video,
                  ),
                ),
              ),
            ),
            const PlayerControls(),
          ]),
        ),
        VerticalDivider(
            width: 1, color: Theme.of(context).colorScheme.outlineVariant),
        const Expanded(
          child: Column(children: [
            Expanded(child: TranscriptList()),
            ShadowBar(),
          ]),
        ),
      ]);
    });
  }
}
