import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lingua_play/config/theme/app_theme.dart';
import 'package:lingua_play/core/constants/app_strings.dart';
import 'package:lingua_play/core/funcations/srs.dart';
import 'package:lingua_play/core/funcations/translation.dart';
import 'package:lingua_play/modules/words/review/controller/review_bloc.dart';

/// "Flip" before the meaning shows, then the four grades with when each
/// would bring the word back.
class GradeButtons extends StatelessWidget {
  const GradeButtons({super.key});

  @override
  Widget build(BuildContext context) {
    final (word, flipped) =
        context.select((ReviewBloc b) => (b.state.current, b.state.flipped));
    if (word == null) return const SizedBox.shrink();
    if (!flipped) {
      return SizedBox(
        width: double.infinity,
        child: FilledButton(
          onPressed: () =>
              context.read<ReviewBloc>().add(const ReviewFlipped()),
          child: Text(AppStrings.reviewFlip.trans),
        ),
      );
    }
    final srs = SrsState.of(word);
    final primary = Theme.of(context).colorScheme.primary;
    return Row(children: [
      _GradeButton(
          grade: ReviewGrade.again,
          label: AppStrings.reviewAgain,
          color: AppColors.bad,
          srs: srs),
      _GradeButton(
          grade: ReviewGrade.hard,
          label: AppStrings.reviewHard,
          color: AppColors.warn,
          srs: srs),
      _GradeButton(
          grade: ReviewGrade.good,
          label: AppStrings.reviewGood,
          color: AppColors.good,
          srs: srs),
      _GradeButton(
          grade: ReviewGrade.easy,
          label: AppStrings.reviewEasy,
          color: primary,
          srs: srs),
    ]);
  }
}

class _GradeButton extends StatelessWidget {
  const _GradeButton({
    required this.grade,
    required this.label,
    required this.color,
    required this.srs,
  });

  final ReviewGrade grade;
  final String label;
  final Color color;
  final SrsState srs;

  static const _units = {
    IntervalUnit.minutes: AppStrings.intervalMinutes,
    IntervalUnit.hours: AppStrings.intervalHours,
    IntervalUnit.days: AppStrings.intervalDays,
    IntervalUnit.months: AppStrings.intervalMonths,
  };

  @override
  Widget build(BuildContext context) {
    final (n, unit) = intervalOf(scheduleNext(srs, grade));
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 3),
        child: FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: color,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 10),
          ),
          onPressed: () => context.read<ReviewBloc>().add(ReviewGraded(grade)),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text(label.trans,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w800)),
            Text(_units[unit]!.transNamed({'n': '$n'}),
                style: const TextStyle(fontSize: 11)),
          ]),
        ),
      ),
    );
  }
}
