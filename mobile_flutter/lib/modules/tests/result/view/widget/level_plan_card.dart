import 'package:flutter/material.dart';

import 'package:lingua_play/core/constants/app_icons.dart';
import 'package:lingua_play/core/constants/app_strings.dart';
import 'package:lingua_play/core/funcations/translation.dart';
import 'package:lingua_play/core/repository/models/assessment.dart';

/// A few concrete next steps for this level, starting with the weakest
/// skill.
class LevelPlanCard extends StatelessWidget {
  const LevelPlanCard({super.key, required this.level, required this.weakest});
  final String level;
  final SkillResult? weakest;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final tips = [
      if (weakest != null)
        AppStrings.testsPlanWeakest
            .transNamed({'skill': weakest!.skill.labelKey.trans}),
      for (var i = 0; i < 3; i++) 'tests_tip_${level.toLowerCase()}_$i'.trans,
      AppStrings.testsPlanWeekly.trans,
    ];
    return Card(
      color: scheme.primaryContainer.withValues(alpha: 0.45),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Icon(AppIcons.mapTrifold, color: scheme.primary),
            const SizedBox(width: 8),
            Text(AppStrings.testsYourPlan.trans,
                style:
                    const TextStyle(fontWeight: FontWeight.w800, fontSize: 17)),
          ]),
          const SizedBox(height: 8),
          for (final t in tips)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child:
                  Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('• '),
                Expanded(child: Text(t, style: const TextStyle(height: 1.45))),
              ]),
            ),
        ]),
      ),
    );
  }
}
