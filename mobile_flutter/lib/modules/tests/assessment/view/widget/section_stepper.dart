import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lingua_play/modules/tests/assessment/controller/assessment_bloc.dart';

/// Six bars under the title: done sections full, the current one faint.
class SectionStepper extends StatelessWidget implements PreferredSizeWidget {
  const SectionStepper({super.key});

  @override
  Size get preferredSize => const Size.fromHeight(28);

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AssessmentBloc>().state;
    final current = state.section;
    final idle = Theme.of(context).colorScheme.surfaceContainerHighest;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
      child: Row(children: [
        for (final s in assessmentOrder)
          Expanded(
            child: Container(
              height: 6,
              margin: const EdgeInsets.symmetric(horizontal: 2),
              decoration: BoxDecoration(
                color: state.isDone(s)
                    ? s.color
                    : s == current
                        ? s.color.withValues(alpha: 0.45)
                        : idle,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ),
      ]),
    );
  }
}
