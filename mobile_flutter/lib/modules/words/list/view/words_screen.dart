import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lingua_play/core/components/brand_loader.dart';
import 'package:lingua_play/core/components/centered_sliver.dart';
import 'package:lingua_play/core/components/status_views.dart';
import 'package:lingua_play/core/constants/app_enum.dart';
import 'package:lingua_play/core/constants/app_strings.dart';
import 'package:lingua_play/core/funcations/translation.dart';
import 'package:lingua_play/modules/words/list/controller/words_bloc.dart';
import 'package:lingua_play/modules/words/list/view/widget/practice_row.dart';
import 'package:lingua_play/modules/words/list/view/widget/words_list.dart';
import 'package:lingua_play/modules/words/list/view/widget/words_search.dart';

/// Every saved word, with review, quiz and dictation on top.
class WordsScreen extends StatelessWidget {
  const WordsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(AppStrings.wordsTitle.trans)),
      body: BlocBuilder<WordsBloc, WordsState>(
        buildWhen: (previous, current) => previous.status != current.status,
        builder: (context, state) => switch (state.status) {
          RequestStatus.failed => ErrorBox(
              message: state.error,
              onRetry: () =>
                  context.read<WordsBloc>().add(const WordsStarted()),
            ),
          RequestStatus.success => const _WordsBody(),
          _ => const LoadingView(),
        },
      ),
    );
  }
}

class _WordsBody extends StatelessWidget {
  const _WordsBody();

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<WordsBloc>();
    return RefreshIndicator(
      onRefresh: () async {
        bloc.add(const WordsRefreshed());
        await bloc.stream.firstWhere((s) => s.status != RequestStatus.loading);
      },
      child: const CustomScrollView(
        slivers: [
          CenteredSliver(
            top: 8,
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [PracticeRow(), SizedBox(height: 16), WordsSearch()],
              ),
            ),
          ),
          CenteredSliver(top: 8, bottom: 32, sliver: WordsList()),
        ],
      ),
    );
  }
}
