import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lingua_play/core/components/test_kit/mcq_card.dart';
import 'package:lingua_play/core/components/test_kit/skill_header.dart';
import 'package:lingua_play/core/constants/app_icons.dart';
import 'package:lingua_play/core/constants/app_strings.dart';
import 'package:lingua_play/core/funcations/translation.dart';
import 'package:lingua_play/modules/tests/practice/controller/practice_bloc.dart';
import 'package:lingua_play/core/components/status_views.dart';

/// One question at a time, with the answer and note shown after picking.
class PracticeMcq extends StatelessWidget {
  const PracticeMcq({super.key});

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<PracticeBloc>();
    final (items, index, picked) = context.select(
        (PracticeBloc b) => (b.state.items, b.state.index, b.state.picked));
    if (items.isEmpty) {
      return EmptyState(
          icon: AppIcons.question, title: AppStrings.testsNoQuestions.trans);
    }
    final item = items[index];
    final last = index + 1 >= items.length;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      SkillHeader(
          skill: bloc.skill,
          trailing: AppStrings.testsNOf
              .transNamed({'n': '${index + 1}', 'total': '${items.length}'})),
      const SizedBox(height: 6),
      LinearProgressIndicator(
        value: (index + 1) / items.length,
        minHeight: 4,
        color: bloc.skill.color,
        borderRadius: BorderRadius.circular(2),
      ),
      const SizedBox(height: 20),
      McqCard(
          key: ValueKey(item.id),
          item: item,
          reveal: true,
          onAnswered: (p) => bloc.add(PracticeMcqAnswered(p))),
      const SizedBox(height: 16),
      if (picked >= 0)
        FilledButton(
          onPressed: () => bloc.add(const PracticeNextPressed()),
          child: Text(last
              ? AppStrings.testsSeeResult.trans
              : AppStrings.testsNextQuestion.trans),
        ),
    ]);
  }
}
