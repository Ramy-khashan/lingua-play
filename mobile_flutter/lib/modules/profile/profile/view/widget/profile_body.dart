import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lingua_play/core/components/status_views.dart';
import 'package:lingua_play/core/constants/app_enum.dart';
import 'package:lingua_play/core/constants/app_strings.dart';
import 'package:lingua_play/core/funcations/translation.dart';
import 'package:lingua_play/modules/profile/profile/controller/profile_bloc.dart';
import 'package:lingua_play/modules/profile/profile/view/widget/cefr_progress.dart';
import 'package:lingua_play/modules/profile/profile/view/widget/continue_section.dart';
import 'package:lingua_play/modules/profile/profile/view/widget/daily_plan_card.dart';
import 'package:lingua_play/modules/profile/profile/view/widget/due_card.dart';
import 'package:lingua_play/modules/profile/profile/view/widget/goal_card.dart';
import 'package:lingua_play/modules/profile/profile/view/widget/leaderboard.dart';
import 'package:lingua_play/modules/profile/profile/view/widget/level_card.dart';
import 'package:lingua_play/modules/profile/profile/view/widget/profile_header.dart';
import 'package:lingua_play/modules/profile/profile/view/widget/saved_words_card.dart';
import 'package:lingua_play/modules/profile/profile/view/widget/stats_grid.dart';
import 'package:lingua_play/modules/profile/profile/view/widget/week_chart.dart';
import 'package:lingua_play/modules/profile/profile/view/widget/word_of_day_card.dart';

/// Today on one side and progress on the other when there's room; one
/// column on a phone held upright.
class ProfileBody extends StatelessWidget {
  const ProfileBody({super.key});

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<ProfileBloc>();
    return RefreshIndicator(
      onRefresh: () async {
        bloc.add(const ProfileRefreshed());
        await bloc.stream.firstWhere((s) => s.status != RequestStatus.loading);
      },
      child: LayoutBuilder(
        builder: (context, constraints) => SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
          child: constraints.maxWidth >= 840
              ? const Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: _Today()),
                    SizedBox(width: 20),
                    Expanded(child: _Progress()),
                  ],
                )
              : Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 640),
                    child: const Column(children: [_Today(), _Progress()]),
                  ),
                ),
        ),
      ),
    );
  }
}

class _Today extends StatelessWidget {
  const _Today();

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ProfileHeader(),
        SizedBox(height: 12),
        GoalCard(),
        SizedBox(height: 12),
        LevelCard(),
        SizedBox(height: 12),
        DailyPlanCard(),
        DueCard(),
        WordOfDayCard(),
        ContinueSection(),
      ],
    );
  }
}

class _Progress extends StatelessWidget {
  const _Progress();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionTitle(AppStrings.profileLevelOverTime.trans),
        const CefrProgress(),
        SectionTitle(AppStrings.wordsTitle.trans),
        const SavedWordsCard(),
        SectionTitle(AppStrings.profileStats.trans),
        const StatsGrid(),
        SectionTitle(AppStrings.profileLast7.trans),
        const WeekChart(),
        SectionTitle(AppStrings.profileLeaderboard.trans),
        const Leaderboard(),
      ],
    );
  }
}
