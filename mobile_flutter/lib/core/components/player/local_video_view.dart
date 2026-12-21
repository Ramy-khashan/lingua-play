import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

import 'package:lingua_play/core/constants/app_icons.dart';
import 'package:lingua_play/core/funcations/text_utils.dart';
import 'package:lingua_play/core/components/brand_loader.dart';

/// A phone video with tap-to-show controls: play/pause, time and a
/// scrubbing bar.
class LocalVideoView extends StatefulWidget {
  const LocalVideoView({super.key, required this.controller});
  final VideoPlayerController controller;

  @override
  State<LocalVideoView> createState() => _LocalVideoViewState();
}

class _LocalVideoViewState extends State<LocalVideoView> {
  bool _showControls = true;

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    return ValueListenableBuilder<VideoPlayerValue>(
      valueListenable: c,
      builder: (context, v, _) {
        final ratio =
            v.isInitialized && v.aspectRatio > 0 ? v.aspectRatio : 16 / 9;
        return AspectRatio(
          aspectRatio: ratio,
          child: GestureDetector(
            onTap: () => setState(() => _showControls = !_showControls),
            child: Stack(fit: StackFit.expand, children: [
              Container(color: Colors.black),
              if (v.isInitialized) VideoPlayer(c),
              if (!v.isInitialized)
                const Center(child: BrandLoader(size: 52, onDark: true)),
              if (_showControls && v.isInitialized) ...[
                Center(
                  child: IconButton.filled(
                    iconSize: 40,
                    style:
                        IconButton.styleFrom(backgroundColor: Colors.black54),
                    icon: Icon(
                        v.isPlaying ? AppIcons.pauseFill : AppIcons.playFill,
                        color: Colors.white),
                    onPressed: () => v.isPlaying ? c.pause() : c.play(),
                  ),
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: Directionality(
                    textDirection: TextDirection.ltr,
                    child: Container(
                      color: Colors.black45,
                      padding: const EdgeInsets.fromLTRB(10, 4, 10, 6),
                      child: Row(children: [
                        Text(formatDuration(v.position),
                            style: const TextStyle(
                                color: Colors.white, fontSize: 12)),
                        const SizedBox(width: 8),
                        Expanded(
                          child: VideoProgressIndicator(c,
                              allowScrubbing: true,
                              padding: const EdgeInsets.symmetric(vertical: 8)),
                        ),
                        const SizedBox(width: 8),
                        Text(formatDuration(v.duration),
                            style: const TextStyle(
                                color: Colors.white, fontSize: 12)),
                      ]),
                    ),
                  ),
                ),
              ],
            ]),
          ),
        );
      },
    );
  }
}
