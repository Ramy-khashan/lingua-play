import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lingua_play/core/components/test_kit/skill_header.dart';
import 'package:lingua_play/core/components/test_kit/speaking/speaking_recorder.dart';
import 'package:lingua_play/core/components/test_kit/writing_box.dart';
import 'package:lingua_play/core/constants/app_strings.dart';
import 'package:lingua_play/core/funcations/translation.dart';
import 'package:lingua_play/core/repository/models/assessment.dart';
import 'package:lingua_play/modules/tests/assessment/controller/assessment_bloc.dart';

/// Writing or speaking: the task, the answer box or recorder, and Skip.
class ProductionSection extends StatelessWidget {
  const ProductionSection({super.key, required this.skill});
  final Skill skill;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<AssessmentBloc>();
    final (task, grading, done) = context.select((AssessmentBloc b) =>
        (b.state.task, b.state.grading, b.state.speakingDone));
    if (task == null) return const SizedBox.shrink();
    final total = bloc.plan.speakingTasks;
    final writing = skill == Skill.writing;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      SkillHeader(
          skill: skill,
          trailing: !writing && total > 1
              ? AppStrings.testsNOf
                  .transNamed({'n': '${done + 1}', 'total': '$total'})
              : null),
      const SizedBox(height: 16),
      if (writing)
        WritingBox(
            task: task,
            busy: grading,
            onSubmit: (t) => bloc.add(AssessmentWritingSubmitted(t)))
      else
        SpeakingRecorder(
            key: ValueKey('$done-${task.instructions}'),
            task: task,
            busy: grading,
            onSubmit: (t, secs) =>
                bloc.add(AssessmentSpeakingSubmitted(t, secs))),
      TextButton(
        onPressed:
            grading ? null : () => bloc.add(const AssessmentSkipPressed()),
        child: Text(writing
            ? AppStrings.testsSkipWriting.trans
            : AppStrings.testsSkipSpeaking.trans),
      ),
    ]);
  }
}
