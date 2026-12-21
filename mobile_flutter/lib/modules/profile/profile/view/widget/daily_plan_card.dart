import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lingua_play/config/app_controller/app_controller_bloc.dart';
import 'package:lingua_play/config/router/app_router_key.dart';
import 'package:lingua_play/config/theme/app_theme.dart';
import 'package:lingua_play/core/constants/app_icons.dart';
import 'package:lingua_play/core/constants/app_strings.dart';
import 'package:lingua_play/core/constants/exam_styles.dart';
import 'package:lingua_play/core/funcations/router_handler.dart';
import 'package:lingua_play/core/funcations/translation.dart';
import 'package:lingua_play/modules/common/navbar/controller/navbar_bloc.dart';
import 'package:lingua_play/modules/profile/profile/controller/profile_bloc.dart';
import 'package:lingua_play/modules/profile/profile/view/widget/plan_task.dart';

/// A line of encouragement and three small tasks for today, ticked off from
/// what the learner actually did.
class DailyPlanCard extends StatelessWidget {
  const DailyPlanCard({super.key});

  static const _messages = 7;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<ProfileBloc>().state;
    final settings = context.select((AppControllerBloc b) => b.state.settings);
    final scheme = Theme.of(context).colorScheme;
    final level = state.myLevel?.level ?? settings.level;
    final weakest = state.weakest;
    final now = DateTime.now();
    final minutes = state.stats.todayMinutes;
    final due = state.dueCount;
    final practiced = state.practicedOn(now);
    final watched = minutes >= 10;
    final reviewed = state.stats.todayReviews > 0 || due == 0;
    final done = [practiced, watched, reviewed].where((x) => x).length;
    final streak = state.stats.streak;
    final day = now.difference(DateTime(now.year)).inDays;
    final message = 'plan_msg_${day % _messages}'
        .transNamed({'lang': 'lang_name_${settings.lang.code}'.trans});

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(children: [
              Expanded(
                child: Text(AppStrings.profilePlanTitle.trans,
                    style: const TextStyle(
                        fontWeight: FontWeight.w800, fontSize: 16)),
              ),
              Text('$done/3',
                  style: TextStyle(
                      fontWeight: FontWeight.w800, color: scheme.primary)),
            ]),
            const SizedBox(height: 6),
            Text(
              done == 3
                  ? streak > 1
                      ? AppStrings.profilePlanAllDoneStreak
                          .transNamed({'n': '$streak'})
                      : AppStrings.profilePlanAllDone.trans
                  : '$message\n${'plan_level_${level.toLowerCase()}'.trans}',
              style: TextStyle(color: scheme.onSurfaceVariant, height: 1.5),
            ),
            const SizedBox(height: 6),
            PlanTask(
              done: practiced,
              icon: weakest.icon,
              color: weakest.color,
              title: AppStrings.profileTaskPractice
                  .transNamed({'skill': weakest.labelKey.trans}),
              subtitle: AppStrings.profileTaskPracticeSub
                  .transNamed({'level': level}),
              onTap: () => RouterHandler.navigate(
                  context, AppRouterKeys.practice,
                  extra: PracticeArgs(generalStyle(weakest), level)),
            ),
            PlanTask(
              done: watched,
              icon: AppIcons.monitorPlay,
              color: AppColors.bad,
              title: AppStrings.profileTaskWatch.trans,
              subtitle:
                  AppStrings.profileTaskWatchSub.transNamed({'n': '$minutes'}),
              onTap: () =>
                  context.read<NavbarBloc>().add(const NavbarTabSelected(1)),
            ),
            PlanTask(
              done: reviewed,
              icon: AppIcons.cards,
              color: AppColors.streak,
              title: AppStrings.profileTaskReview.trans,
              subtitle: due > 0
                  ? AppStrings.wordsDueN.transNamed({'n': '$due'})
                  : AppStrings.wordsNoneDue.trans,
              onTap: () => RouterHandler.navigate(context,
                  due > 0 ? AppRouterKeys.review : AppRouterKeys.words),
            ),
          ],
        ),
      ),
    );
  }
}
