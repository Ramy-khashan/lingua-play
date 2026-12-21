import 'package:flutter/material.dart';

import 'package:lingua_play/config/router/app_router_key.dart';
import 'package:lingua_play/core/constants/app_icons.dart';
import 'package:lingua_play/core/constants/app_strings.dart';
import 'package:lingua_play/core/funcations/router_handler.dart';
import 'package:lingua_play/core/funcations/translation.dart';
import 'package:lingua_play/core/repository/youtube_service.dart';
import 'package:lingua_play/modules/videos/add_video/view/add_video_sheet.dart';
import 'package:lingua_play/modules/videos/library/view/widget/video_card.dart';

/// A YouTube result: opens it when it's already in the library, otherwise
/// offers to add it.
class HitTile extends StatelessWidget {
  const HitTile({super.key, required this.hit, this.libraryId});
  final YoutubeHit hit;
  final String? libraryId;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final inLibrary = libraryId != null;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => inLibrary
            ? RouterHandler.navigate(context, AppRouterKeys.player,
                extra: libraryId)
            : showAddVideoSheet(context, initialUrl: hit.url),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SizedBox(
            width: 150,
            child: AspectRatio(
              aspectRatio: 16 / 9,
              child: Stack(fit: StackFit.expand, children: [
                Image.network(hit.thumbnailUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) =>
                        ColoredBox(color: scheme.primaryContainer)),
                if (hit.duration != null)
                  PositionedDirectional(
                    end: 4,
                    bottom: 4,
                    child: DurationBadge(hit.duration!, small: true),
                  ),
              ]),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Directionality(
                      textDirection: TextDirection.ltr,
                      child: Text(hit.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              fontWeight: FontWeight.w600, fontSize: 13.5)),
                    ),
                    const SizedBox(height: 4),
                    Text(hit.channel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                            color: scheme.onSurfaceVariant, fontSize: 12)),
                    const SizedBox(height: 6),
                    Row(children: [
                      Icon(
                          inLibrary
                              ? AppIcons.checkCircleFill
                              : AppIcons.plusCircle,
                          size: 16,
                          color: inLibrary
                              ? const Color(0xFF10B981)
                              : scheme.primary),
                      const SizedBox(width: 4),
                      Text(
                          inLibrary
                              ? AppStrings.discoverInLibrary.trans
                              : AppStrings.discoverAdd.trans,
                          style: TextStyle(
                              fontSize: 12,
                              color: inLibrary ? null : scheme.primary)),
                    ]),
                  ]),
            ),
          ),
        ]),
      ),
    );
  }
}
