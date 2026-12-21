import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lingua_play/config/router/app_router_key.dart';
import 'package:lingua_play/core/constants/app_strings.dart';
import 'package:lingua_play/core/funcations/router_handler.dart';
import 'package:lingua_play/core/funcations/translation.dart';
import 'package:lingua_play/core/repository/models/assessment.dart';
import 'package:lingua_play/modules/tests/assessment/controller/assessment_bloc.dart';
import 'package:lingua_play/modules/tests/assessment/view/widget/assessment_body.dart';
import 'package:lingua_play/modules/tests/assessment/view/widget/assessment_intro.dart';
import 'package:lingua_play/modules/tests/assessment/view/widget/leave_dialog.dart';
import 'package:lingua_play/modules/tests/assessment/view/widget/section_stepper.dart';
import 'package:lingua_play/core/components/app_snack.dart';

/// A full test (placement or weekly), from intro to saved result.
class AssessmentScreen extends StatelessWidget {
  const AssessmentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<AssessmentBloc>();
    return MultiBlocListener(
      listeners: [
        BlocListener<AssessmentBloc, AssessmentState>(
          listenWhen: (previous, current) =>
              previous.result == null && current.result != null,
          listener: (context, state) async {
            // The result opens on top; closing it closes the test too, so
            // whoever opened the test waits until the learner has seen it.
            await RouterHandler.navigate(
                context, AppRouterKeys.assessmentResult,
                extra: state.result);
            if (context.mounted) RouterHandler.pop(context);
          },
        ),
        BlocListener<AssessmentBloc, AssessmentState>(
          listenWhen: (previous, current) =>
              previous.noticeId != current.noticeId,
          listener: (context, state) => AppSnack(context, state.notice),
        ),
      ],
      child: BlocBuilder<AssessmentBloc, AssessmentState>(
        buildWhen: (previous, current) =>
            previous.started != current.started ||
            previous.finishing != current.finishing ||
            previous.result != current.result,
        builder: (context, state) => PopScope(
          canPop: !state.started || state.finishing || state.result != null,
          onPopInvokedWithResult: (didPop, _) async {
            if (didPop) return;
            if (await confirmLeaveTest(context) && context.mounted) {
              RouterHandler.pop(context);
            }
          },
          child: Scaffold(
            appBar: AppBar(
              title: Text(bloc.kind == TestKind.placement
                  ? AppStrings.testsPlacement.trans
                  : AppStrings.testsWeekly.trans),
              bottom: state.started ? const SectionStepper() : null,
            ),
            body: SafeArea(
              child: state.started
                  ? const AssessmentBody()
                  : const AssessmentIntro(),
            ),
          ),
        ),
      ),
    );
  }
}
