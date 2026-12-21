import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lingua_play/config/theme/app_theme.dart';
import 'package:lingua_play/core/components/native_direction.dart';
import 'package:lingua_play/core/constants/app_icons.dart';
import 'package:lingua_play/modules/words/quiz/controller/quiz_bloc.dart';

/// One answer; after picking, the right one turns green and a wrong pick red.
class QuizOption extends StatelessWidget {
  const QuizOption(
      {super.key,
      required this.question,
      required this.index,
      required this.picked});

  final QuizQuestion question;
  final int index;
  final int picked;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final answered = picked >= 0;
    final right = index == question.correct;
    final (Color? bg, IconData? mark) = !answered
        ? (null, null)
        : right
            ? (AppColors.good.withValues(alpha: 0.18), AppIcons.checkCircleFill)
            : index == picked
                ? (AppColors.bad.withValues(alpha: 0.18), AppIcons.xCircleFill)
                : (null, null);
    return Material(
      color: bg ?? scheme.surfaceContainerHighest.withValues(alpha: 0.6),
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: answered
            ? null
            : () => context.read<QuizBloc>().add(QuizAnswered(index)),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          child: Row(children: [
            Expanded(
              child: Text(
                question.options[index],
                textDirection: question.reverse
                    ? TextDirection.ltr
                    : context.nativeDirection,
                style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                    fontFamily: question.reverse ? Brand.readingFont : null),
              ),
            ),
            if (mark != null)
              Icon(mark, color: right ? AppColors.good : AppColors.bad),
          ]),
        ),
      ),
    );
  }
}
