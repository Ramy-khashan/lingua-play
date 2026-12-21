import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lingua_play/core/components/test_kit/listening/listening_player.dart';
import 'package:lingua_play/core/components/test_kit/mcq_card.dart';
import 'package:lingua_play/core/components/test_kit/passage_card.dart';
import 'package:lingua_play/core/components/test_kit/skill_header.dart';
import 'package:lingua_play/core/constants/app_strings.dart';
import 'package:lingua_play/core/funcations/translation.dart';
import 'package:lingua_play/core/repository/models/assessment.dart';
import 'package:lingua_play/modules/tests/practice/controller/practice_bloc.dart';

/// A text (or audio) and its questions; Check shows the answers, and the
/// listening script.
class PracticeSet extends StatelessWidget {
  const PracticeSet({super.key});

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<PracticeBloc>();
    final state = context.watch<PracticeBloc>().state;
    final set = state.set!;
    final skill = bloc.skill;
    final listening = skill == Skill.listening;
    final revealed = state.revealed;
    final lastSet = state.setsDone >= PracticeBloc.setCount;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      SkillHeader(
          skill: skill,
          trailing: AppStrings.testsNOf.transNamed({
            'n': '${state.setsDone + (revealed ? 0 : 1)}',
            'total': '${PracticeBloc.setCount}'
          })),
      const SizedBox(height: 16),
      if (listening)
        ListeningPlayer(
            key: ValueKey(set.id), script: set.text, level: set.level),
      if (!listening || revealed)
        PassageCard(
            title: set.title,
            text: set.text,
            label: listening ? AppStrings.testsTranscript.trans : null),
      const SizedBox(height: 16),
      for (var i = 0; i < set.questions.length; i++) ...[
        Text(AppStrings.testsQuestionN.transNamed({'n': '${i + 1}'}),
            style: TextStyle(color: skill.color, fontWeight: FontWeight.w800)),
        const SizedBox(height: 6),
        McqCard(
          key: ValueKey('${set.questions[i].id}-$revealed'),
          item: set.questions[i],
          dense: true,
          reveal: revealed,
          initial: state.answers[set.questions[i].id],
          onAnswered: (p) =>
              bloc.add(PracticeSetAnswered(set.questions[i].id, p)),
        ),
        const SizedBox(height: 14),
      ],
      if (!revealed)
        FilledButton(
          onPressed: state.allSetAnswered
              ? () => bloc.add(const PracticeSetChecked())
              : null,
          child: Text(state.allSetAnswered
              ? AppStrings.testsCheck.trans
              : AppStrings.testsAnswerAll.trans),
        )
      else
        FilledButton(
          onPressed: () => bloc.add(const PracticeNextSetPressed()),
          child: Text(lastSet
              ? AppStrings.testsSeeResult.trans
              : AppStrings.testsNextText.trans),
        ),
    ]);
  }
}
