import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lingua_play/core/components/adaptive_page.dart';
import 'package:lingua_play/core/components/brand_loader.dart';
import 'package:lingua_play/core/components/status_views.dart';
import 'package:lingua_play/core/constants/app_enum.dart';
import 'package:lingua_play/core/constants/app_icons.dart';
import 'package:lingua_play/core/constants/app_strings.dart';
import 'package:lingua_play/core/funcations/translation.dart';
import 'package:lingua_play/modules/words/quiz/controller/quiz_bloc.dart';
import 'package:lingua_play/modules/words/quiz/view/widget/quiz_question_view.dart';
import 'package:lingua_play/modules/words/quiz/view/widget/quiz_result.dart';

/// Multiple-choice questions on the saved words.
class QuizScreen extends StatelessWidget {
  const QuizScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const _QuizTitle(),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(4),
          child: _QuizProgress(),
        ),
      ),
      body: SafeArea(
        top: false,
        child: BlocBuilder<QuizBloc, QuizState>(
          buildWhen: (previous, current) =>
              previous.status != current.status ||
              previous.finished != current.finished ||
              previous.questions != current.questions,
          builder: (context, state) => switch (state.status) {
            RequestStatus.failed => ErrorBox(
                message: state.error,
                onRetry: () =>
                    context.read<QuizBloc>().add(const QuizStarted()),
              ),
            RequestStatus.success when state.tooFewWords => EmptyState(
                icon: AppIcons.question,
                title: AppStrings.quizTooFew.trans,
              ),
            RequestStatus.success when state.finished => const QuizResult(),
            RequestStatus.success => const AdaptivePage(
                maxWidth: 640,
                padding: EdgeInsets.all(20),
                child: QuizQuestionView(),
              ),
            _ => const LoadingView(),
          },
        ),
      ),
    );
  }
}

class _QuizTitle extends StatelessWidget {
  const _QuizTitle();

  @override
  Widget build(BuildContext context) {
    final (index, total, finished) = context.select((QuizBloc b) =>
        (b.state.index, b.state.questions.length, b.state.finished));
    return Text(total == 0 || finished
        ? AppStrings.wordsQuiz.trans
        : AppStrings.quizQuestionOf
            .transNamed({'n': '${index + 1}', 'total': '$total'}));
  }
}

class _QuizProgress extends StatelessWidget {
  const _QuizProgress();

  @override
  Widget build(BuildContext context) {
    final (index, total) = context
        .select((QuizBloc b) => (b.state.index, b.state.questions.length));
    return LinearProgressIndicator(
        value: total == 0 ? 0 : (index / total).clamp(0.0, 1.0), minHeight: 4);
  }
}
