import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lingua_play/core/constants/languages.dart';
import 'package:lingua_play/core/funcations/translation.dart';
import 'package:lingua_play/modules/common/on_boarding/controller/on_boarding_bloc.dart';
import 'package:lingua_play/modules/common/on_boarding/view/widget/language_choice.dart';

class LearnLanguageList extends StatelessWidget {
  const LearnLanguageList({super.key});

  @override
  Widget build(BuildContext context) {
    final picked = context.select((OnBoardingBloc b) => b.state.learn);
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    return ListView(
      children: [
        for (final l in LearningLanguage.values)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: LanguageChoice(
              selected: l == picked,
              onTap: () =>
                  context.read<OnBoardingBloc>().add(OnBoardingLearnPicked(l)),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
              child: Row(
                children: [
                  Text(l.flag, style: const TextStyle(fontSize: 30)),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('lang_name_${l.code}'.trans,
                            style: const TextStyle(
                                fontSize: 18, fontWeight: FontWeight.w800)),
                        Text(l.englishName, style: TextStyle(color: muted)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
