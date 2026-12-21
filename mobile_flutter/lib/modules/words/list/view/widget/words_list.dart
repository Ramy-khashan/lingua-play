import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lingua_play/core/components/status_views.dart';
import 'package:lingua_play/core/constants/app_icons.dart';
import 'package:lingua_play/core/constants/app_strings.dart';
import 'package:lingua_play/core/funcations/translation.dart';
import 'package:lingua_play/modules/words/list/controller/words_bloc.dart';
import 'package:lingua_play/modules/words/list/view/widget/word_tile.dart';

/// The filtered words, or a hint on how to save some.
class WordsList extends StatelessWidget {
  const WordsList({super.key});

  @override
  Widget build(BuildContext context) {
    final words = context.select((WordsBloc b) => b.state.shown);
    if (words.isEmpty) {
      return SliverToBoxAdapter(
        child: EmptyState(
          icon: AppIcons.bookmarkSimple,
          title: AppStrings.wordsEmptyTitle.trans,
          subtitle: AppStrings.wordsEmptyBody.trans,
        ),
      );
    }
    return SliverList.separated(
      itemCount: words.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (_, i) => WordTile(word: words[i]),
    );
  }
}
