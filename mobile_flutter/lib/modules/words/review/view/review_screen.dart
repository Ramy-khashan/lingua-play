import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lingua_play/core/components/adaptive_page.dart';
import 'package:lingua_play/core/components/brand_loader.dart';
import 'package:lingua_play/core/components/status_views.dart';
import 'package:lingua_play/core/constants/app_enum.dart';
import 'package:lingua_play/core/constants/app_strings.dart';
import 'package:lingua_play/core/funcations/translation.dart';
import 'package:lingua_play/modules/words/review/controller/review_bloc.dart';
import 'package:lingua_play/modules/words/review/view/widget/grade_buttons.dart';
import 'package:lingua_play/modules/words/review/view/widget/review_card.dart';
import 'package:lingua_play/modules/words/review/view/widget/review_summary.dart';

/// Flashcards for the words due today.
class ReviewScreen extends StatelessWidget {
  const ReviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(AppStrings.wordsReview.trans),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(4),
          child: _ReviewProgress(),
        ),
      ),
      body: BlocBuilder<ReviewBloc, ReviewState>(
        buildWhen: (previous, current) =>
            previous.status != current.status ||
            previous.finished != current.finished,
        builder: (context, state) => switch (state.status) {
          RequestStatus.failed => ErrorBox(
              message: state.error,
              onRetry: () =>
                  context.read<ReviewBloc>().add(const ReviewStarted()),
            ),
          RequestStatus.success when state.finished => const ReviewSummary(),
          RequestStatus.success => const SafeArea(
              top: false,
              child: AdaptivePage(
                maxWidth: 640,
                padding: EdgeInsets.all(16),
                child: Column(children: [
                  Expanded(child: ReviewCard()),
                  SizedBox(height: 16),
                  GradeButtons(),
                ]),
              ),
            ),
          _ => const LoadingView(),
        },
      ),
    );
  }
}

class _ReviewProgress extends StatelessWidget {
  const _ReviewProgress();

  @override
  Widget build(BuildContext context) {
    final progress = context.select((ReviewBloc b) => b.state.progress);
    return TweenAnimationBuilder<double>(
      tween: Tween(end: progress),
      duration: const Duration(milliseconds: 250),
      builder: (_, v, __) => LinearProgressIndicator(value: v, minHeight: 4),
    );
  }
}
