import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lingua_play/core/components/brand_loader.dart';
import 'package:lingua_play/core/constants/app_strings.dart';
import 'package:lingua_play/core/funcations/translation.dart';
import 'package:lingua_play/modules/videos/karaoke/controller/karaoke_bloc.dart';
import 'package:lingua_play/modules/videos/karaoke/view/widget/karaoke_failed.dart';
import 'package:lingua_play/modules/videos/karaoke/view/widget/karaoke_pane.dart';
import 'package:lingua_play/modules/videos/karaoke/view/widget/karaoke_video.dart';
import 'package:lingua_play/modules/videos/karaoke/view/widget/pause_when_hidden.dart';

/// Sing one song: the karaoke video on top (beside, when sideways) and
/// the pane for the current step below it.
class KaraokeScreen extends StatelessWidget {
  const KaraokeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final song = context.read<KaraokeBloc>().song;
    return Scaffold(
      appBar: AppBar(
        title: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(song.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textDirection: TextDirection.ltr),
          Text(song.artist,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textDirection: TextDirection.ltr,
              style: Theme.of(context).textTheme.bodySmall),
        ]),
      ),
      body: const PauseWhenHidden(child: SafeArea(top: false, child: _Body())),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body();

  @override
  Widget build(BuildContext context) {
    final bloc = context.watch<KaraokeBloc>();
    final state = bloc.state;
    if (bloc.player == null) {
      if (state.phase == KaraokePhase.failed) return const KaraokeFailed();
      return Center(child: BrandLoader(label: AppStrings.songsLoading.trans));
    }
    return LayoutBuilder(builder: (context, box) {
      if (box.maxWidth <= box.maxHeight) {
        return Column(children: [
          ConstrainedBox(
            constraints: BoxConstraints(maxHeight: box.maxHeight * 0.3),
            child:
                const AspectRatio(aspectRatio: 16 / 9, child: KaraokeVideo()),
          ),
          const Expanded(child: KaraokePane()),
        ]);
      }
      return Row(children: [
        const Expanded(
          child: ColoredBox(
            color: Colors.black,
            child: Center(
              child: AspectRatio(aspectRatio: 16 / 9, child: KaraokeVideo()),
            ),
          ),
        ),
        VerticalDivider(
            width: 1, color: Theme.of(context).colorScheme.outlineVariant),
        const Expanded(child: KaraokePane()),
      ]);
    });
  }
}
