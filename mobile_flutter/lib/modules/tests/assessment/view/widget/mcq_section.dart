import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lingua_play/core/components/test_kit/mcq_card.dart';
import 'package:lingua_play/core/components/test_kit/skill_header.dart';
import 'package:lingua_play/core/constants/app_strings.dart';
import 'package:lingua_play/core/funcations/translation.dart';
import 'package:lingua_play/core/repository/models/assessment.dart';
import 'package:lingua_play/modules/tests/assessment/controller/assessment_bloc.dart';

/// Grammar or vocabulary: one adaptive question at a time.
class McqSection extends StatelessWidget {
  const McqSection({super.key, required this.skill});
  final Skill skill;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<AssessmentBloc>();
    final (item, answered) =
        context.select((AssessmentBloc b) => (b.state.item, b.state.answered));
    if (item == null) return const SizedBox.shrink();
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      SkillHeader(
          skill: skill,
          trailing:
              AppStrings.testsQuestionN.transNamed({'n': '${answered + 1}'})),
      const SizedBox(height: 6),
      LinearProgressIndicator(
        value: min(1, answered / bloc.plan.mcqMax),
        minHeight: 4,
        borderRadius: BorderRadius.circular(2),
        color: skill.color,
      ),
      const SizedBox(height: 24),
      McqCard(
        key: ValueKey(item.id),
        item: item,
        onAnswered: (p) => bloc.add(AssessmentMcqAnswered(p)),
      ),
    ]);
  }
}
