import 'package:flutter/material.dart';

import 'package:lingua_play/config/router/app_router_key.dart';
import 'package:lingua_play/core/constants/app_icons.dart';
import 'package:lingua_play/core/constants/app_strings.dart';
import 'package:lingua_play/core/funcations/router_handler.dart';
import 'package:lingua_play/core/funcations/text_utils.dart';
import 'package:lingua_play/core/funcations/translation.dart';
import 'package:lingua_play/core/repository/models/models.dart';

/// A video: thumbnail with its length and a "done" tick, how far the
/// learner got, the title, and channel · sentences · level.
class VideoCard extends StatelessWidget {
  const VideoCard({
    super.key,
    required this.video,
    this.progress,
    this.compact = false,
    this.onLongPress,
  });

  final VideoItem video;
  final VideoProgress? progress;

  /// A wider, shorter thumbnail (for "continue" on the profile).
  final bool compact;
  final VoidCallback? onLongPress;

  double get _watched {
    final p = progress;
    final total = (video.durationSec ?? 0) * 1000;
    if (p == null) return 0;
    if (p.completed) return 1;
    if (total == 0) return 0;
    return (p.positionMs / total).clamp(0.0, 1.0);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final watched = _watched;
    final youtube = video.source == VideoSource.youtube;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => RouterHandler.navigate(context, AppRouterKeys.player,
            extra: video.id),
        onLongPress: onLongPress,
        child:
            Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          AspectRatio(
            aspectRatio: compact ? 2.2 : 16 / 9,
            child: _Thumbnail(video: video, done: progress?.completed ?? false),
          ),
          if (watched > 0)
            LinearProgressIndicator(value: watched, minHeight: 3),
          Padding(
            padding: const EdgeInsets.all(12),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Directionality(
                textDirection: TextDirection.ltr,
                child: Text(video.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w700)),
              ),
              const SizedBox(height: 4),
              Row(children: [
                Icon(youtube ? AppIcons.youtubeLogoFill : AppIcons.folderSimple,
                    size: 16,
                    color: youtube ? const Color(0xFFE5322D) : scheme.primary),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    [
                      if (video.channel != null) video.channel!,
                      AppStrings.videosSentences
                          .transNamed({'count': '${video.cueCount}'}),
                      if (video.level != null) video.level!,
                    ].join('  ·  '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style:
                        TextStyle(color: scheme.onSurfaceVariant, fontSize: 12),
                  ),
                ),
              ]),
            ]),
          ),
        ]),
      ),
    );
  }
}

class _Thumbnail extends StatelessWidget {
  const _Thumbnail({required this.video, required this.done});
  final VideoItem video;
  final bool done;

  @override
  Widget build(BuildContext context) {
    return Stack(fit: StackFit.expand, children: [
      video.thumbnailUrl != null
          ? Image.network(video.thumbnailUrl!,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => const _Placeholder())
          : const _Placeholder(),
      if (video.durationSec != null)
        PositionedDirectional(
          end: 8,
          bottom: 8,
          child: DurationBadge(Duration(seconds: video.durationSec!)),
        ),
      if (done)
        const PositionedDirectional(
          start: 8,
          top: 8,
          child: CircleAvatar(
            radius: 14,
            backgroundColor: Color(0xFF10B981),
            child:
                Icon(AppIcons.checkCircleFill, size: 20, color: Colors.white),
          ),
        ),
    ]);
  }
}

class _Placeholder extends StatelessWidget {
  const _Placeholder();

  @override
  Widget build(BuildContext context) {
    final s = Theme.of(context).colorScheme;
    return ColoredBox(
      color: s.primaryContainer,
      child: Icon(AppIcons.filmSlate, size: 48, color: s.onPrimaryContainer),
    );
  }
}

/// "12:34" on a dark pill, over a thumbnail.
class DurationBadge extends StatelessWidget {
  const DurationBadge(this.duration, {super.key, this.small = false});
  final Duration duration;
  final bool small;

  @override
  Widget build(BuildContext context) => Container(
        padding: EdgeInsets.symmetric(horizontal: small ? 5 : 6, vertical: 2),
        decoration: BoxDecoration(
            color: Colors.black87, borderRadius: BorderRadius.circular(6)),
        child: Text(formatDuration(duration),
            textDirection: TextDirection.ltr,
            style: TextStyle(
                color: Colors.white,
                fontSize: small ? 11 : 12,
                fontFeatures: const [FontFeature.tabularFigures()])),
      );
}
