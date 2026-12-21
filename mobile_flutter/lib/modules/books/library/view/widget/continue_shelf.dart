import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lingua_play/config/router/app_router_key.dart';
import 'package:lingua_play/core/components/book_cover.dart';
import 'package:lingua_play/core/constants/app_strings.dart';
import 'package:lingua_play/core/funcations/router_handler.dart';
import 'package:lingua_play/core/funcations/translation.dart';
import 'package:lingua_play/core/repository/models/models.dart';
import 'package:lingua_play/modules/books/library/controller/library_bloc.dart';
import 'package:lingua_play/core/components/status_views.dart';

/// Books the learner has started, newest first (a sliver).
class ContinueShelf extends StatelessWidget {
  const ContinueShelf({super.key});

  @override
  Widget build(BuildContext context) {
    final shelf = context.select((LibraryBloc b) => b.state.shelf);
    if (shelf.isEmpty) return const SliverToBoxAdapter();
    return SliverList.list(children: [
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: SectionTitle(AppStrings.booksContinue.trans),
      ),
      SizedBox(
        height: 214,
        child: ListView.separated(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          scrollDirection: Axis.horizontal,
          itemCount: shelf.length,
          separatorBuilder: (_, __) => const SizedBox(width: 14),
          itemBuilder: (_, i) => _ShelfBook(progress: shelf[i]),
        ),
      ),
    ]);
  }
}

class _ShelfBook extends StatelessWidget {
  const _ShelfBook({required this.progress});
  final BookProgress progress;

  @override
  Widget build(BuildContext context) {
    final percent = (progress.percent * 100).round();
    return SizedBox(
      width: 112,
      child: Semantics(
        button: true,
        label: progress.title,
        child: GestureDetector(
          onTap: () => RouterHandler.navigate(context, AppRouterKeys.reader,
              extra: progress.toMeta()),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            BookCover(
                title: progress.title,
                author: progress.author,
                url: progress.coverUrl,
                progress: progress.percent),
            const SizedBox(height: 8),
            Text(
              AppStrings.booksPercentRead.transNamed({'percent': '$percent'}),
              style: TextStyle(
                  fontSize: 12,
                  color: Theme.of(context).colorScheme.onSurfaceVariant),
            ),
          ]),
        ),
      ),
    );
  }
}
