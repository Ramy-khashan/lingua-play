import 'package:flutter/material.dart';

import 'package:lingua_play/core/constants/app_strings.dart';
import 'package:lingua_play/core/funcations/translation.dart';
import 'package:lingua_play/core/repository/models/assessment.dart';

/// Each skill's level as a bar, and which skills were skipped.
class SkillBars extends StatelessWidget {
  const SkillBars({super.key, required this.result});
  final AssessmentResult result;

  @override
  Widget build(BuildContext context) {
    final skipped = result.skills.where((s) => s.skipped).toList();
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Text(AppStrings.testsSkillsDetail.trans,
          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 17)),
      const SizedBox(height: 10),
      for (final s in result.skills) _SkillBar(result: s),
      if (skipped.isNotEmpty)
        Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Text(
            AppStrings.testsSkipped.transNamed({
              'skills': skipped
                  .map((s) => s.skill.labelKey.trans)
                  .join(AppStrings.listSeparator.trans)
            }),
            style: TextStyle(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                fontSize: 13),
          ),
        ),
    ]);
  }
}

class _SkillBar extends StatelessWidget {
  const _SkillBar({required this.result});
  final SkillResult result;

  @override
  Widget build(BuildContext context) {
    final s = result.skill;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(children: [
        Icon(s.icon, color: s.color, size: 20),
        const SizedBox(width: 8),
        SizedBox(
            width: 96,
            child: Text(s.labelKey.trans,
                maxLines: 1, overflow: TextOverflow.ellipsis)),
        Expanded(
          child: LinearProgressIndicator(
            value: result.skipped ? 0 : (result.score / 6).clamp(0.03, 1.0),
            minHeight: 8,
            color: s.color,
            backgroundColor: s.color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 10),
        SizedBox(
          width: 44,
          child: Text(
            result.skipped ? '—' : result.level,
            textAlign: TextAlign.center,
            style: TextStyle(fontWeight: FontWeight.w800, color: s.color),
          ),
        ),
      ]),
    );
  }
}
