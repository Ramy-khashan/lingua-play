import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lingua_play/core/constants/app_strings.dart';
import 'package:lingua_play/core/funcations/translation.dart';
import 'package:lingua_play/core/repository/models/assessment.dart';
import 'package:lingua_play/modules/tests/assessment/controller/assessment_bloc.dart';
import 'package:lingua_play/core/components/status_views.dart';

/// What went wrong, Try again, and (inside a section) skipping it.
class SectionError extends StatelessWidget {
  const SectionError({super.key, required this.skill});

  /// The section that failed; null = saving the result failed.
  final Skill? skill;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<AssessmentBloc>();
    final error = context.select((AssessmentBloc b) => b.state.error);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          ErrorBox(message: error),
          const SizedBox(height: 8),
          FilledButton(
            onPressed: () => bloc.add(const AssessmentRetryPressed()),
            child: Text(AppStrings.tryAgain.trans),
          ),
          if (skill != null)
            TextButton(
              onPressed: () => bloc.add(const AssessmentSkipPressed()),
              child: Text(AppStrings.testsSkipSection
                  .transNamed({'skill': skill!.labelKey.trans})),
            ),
        ]),
      ),
    );
  }
}
