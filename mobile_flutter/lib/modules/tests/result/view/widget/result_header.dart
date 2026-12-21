import 'package:flutter/material.dart';

import 'package:lingua_play/core/components/test_kit/level_badge.dart';
import 'package:lingua_play/core/constants/app_icons.dart';
import 'package:lingua_play/core/constants/app_strings.dart';
import 'package:lingua_play/core/constants/languages.dart';
import 'package:lingua_play/core/funcations/translation.dart';
import 'package:lingua_play/core/repository/models/assessment.dart';

/// Headline (up, down, same), old → new level, what the level means, and
/// how far into it the learner is.
class ResultHeader extends StatelessWidget {
  const ResultHeader({super.key, required this.result});
  final AssessmentResult result;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final level = result.level;
    final prev = result.previousLevel;
    final idx = cefrIndex(level);
    final next = idx < cefrLevels.length - 1 ? cefrLevels[idx + 1] : null;
    final diff = prev == null ? null : idx - cefrIndex(prev);
    final headline = switch (diff) {
      null => AppStrings.testsHeadNow.trans,
      > 0 => AppStrings.testsHeadUp.trans,
      < 0 => AppStrings.testsHeadDown.trans,
      _ => AppStrings.testsHeadSame.trans,
    };
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final percent = (result.progressInLevel * 100).round();
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Text(headline,
          textAlign: TextAlign.center,
          style: Theme.of(context)
              .textTheme
              .titleLarge
              ?.copyWith(fontWeight: FontWeight.w800)),
      const SizedBox(height: 16),
      Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        if (prev != null && prev != level) ...[
          Opacity(opacity: 0.55, child: LevelBadge(level: prev, size: 56)),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Icon(rtl ? AppIcons.arrowLeft : AppIcons.arrowRight),
          ),
        ],
        LevelBadge(level: level, size: 96),
      ]),
      const SizedBox(height: 12),
      Text('cefr_desc_${level.toLowerCase()}'.trans,
          textAlign: TextAlign.center,
          style: TextStyle(color: scheme.onSurfaceVariant, height: 1.5)),
      if (next != null) ...[
        const SizedBox(height: 18),
        Row(children: [
          Text(level, style: const TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(width: 8),
          Expanded(
            child: LinearProgressIndicator(
              value: result.progressInLevel,
              minHeight: 10,
              borderRadius: BorderRadius.circular(5),
            ),
          ),
          const SizedBox(width: 8),
          Text(next, style: const TextStyle(fontWeight: FontWeight.w700)),
        ]),
        const SizedBox(height: 6),
        Text(
            AppStrings.testsProgressIn.transNamed(
                {'percent': '$percent', 'level': level, 'next': next}),
            textAlign: TextAlign.center,
            style: TextStyle(color: scheme.onSurfaceVariant, fontSize: 13)),
      ],
    ]);
  }
}
