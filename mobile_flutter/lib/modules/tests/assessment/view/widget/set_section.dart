import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lingua_play/core/components/test_kit/listening/listening_player.dart';
import 'package:lingua_play/core/components/test_kit/mcq_card.dart';
import 'package:lingua_play/core/components/test_kit/passage_card.dart';
import 'package:lingua_play/core/components/test_kit/skill_header.dart';
import 'package:lingua_play/core/constants/app_strings.dart';
import 'package:lingua_play/core/funcations/translation.dart';
import 'package:lingua_play/core/repository/models/assessment.dart';
import 'package:lingua_play/modules/tests/assessment/controller/assessment_bloc.dart';

/// Reading or listening: a text (or audio) and its questions, answered
/// together.
class SetSection extends StatelessWidget {
  const SetSection({super.key, required this.skill});
  final Skill skill;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<AssessmentBloc>();
    final state = context.watch<AssessmentBloc>().state;
    final set = state.set;
    if (set == null) return const SizedBox.shrink();
    final all = state.allSetAnswered;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      SkillHeader(
          skill: skill,
          trailing: AppStrings.testsNOf.transNamed({
            'n': '${state.setsDone + 1}',
            'total': '${bloc.plan.passages}'
          })),
      const SizedBox(height: 16),
      if (skill == Skill.listening)
        ListeningPlayer(
            key: ValueKey(set.id), script: set.text, level: set.level)
      else
        PassageCard(title: set.title, text: set.text),
      const SizedBox(height: 16),
      for (var i = 0; i < set.questions.length; i++) ...[
        Text(AppStrings.testsQuestionN.transNamed({'n': '${i + 1}'}),
            style: TextStyle(color: skill.color, fontWeight: FontWeight.w800)),
        const SizedBox(height: 6),
        McqCard(
          key: ValueKey(set.questions[i].id),
          item: set.questions[i],
          dense: true,
          onAnswered: (p) =>
              bloc.add(AssessmentSetAnswered(set.questions[i].id, p)),
        ),
        const SizedBox(height: 14),
      ],
      FilledButton(
        onPressed: all ? () => bloc.add(const AssessmentSetSubmitted()) : null,
        child: Text(
            all ? AppStrings.testsNext.trans : AppStrings.testsAnswerAll.trans),
      ),
    ]);
  }
}
