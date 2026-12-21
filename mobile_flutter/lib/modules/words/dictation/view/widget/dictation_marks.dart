import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lingua_play/config/theme/app_theme.dart';
import 'package:lingua_play/core/funcations/text_utils.dart';
import 'package:lingua_play/modules/words/dictation/controller/dictation_bloc.dart';

/// The sentence with each word green (typed right) or red, and the score.
class DictationMarks extends StatelessWidget {
  const DictationMarks({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<DictationBloc>().state;
    final words = wordRegex
        .allMatches(state.current ?? '')
        .map((m) => m.group(0)!)
        .toList();
    final good = state.score >= DictationBloc.passMark;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Directionality(
          textDirection: TextDirection.ltr,
          child: Wrap(spacing: 6, runSpacing: 6, children: [
            for (var k = 0; k < words.length && k < state.marks.length; k++)
              Text(words[k],
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w700,
                    fontFamily: Brand.readingFont,
                    color: state.marks[k] ? AppColors.good : AppColors.bad,
                    decoration:
                        state.marks[k] ? null : TextDecoration.underline,
                  )),
          ]),
        ),
        const SizedBox(height: 12),
        Text('${(state.score * 100).round()}%',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w800,
              color:
                  good ? AppColors.good : Theme.of(context).colorScheme.error,
            )),
      ],
    );
  }
}
