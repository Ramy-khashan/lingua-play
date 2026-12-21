import 'package:flutter/material.dart';

import 'package:lingua_play/core/components/adaptive_page.dart';
import 'package:lingua_play/core/components/test_kit/grade_view.dart';
import 'package:lingua_play/core/constants/app_icons.dart';
import 'package:lingua_play/core/constants/app_strings.dart';
import 'package:lingua_play/core/funcations/router_handler.dart';
import 'package:lingua_play/core/funcations/translation.dart';
import 'package:lingua_play/core/repository/models/assessment.dart';
import 'package:lingua_play/modules/tests/result/view/widget/level_plan_card.dart';
import 'package:lingua_play/modules/tests/result/view/widget/result_header.dart';
import 'package:lingua_play/modules/tests/result/view/widget/skill_bars.dart';
import 'package:lingua_play/modules/tests/result/view/widget/strength_cards.dart';

/// What a full test (placement or weekly) found, and what to do next.
class AssessmentResultScreen extends StatelessWidget {
  const AssessmentResultScreen({super.key, required this.result});
  final AssessmentResult result;

  @override
  Widget build(BuildContext context) {
    final production = result.skills.where((s) => s.grade != null).toList();
    return Scaffold(
      appBar: AppBar(
          title: Text(AppStrings.testsResultTitle.trans),
          automaticallyImplyLeading: false),
      body: SafeArea(
        child: ListView(padding: const EdgeInsets.all(20), children: [
          AdaptivePage(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ResultHeader(result: result),
                const SizedBox(height: 24),
                SkillBars(result: result),
                const SizedBox(height: 20),
                StrengthCards(result: result),
                const SizedBox(height: 20),
                for (final p in production) ...[
                  Text(
                      AppStrings.testsRatingOf
                          .transNamed({'skill': p.skill.labelKey.trans}),
                      style: const TextStyle(
                          fontWeight: FontWeight.w800, fontSize: 17)),
                  const SizedBox(height: 8),
                  GradeView(grade: p.grade!),
                  const SizedBox(height: 16),
                ],
                LevelPlanCard(level: result.level, weakest: result.weakest),
                const SizedBox(height: 20),
                FilledButton.icon(
                  onPressed: () => RouterHandler.pop(context),
                  icon: const Icon(AppIcons.checkCircle),
                  label: Text(AppStrings.testsLetsGo.trans),
                ),
              ],
            ),
          ),
        ]),
      ),
    );
  }
}
