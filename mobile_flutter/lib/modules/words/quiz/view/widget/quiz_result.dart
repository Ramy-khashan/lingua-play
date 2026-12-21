import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lingua_play/core/components/status_views.dart';
import 'package:lingua_play/core/constants/app_icons.dart';
import 'package:lingua_play/core/constants/app_strings.dart';
import 'package:lingua_play/core/funcations/router_handler.dart';
import 'package:lingua_play/core/funcations/translation.dart';
import 'package:lingua_play/modules/words/quiz/controller/quiz_bloc.dart';

/// Score, then leave or take another quiz.
class QuizResult extends StatelessWidget {
  const QuizResult({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.read<QuizBloc>().state;
    final total = state.questions.length;
    return EmptyState(
      icon: AppIcons.trophy,
      title: AppStrings.quizScore
          .transNamed({'score': '${state.score}', 'total': '$total'}),
      subtitle: (state.score == total
              ? AppStrings.quizPerfect
              : AppStrings.quizKeepGoing)
          .trans,
      action: Wrap(
        spacing: 8,
        runSpacing: 8,
        alignment: WrapAlignment.center,
        children: [
          OutlinedButton(
            onPressed: () => RouterHandler.pop(context),
            child: Text(AppStrings.close.trans),
          ),
          FilledButton(
            onPressed: () =>
                context.read<QuizBloc>().add(const QuizRestarted()),
            child: Text(AppStrings.quizAnother.trans),
          ),
        ],
      ),
    );
  }
}
