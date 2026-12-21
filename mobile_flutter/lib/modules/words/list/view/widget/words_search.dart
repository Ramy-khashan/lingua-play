import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lingua_play/core/constants/app_icons.dart';
import 'package:lingua_play/core/constants/app_strings.dart';
import 'package:lingua_play/core/funcations/translation.dart';
import 'package:lingua_play/modules/words/list/controller/words_bloc.dart';

/// Search box and the review-state filter chips.
class WordsSearch extends StatelessWidget {
  const WordsSearch({super.key});

  static const _labels = {
    WordFilter.all: AppStrings.wordsFilterAll,
    WordFilter.due: AppStrings.wordsFilterDue,
    WordFilter.learning: AppStrings.wordsFilterLearning,
    WordFilter.mastered: AppStrings.wordsFilterMastered,
  };

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<WordsBloc>();
    final (filter, total) =
        context.select((WordsBloc b) => (b.state.filter, b.state.words.length));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          decoration: InputDecoration(
            hintText: AppStrings.wordsSearchHint.trans,
            prefixIcon: const Icon(AppIcons.magnifyingGlass),
            isDense: true,
          ),
          onChanged: (v) => bloc.add(WordsQueryChanged(v)),
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 44,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              for (final f in WordFilter.values)
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: 8),
                  child: ChoiceChip(
                    label: Text(f == WordFilter.all
                        ? _labels[f]!.transNamed({'n': '$total'})
                        : _labels[f]!.trans),
                    selected: filter == f,
                    onSelected: (_) => bloc.add(WordsFilterChanged(f)),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
