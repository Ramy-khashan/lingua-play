import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lingua_play/config/theme/app_theme.dart';
import 'package:lingua_play/core/components/native_direction.dart';
import 'package:lingua_play/core/constants/app_strings.dart';
import 'package:lingua_play/core/funcations/translation.dart';
import 'package:lingua_play/modules/words/quiz/controller/quiz_bloc.dart';
import 'package:lingua_play/modules/words/quiz/view/widget/quiz_option.dart';

/// The word or meaning asked about, four options, then "next".
class QuizQuestionView extends StatelessWidget {
  const QuizQuestionView({super.key});

  @override
  Widget build(BuildContext context) {
    final (q, picked, isLast) = context.select(
        (QuizBloc b) => (b.state.current, b.state.picked, b.state.isLast));
    if (q == null) return const SizedBox.shrink();
    final scheme = Theme.of(context).colorScheme;
    return ListView(
      children: [
        const SizedBox(height: 8),
        Text(
            (q.reverse ? AppStrings.quizWhichWord : AppStrings.quizWhatMeans)
                .trans,
            textAlign: TextAlign.center,
            style: TextStyle(color: scheme.onSurfaceVariant)),
        const SizedBox(height: 12),
        Text(q.reverse ? q.word.meaningAr! : q.word.lemma,
            textAlign: TextAlign.center,
            textDirection:
                q.reverse ? context.nativeDirection : TextDirection.ltr,
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w800,
                fontFamily: q.reverse ? null : Brand.readingFont)),
        if (!q.reverse && q.word.context != null) ...[
          const SizedBox(height: 10),
          Text('“${q.word.context}”',
              textAlign: TextAlign.center,
              textDirection: TextDirection.ltr,
              style: TextStyle(
                  fontStyle: FontStyle.italic,
                  fontFamily: Brand.readingFont,
                  color: scheme.onSurfaceVariant)),
        ],
        const SizedBox(height: 24),
        for (var i = 0; i < q.options.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: QuizOption(question: q, index: i, picked: picked),
          ),
        const SizedBox(height: 8),
        AnimatedOpacity(
          opacity: picked >= 0 ? 1 : 0,
          duration: const Duration(milliseconds: 200),
          child: FilledButton(
            onPressed: picked >= 0
                ? () => context.read<QuizBloc>().add(const QuizNextPressed())
                : null,
            child:
                Text((isLast ? AppStrings.quizResult : AppStrings.next).trans),
          ),
        ),
      ],
    );
  }
}
