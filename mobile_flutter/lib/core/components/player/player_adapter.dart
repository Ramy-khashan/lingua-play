import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';

import 'package:lingua_play/core/components/player/local_video_view.dart';

/// One interface for YouTube and local videos so the player screen doesn't care.
abstract class PlayerAdapter {
  Stream<Duration> get positions;
  Future<void> init();
  Future<void> play();
  Future<void> pause();
  Future<void> seek(Duration d);
  Future<void> setRate(double r);
  bool get isPlaying;
  Widget view();
  void dispose();
}

class YoutubeAdapter extends PlayerAdapter {
  YoutubeAdapter(this.videoId,
      {this.start = Duration.zero, this.autoPlay = true});
  final String videoId;
  final Duration start;
  final bool autoPlay;

  late final YoutubePlayerController _c = YoutubePlayerController.fromVideoId(
    videoId: videoId,
    autoPlay: autoPlay,
    startSeconds: start.inMilliseconds / 1000,
    params: const YoutubePlayerParams(
      showControls: true,
      showFullscreenButton: false,
      enableCaption: false,
      strictRelatedVideos: true,
      playsInline: true,
      // YouTube rejects embeds that claim to be youtube.com (error 152)
      // or send no origin (153). Identify as this app instead.
      origin: 'https://com.linguaplay.lingua_play',
    ),
  );

  late bool _playing = autoPlay;
  Duration _last = Duration.zero;
  bool _captionsOff = false;

  /// YouTube shows its own captions on some videos even with
  /// enableCaption off; they repeat ours and spoil the listening challenge.
  void _hideCaptions() {
    _captionsOff = true;
    _c.webViewController
        .runJavaScript("player.unloadModule('captions');"
            "player.unloadModule('cc');")
        .catchError((Object _) => _captionsOff = false);
  }

  @override
  Future<void> init() async {}

  /// "Playing" = position is moving forward.
  @override
  Stream<Duration> get positions => _c.videoStateStream.map((s) {
        if (!_captionsOff) _hideCaptions();
        _playing = s.position != _last;
        _last = s.position;
        return s.position;
      });

  @override
  bool get isPlaying => _playing;

  @override
  Future<void> play() => _c.playVideo();

  @override
  Future<void> pause() => _c.pauseVideo();

  @override
  Future<void> seek(Duration d) =>
      _c.seekTo(seconds: d.inMilliseconds / 1000, allowSeekAhead: true);

  @override
  Future<void> setRate(double r) => _c.setPlaybackRate(r);

  @override
  Widget view() => YoutubePlayer(
        controller: _c,
        aspectRatio: 16 / 9,
        // The player screen has its own landscape layout (video beside the
        // transcript); the package's fullscreen would hide it.
        autoFullScreen: false,
        enableFullScreenOnVerticalDrag: false,
      );

  @override
  void dispose() {
    _c.close();
  }
}

class LocalAdapter extends PlayerAdapter {
  LocalAdapter(this.path, {this.start = Duration.zero});
  final String path;
  final Duration start;

  late final VideoPlayerController _c = VideoPlayerController.file(File(path));
  final _pos = StreamController<Duration>.broadcast();
  Timer? _timer;

  @override
  Future<void> init() async {
    await _c.initialize();
    if (start > Duration.zero) await _c.seekTo(start);
    await _c.play();
    _timer = Timer.periodic(const Duration(milliseconds: 200), (_) {
      if (!_pos.isClosed) _pos.add(_c.value.position);
    });
  }

  @override
  Stream<Duration> get positions => _pos.stream;

  @override
  bool get isPlaying => _c.value.isPlaying;

  @override
  Future<void> play() => _c.play();

  @override
  Future<void> pause() => _c.pause();

  @override
  Future<void> seek(Duration d) => _c.seekTo(d);

  @override
  Future<void> setRate(double r) => _c.setPlaybackSpeed(r);

  @override
  Widget view() => LocalVideoView(controller: _c);

  @override
  void dispose() {
    _timer?.cancel();
    _pos.close();
    _c.dispose();
  }
}
