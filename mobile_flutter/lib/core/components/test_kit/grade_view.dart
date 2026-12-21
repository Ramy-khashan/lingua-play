import 'package:flutter/material.dart';

import 'package:lingua_play/core/components/test_kit/level_badge.dart';
import 'package:lingua_play/core/constants/app_strings.dart';
import 'package:lingua_play/core/constants/languages.dart';
import 'package:lingua_play/core/funcations/translation.dart';
import 'package:lingua_play/core/repository/models/assessment.dart';

/// The AI's verdict on writing or speaking: level, feedback, criteria,
/// mistakes and an improved version.
class GradeView extends StatelessWidget {
  const GradeView({super.key, required this.grade, this.showLevel = true});
  final ProductionGrade grade;
  final bool showLevel;

  @override
  Widget build(BuildContext context) {
    final feedback =
        Text(grade.feedbackAr, style: const TextStyle(height: 1.5));
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      if (showLevel)
        Row(children: [
          LevelBadge(level: grade.level, size: 44),
          const SizedBox(width: 12),
          Expanded(child: feedback),
        ])
      else
        feedback,
      const SizedBox(height: 12),
      for (final e in grade.criteria.entries)
        _CriterionRow(name: e.key, score: e.value),
      if (grade.mistakes.isNotEmpty) ...[
        const SizedBox(height: 8),
        Text(AppStrings.testsTopMistakes.trans,
            style: const TextStyle(fontWeight: FontWeight.w800)),
        const SizedBox(height: 4),
        for (final m in grade.mistakes)
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Text('• $m', style: const TextStyle(height: 1.4)),
          ),
      ],
      if ((grade.corrected ?? '').isNotEmpty) _Improved(grade.corrected!),
    ]);
  }
}

class _CriterionRow extends StatelessWidget {
  const _CriterionRow({required this.name, required this.score});
  final String name;
  final double score;

  @override
  Widget build(BuildContext context) {
    final key = 'tests_crit_$name';
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(children: [
        SizedBox(
            width: 104,
            child: Text(key.hasTrans ? key.trans : name,
                style: const TextStyle(fontSize: 13))),
        Expanded(
          child: LinearProgressIndicator(
            value: (score / 6).clamp(0.0, 1.0),
            minHeight: 8,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 8),
        Text(cefrFromScore(score),
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12)),
      ]),
    );
  }
}

class _Improved extends StatelessWidget {
  const _Improved(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => ExpansionTile(
        tilePadding: EdgeInsets.zero,
        title: Text(AppStrings.testsImproved.trans,
            style: const TextStyle(fontWeight: FontWeight.w700)),
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Theme.of(context)
                  .colorScheme
                  .surfaceContainerHighest
                  .withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: SelectableText(text, style: const TextStyle(height: 1.5)),
            ),
          ),
        ],
      );
}
