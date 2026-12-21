import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lingua_play/core/components/adaptive_page.dart';
import 'package:lingua_play/core/constants/app_enum.dart';
import 'package:lingua_play/core/constants/app_strings.dart';
import 'package:lingua_play/core/funcations/translation.dart';
import 'package:lingua_play/core/repository/models/assessment.dart';
import 'package:lingua_play/modules/tests/hub/controller/tests_hub_bloc.dart';
import 'package:lingua_play/modules/tests/hub/view/widget/full_tests_row.dart';
import 'package:lingua_play/modules/tests/hub/view/widget/history_section.dart';
import 'package:lingua_play/modules/tests/hub/view/widget/level_chooser.dart';
import 'package:lingua_play/modules/tests/hub/view/widget/skill_shelf.dart';
import 'package:lingua_play/core/components/brand_loader.dart';
import 'package:lingua_play/core/components/status_views.dart';
import 'package:lingua_play/core/components/top_bar/lp_top_bar.dart';

/// The Tests tab: full tests, practice formats by skill, past tests.
class TestsScreen extends StatelessWidget {
  const TestsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: LpTopBar(subtitle: AppStrings.testsSubtitle.trans),
      body: BlocBuilder<TestsHubBloc, TestsHubState>(
        buildWhen: (previous, current) => previous.status != current.status,
        builder: (context, state) => switch (state.status) {
          RequestStatus.failed => ErrorBox(
              message: state.error,
              onRetry: () =>
                  context.read<TestsHubBloc>().add(const TestsHubStarted()),
            ),
          RequestStatus.success => const _HubList(),
          _ => const LoadingView(),
        },
      ),
    );
  }
}

class _HubList extends StatelessWidget {
  const _HubList();

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<TestsHubBloc>();
    return RefreshIndicator(
      onRefresh: () async {
        bloc.add(const TestsHubRefreshed());
        await bloc.stream.firstWhere((s) => s.status != RequestStatus.loading);
      },
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
        children: [
          AdaptivePage(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const FullTestsRow(),
                const SizedBox(height: 20),
                const LevelChooser(),
                const SizedBox(height: 16),
                for (final skill in Skill.values) SkillShelf(skill: skill),
                const SizedBox(height: 6),
                const HistorySection(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
