import 'package:flutter/material.dart';

import 'package:lingua_play/core/funcations/translation.dart';
import 'package:lingua_play/core/repository/models/assessment.dart';

/// Section header: the skill's icon and name, and e.g. "3 of 10".
class SkillHeader extends StatelessWidget {
  const SkillHeader({super.key, required this.skill, this.trailing});
  final Skill skill;
  final String? trailing;

  @override
  Widget build(BuildContext context) => Row(children: [
        CircleAvatar(
          radius: 16,
          backgroundColor: skill.color.withValues(alpha: 0.15),
          child: Icon(skill.icon, size: 18, color: skill.color),
        ),
        const SizedBox(width: 10),
        Text(skill.labelKey.trans,
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
        const Spacer(),
        if (trailing != null)
          Text(trailing!,
              style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurfaceVariant)),
      ]);
}
