import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lingua_play/config/app_controller/app_controller_bloc.dart';
import 'package:lingua_play/core/constants/app_strings.dart';
import 'package:lingua_play/core/funcations/translation.dart';
import 'package:lingua_play/modules/profile/profile/controller/profile_bloc.dart';

/// Today's XP against the daily goal.
class GoalCard extends StatelessWidget {
  const GoalCard({super.key});

  @override
  Widget build(BuildContext context) {
    final xp = context.select((ProfileBloc b) => b.state.stats.todayXp);
    final goal =
        context.select((AppControllerBloc b) => b.state.settings.dailyGoalXp);
    final pct = goal == 0 ? 0.0 : (xp / goal).clamp(0.0, 1.0).toDouble();
    final scheme = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(children: [
          SizedBox(
            width: 64,
            height: 64,
            child: Stack(alignment: Alignment.center, children: [
              TweenAnimationBuilder<double>(
                tween: Tween(end: pct),
                duration: const Duration(milliseconds: 500),
                curve: Curves.easeOutCubic,
                builder: (_, v, __) => SizedBox.expand(
                  child: CircularProgressIndicator(
                    value: v,
                    strokeWidth: 7,
                    backgroundColor: scheme.surfaceContainerHighest,
                    strokeCap: StrokeCap.round,
                  ),
                ),
              ),
              Text('${(pct * 100).round()}%',
                  style: const TextStyle(fontWeight: FontWeight.w800)),
            ]),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(AppStrings.profileTodayGoal.trans,
                    style: const TextStyle(
                        fontWeight: FontWeight.w800, fontSize: 16)),
                const SizedBox(height: 4),
                Text(
                  pct >= 1
                      ? AppStrings.profileGoalDone.transNamed({'xp': '$xp'})
                      : AppStrings.profileGoalOf
                          .transNamed({'xp': '$xp', 'goal': '$goal'}),
                  style: TextStyle(color: scheme.onSurfaceVariant),
                ),
              ],
            ),
          ),
        ]),
      ),
    );
  }
}
