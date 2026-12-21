import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lingua_play/core/components/adaptive_page.dart';
import 'package:lingua_play/core/constants/app_strings.dart';
import 'package:lingua_play/core/funcations/translation.dart';
import 'package:lingua_play/core/repository/models/assessment.dart';
import 'package:lingua_play/modules/tests/assessment/controller/assessment_bloc.dart';
import 'package:lingua_play/modules/tests/assessment/view/widget/mcq_section.dart';
import 'package:lingua_play/modules/tests/assessment/view/widget/section_error.dart';
import 'package:lingua_play/modules/tests/assessment/view/widget/set_section.dart';
import 'package:lingua_play/modules/tests/assessment/view/widget/production_section.dart';
import 'package:lingua_play/core/components/brand_loader.dart';

/// The current section, or loading / error / working out the result.
class AssessmentBody extends StatelessWidget {
  const AssessmentBody({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.select((AssessmentBloc b) => b.state.section);
    final (loading, error, finishing) = context.select((AssessmentBloc b) =>
        (b.state.loading, b.state.error, b.state.finishing));
    if (error.isNotEmpty) return SectionError(skill: s);
    if (finishing || s == null) {
      return LoadingView(label: AppStrings.testsComputing.trans);
    }
    if (loading) {
      return LoadingView(
          label: switch (s) {
        Skill.reading => AppStrings.testsPreparingReading.trans,
        Skill.listening => AppStrings.testsPreparingListening.trans,
        Skill.writing || Skill.speaking => AppStrings.testsPreparingTask.trans,
        _ => AppStrings.testsPreparingQuestion.trans,
      });
    }
    return ListView(padding: const EdgeInsets.all(20), children: [
      AdaptivePage(
        child: switch (s) {
          Skill.grammar || Skill.vocabulary => McqSection(skill: s),
          Skill.reading || Skill.listening => SetSection(skill: s),
          Skill.writing || Skill.speaking => ProductionSection(skill: s),
        },
      ),
    ]);
  }
}
