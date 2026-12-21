import 'package:flutter/material.dart';

import 'package:lingua_play/core/constants/app_strings.dart';
import 'package:lingua_play/core/funcations/translation.dart';
import 'package:lingua_play/core/repository/models/assessment.dart';

/// Strongest and weakest skill side by side (when they differ).
class StrengthCards extends StatelessWidget {
  const StrengthCards({super.key, required this.result});
  final AssessmentResult result;

  @override
  Widget build(BuildContext context) {
    final strongest = result.strongest;
    final weakest = result.weakest;
    if (strongest == null ||
        weakest == null ||
        strongest.skill == weakest.skill) {
      return const SizedBox.shrink();
    }
    return IntrinsicHeight(
      child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Expanded(
            child: _Highlight(
                title: AppStrings.testsStrongest.trans,
                note: AppStrings.testsStrongNote.trans,
                result: strongest)),
        const SizedBox(width: 10),
        Expanded(
            child: _Highlight(
                title: AppStrings.testsWeakest.trans,
                note: AppStrings.testsWeakNote.trans,
                result: weakest)),
      ]),
    );
  }
}

class _Highlight extends StatelessWidget {
  const _Highlight(
      {required this.title, required this.note, required this.result});
  final String title;
  final String note;
  final SkillResult result;

  @override
  Widget build(BuildContext context) {
    final s = result.skill;
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title,
              style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                  fontSize: 12)),
          const SizedBox(height: 6),
          Row(children: [
            Icon(s.icon, color: s.color),
            const SizedBox(width: 6),
            Expanded(
                child: Text(s.labelKey.trans,
                    style: const TextStyle(fontWeight: FontWeight.w800))),
            Text(result.level,
                style: TextStyle(color: s.color, fontWeight: FontWeight.w800)),
          ]),
          const SizedBox(height: 4),
          Text(note, style: const TextStyle(fontSize: 12)),
        ]),
      ),
    );
  }
}
