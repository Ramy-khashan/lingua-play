import 'package:flutter/material.dart';

import 'package:lingua_play/config/theme/app_theme.dart';
import 'package:lingua_play/core/constants/app_icons.dart';
import 'package:lingua_play/core/constants/app_strings.dart';
import 'package:lingua_play/core/funcations/translation.dart';

/// Days in a row with some learning.
class StreakBadge extends StatelessWidget {
  const StreakBadge({super.key, required this.streak});
  final int streak;

  @override
  Widget build(BuildContext context) {
    final on = streak > 0;
    return Semantics(
      label: AppStrings.profileStreakLabel.transNamed({'n': '$streak'}),
      child: ExcludeSemantics(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: AppColors.streak.withValues(alpha: on ? 0.15 : 0.06),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(on ? AppIcons.fireFill : AppIcons.fire,
                size: 22,
                color: on
                    ? AppColors.streak
                    : Theme.of(context).colorScheme.outline),
            const SizedBox(width: 4),
            Text('$streak',
                style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 18,
                    color: AppColors.streak)),
          ]),
        ),
      ),
    );
  }
}
