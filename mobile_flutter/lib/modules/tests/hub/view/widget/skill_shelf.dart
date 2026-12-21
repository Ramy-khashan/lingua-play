import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lingua_play/config/router/app_router_key.dart';
import 'package:lingua_play/core/constants/exam_styles.dart';
import 'package:lingua_play/core/funcations/router_handler.dart';
import 'package:lingua_play/core/funcations/translation.dart';
import 'package:lingua_play/core/repository/models/assessment.dart';
import 'package:lingua_play/modules/tests/hub/controller/tests_hub_bloc.dart';
import 'package:lingua_play/modules/tests/hub/view/widget/style_card.dart';

/// One skill's practice formats in a sideways row.
class SkillShelf extends StatelessWidget {
  const SkillShelf({super.key, required this.skill});
  final Skill skill;

  @override
  Widget build(BuildContext context) {
    final level = context.select((TestsHubBloc b) => b.state.level);
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          Icon(skill.icon, color: skill.color, size: 20),
          const SizedBox(width: 8),
          Text(skill.labelKey.trans,
              style:
                  const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
        ]),
        const SizedBox(height: 8),
        SizedBox(
          height: 122,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              for (final st in stylesFor(skill))
                StyleCard(
                  style: st,
                  onTap: () => RouterHandler.navigate(
                      context, AppRouterKeys.practice,
                      extra: PracticeArgs(st, level)),
                ),
            ],
          ),
        ),
      ]),
    );
  }
}
