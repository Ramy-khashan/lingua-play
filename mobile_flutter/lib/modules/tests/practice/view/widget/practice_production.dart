import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lingua_play/core/components/test_kit/skill_header.dart';
import 'package:lingua_play/core/components/test_kit/speaking/speaking_recorder.dart';
import 'package:lingua_play/core/components/test_kit/writing_box.dart';
import 'package:lingua_play/core/repository/models/assessment.dart';
import 'package:lingua_play/modules/tests/practice/controller/practice_bloc.dart';

/// A writing or speaking task, graded by the AI.
class PracticeProduction extends StatelessWidget {
  const PracticeProduction({super.key});

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<PracticeBloc>();
    final (task, grading) =
        context.select((PracticeBloc b) => (b.state.task, b.state.grading));
    if (task == null) return const SizedBox.shrink();
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      SkillHeader(skill: bloc.skill),
      const SizedBox(height: 16),
      if (bloc.skill == Skill.writing)
        WritingBox(
            task: task,
            busy: grading,
            onSubmit: (t) => bloc.add(PracticeWritingSubmitted(t)))
      else
        SpeakingRecorder(
            task: task,
            busy: grading,
            onSubmit: (t, secs) =>
                bloc.add(PracticeSpeakingSubmitted(t, secs))),
    ]);
  }
}
