import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lingua_play/config/router/app_router_key.dart';
import 'package:lingua_play/config/theme/app_theme.dart';
import 'package:lingua_play/core/constants/app_icons.dart';
import 'package:lingua_play/core/constants/app_strings.dart';
import 'package:lingua_play/core/funcations/router_handler.dart';
import 'package:lingua_play/core/funcations/translation.dart';
import 'package:lingua_play/modules/words/list/controller/words_bloc.dart';
import 'package:lingua_play/modules/words/list/view/widget/practice_card.dart';

/// Review (due words), quiz (4+ words) and dictation (1+ word).
class PracticeRow extends StatelessWidget {
  const PracticeRow({super.key});

  @override
  Widget build(BuildContext context) {
    final (total, due) = context
        .select((WordsBloc b) => (b.state.words.length, b.state.dueCount));
    final review = PracticeCard(
      color: AppColors.streak,
      icon: AppIcons.cards,
      title: AppStrings.wordsReview.trans,
      subtitle: due == 0
          ? AppStrings.wordsNoneDue.trans
          : AppStrings.wordsDueN.transNamed({'n': '$due'}),
      enabled: due > 0,
      onTap: () => RouterHandler.navigate(context, AppRouterKeys.review),
    );
    final quiz = PracticeCard(
      color: Brand.indigo,
      icon: AppIcons.question,
      title: AppStrings.wordsQuiz.trans,
      subtitle: AppStrings.wordsQuizSub.trans,
      enabled: total >= 4,
      onTap: () => RouterHandler.navigate(context, AppRouterKeys.quiz),
    );
    final dictation = PracticeCard(
      color: const Color(0xFF0D9488),
      icon: AppIcons.keyboard,
      title: AppStrings.wordsDictation.trans,
      subtitle: AppStrings.wordsDictationSub.trans,
      enabled: total >= 1,
      onTap: () => RouterHandler.navigate(context, AppRouterKeys.dictation),
    );
    return LayoutBuilder(
      builder: (context, constraints) => constraints.maxWidth >= 640
          ? Row(children: [
              Expanded(child: review),
              const SizedBox(width: 10),
              Expanded(child: quiz),
              const SizedBox(width: 10),
              Expanded(child: dictation),
            ])
          : Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              review,
              const SizedBox(height: 10),
              Row(children: [
                Expanded(child: quiz),
                const SizedBox(width: 10),
                Expanded(child: dictation),
              ]),
            ]),
    );
  }
}
