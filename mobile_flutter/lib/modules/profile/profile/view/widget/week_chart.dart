import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lingua_play/config/theme/app_theme.dart';
import 'package:lingua_play/core/constants/app_strings.dart';
import 'package:lingua_play/core/funcations/translation.dart';
import 'package:lingua_play/modules/profile/profile/controller/profile_bloc.dart';

/// XP for each of the last seven days; today in the streak colour.
class WeekChart extends StatelessWidget {
  const WeekChart({super.key});

  @override
  Widget build(BuildContext context) {
    final days = context.select((ProfileBloc b) => b.state.stats.last7);
    final scheme = Theme.of(context).colorScheme;
    final maxXp = days.fold<int>(1, (m, d) => d.xp > m ? d.xp : m);
    final now = DateTime.now();
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 16, 12, 10),
        child: SizedBox(
          height: 140,
          child: Semantics(
            label: AppStrings.profileWeekLabel
                .transNamed({'xp': '${days.fold<int>(0, (s, d) => s + d.xp)}'}),
            child: ExcludeSemantics(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (final d in days)
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Text('${d.xp}', style: const TextStyle(fontSize: 10)),
                          const SizedBox(height: 4),
                          TweenAnimationBuilder<double>(
                            tween: Tween(end: 90 * d.xp / maxXp + 3),
                            duration: const Duration(milliseconds: 400),
                            curve: Curves.easeOutCubic,
                            builder: (_, h, __) => Container(
                              height: h,
                              margin: const EdgeInsets.symmetric(horizontal: 6),
                              decoration: BoxDecoration(
                                color: DateUtils.isSameDay(d.day, now)
                                    ? AppColors.streak
                                    : scheme.primary,
                                borderRadius: BorderRadius.circular(6),
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text('day_short_${d.day.weekday}'.trans,
                              maxLines: 1,
                              style: const TextStyle(fontSize: 10)),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
