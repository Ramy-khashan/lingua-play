import 'package:flutter/material.dart';

import 'package:lingua_play/core/constants/app_icons.dart';
import 'package:lingua_play/core/constants/app_strings.dart';
import 'package:lingua_play/core/funcations/translation.dart';
import 'package:lingua_play/core/repository/models/models.dart';

/// The fetched video before it is added: thumbnail, title, channel,
/// sentence count, and a note when the AI wrote the subtitles.
class DraftCard extends StatelessWidget {
  const DraftCard({super.key, required this.draft});
  final VideoDraft draft;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        if (draft.thumbnailUrl != null)
          AspectRatio(
              aspectRatio: 16 / 9,
              child: Image.network(draft.thumbnailUrl!, fit: BoxFit.cover)),
        Padding(
          padding: const EdgeInsets.all(12),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Directionality(
              textDirection: TextDirection.ltr,
              child: Text(draft.title,
                  style: const TextStyle(fontWeight: FontWeight.w700)),
            ),
            const SizedBox(height: 4),
            Text(
                [
                  if (draft.channel != null) draft.channel!,
                  AppStrings.videosSentences
                      .transNamed({'count': '${draft.cues.length}'}),
                ].join('  ·  '),
                style: TextStyle(color: scheme.onSurfaceVariant)),
            if (draft.aiCaptions)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Row(children: [
                  Icon(AppIcons.sparkle, size: 16, color: scheme.tertiary),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(AppStrings.addAiCaptions.trans,
                        style: const TextStyle(fontSize: 12)),
                  ),
                ]),
              ),
          ]),
        ),
      ]),
    );
  }
}
