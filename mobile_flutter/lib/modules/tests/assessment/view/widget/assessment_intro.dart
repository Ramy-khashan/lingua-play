import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lingua_play/core/components/adaptive_page.dart';
import 'package:lingua_play/core/constants/app_icons.dart';
import 'package:lingua_play/core/constants/app_strings.dart';
import 'package:lingua_play/core/funcations/translation.dart';
import 'package:lingua_play/core/repository/models/assessment.dart';
import 'package:lingua_play/modules/tests/assessment/controller/assessment_bloc.dart';

/// What the test measures, how long it takes, and Start / Continue.
class AssessmentIntro extends StatelessWidget {
  const AssessmentIntro({super.key});

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<AssessmentBloc>();
    final hasProgress =
        context.select((AssessmentBloc b) => b.state.results.isNotEmpty);
    final scheme = Theme.of(context).colorScheme;
    final placement = bloc.kind == TestKind.placement;
    final plan = bloc.plan;
    return ListView(padding: const EdgeInsets.all(20), children: [
      AdaptivePage(
        child:
            Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(
            placement
                ? AppStrings.testsPlacementIntroTitle.trans
                : AppStrings.testsWeeklyIntroTitle.trans,
            style: Theme.of(context)
                .textTheme
                .headlineSmall
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          Text(
            placement
                ? AppStrings.testsPlacementIntroBody.trans
                : AppStrings.testsWeeklyIntroBody.trans,
            style: TextStyle(color: scheme.onSurfaceVariant, height: 1.5),
          ),
          const SizedBox(height: 16),
          for (final s in assessmentOrder) _SkillRow(skill: s, plan: plan),
          const SizedBox(height: 8),
          Card(
            color: scheme.tertiaryContainer.withValues(alpha: 0.5),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child:
                  Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Icon(AppIcons.timer, color: scheme.onTertiaryContainer),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    AppStrings.testsRules
                        .transNamed({'minutes': '${plan.minutes}'}),
                    style: const TextStyle(height: 1.5),
                  ),
                ),
              ]),
            ),
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: () => bloc.add(const AssessmentStartPressed()),
            icon: const Icon(AppIcons.playFill),
            label: Text(hasProgress
                ? AppStrings.testsResume.trans
                : AppStrings.testsStart.trans),
          ),
          if (hasProgress) ...[
            const SizedBox(height: 8),
            TextButton.icon(
              onPressed: () => bloc.add(const AssessmentRestartPressed()),
              icon: const Icon(AppIcons.arrowCounterClockwise),
              label: Text(AppStrings.testsRestart.trans),
            ),
          ],
        ]),
      ),
    ]);
  }
}

class _SkillRow extends StatelessWidget {
  const _SkillRow({required this.skill, required this.plan});
  final Skill skill;
  final AssessmentPlan plan;

  @override
  Widget build(BuildContext context) {
    final range = {'min': '${plan.mcqMin}', 'max': '${plan.mcqMax}'};
    final n = {'n': '${plan.passages}'};
    final done = context.select((AssessmentBloc b) => b.state.isDone(skill));
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: skill.color.withValues(alpha: 0.15),
          child: Icon(skill.icon, color: skill.color),
        ),
        title: Text(skill.labelKey.trans,
            style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: Text(switch (skill) {
          Skill.grammar => AppStrings.testsPlanGrammar.transNamed(range),
          Skill.vocabulary => AppStrings.testsPlanVocabulary.transNamed(range),
          Skill.reading => AppStrings.testsPlanReading.transNamed(n),
          Skill.listening => AppStrings.testsPlanListening.transNamed(n),
          Skill.writing => AppStrings.testsPlanWriting.trans,
          Skill.speaking => AppStrings.testsPlanSpeaking
              .transNamed({'n': '${plan.speakingTasks}'}),
        }),
        trailing:
            done ? Icon(AppIcons.checkCircleFill, color: skill.color) : null,
      ),
    );
  }
}
