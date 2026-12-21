import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lingua_play/core/components/adaptive_page.dart';
import 'package:lingua_play/core/components/test_kit/level_badge.dart';
import 'package:lingua_play/core/constants/app_enum.dart';
import 'package:lingua_play/core/constants/app_strings.dart';
import 'package:lingua_play/core/funcations/translation.dart';
import 'package:lingua_play/core/repository/models/assessment.dart';
import 'package:lingua_play/modules/tests/practice/controller/practice_bloc.dart';
import 'package:lingua_play/modules/tests/practice/view/widget/practice_mcq.dart';
import 'package:lingua_play/modules/tests/practice/view/widget/practice_production.dart';
import 'package:lingua_play/modules/tests/practice/view/widget/practice_set.dart';
import 'package:lingua_play/modules/tests/practice/view/widget/practice_summary.dart';
import 'package:lingua_play/core/components/brand_loader.dart';
import 'package:lingua_play/core/components/app_snack.dart';
import 'package:lingua_play/core/components/status_views.dart';

/// A short practice test in one exam format.
class PracticeScreen extends StatelessWidget {
  const PracticeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<PracticeBloc>();
    return BlocListener<PracticeBloc, PracticeState>(
      listenWhen: (previous, current) => previous.noticeId != current.noticeId,
      listener: (context, state) => AppSnack(context, state.notice),
      child: Scaffold(
        appBar: AppBar(
          title: Text(bloc.args.style.titleKey.trans),
          actions: [
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 12),
              child:
                  Center(child: LevelBadge(level: bloc.args.level, size: 32)),
            ),
          ],
        ),
        body: SafeArea(
          child: BlocBuilder<PracticeBloc, PracticeState>(
            buildWhen: (previous, current) =>
                previous.status != current.status ||
                previous.done != current.done,
            builder: (context, state) {
              if (state.done) return const _Page(child: PracticeSummary());
              return switch (state.status) {
                RequestStatus.failed => ErrorBox(
                    message: state.error,
                    onRetry: () => bloc.add(const PracticeStarted()),
                  ),
                RequestStatus.success => _Page(
                    child: switch (bloc.skill) {
                      Skill.grammar || Skill.vocabulary => const PracticeMcq(),
                      Skill.reading || Skill.listening => const PracticeSet(),
                      Skill.writing ||
                      Skill.speaking =>
                        const PracticeProduction(),
                    },
                  ),
                _ =>
                  LoadingView(label: AppStrings.testsPreparingPractice.trans),
              };
            },
          ),
        ),
      ),
    );
  }
}

class _Page extends StatelessWidget {
  const _Page({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => ListView(
      padding: const EdgeInsets.all(20),
      children: [AdaptivePage(child: child)]);
}
