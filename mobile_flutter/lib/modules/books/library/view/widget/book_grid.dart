import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lingua_play/config/router/app_router_key.dart';
import 'package:lingua_play/core/components/book_cover.dart';
import 'package:lingua_play/core/funcations/router_handler.dart';
import 'package:lingua_play/core/repository/models/models.dart';
import 'package:lingua_play/modules/books/library/controller/library_bloc.dart';

/// Book covers in a grid: about three across on an upright phone, more on
/// wider screens (a sliver).
class BookGrid extends StatelessWidget {
  const BookGrid({super.key});

  @override
  Widget build(BuildContext context) {
    final books = context.select((LibraryBloc b) => b.state.books);
    return SliverPadding(
      padding: const EdgeInsets.all(16),
      sliver: SliverGrid(
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 160,
          mainAxisSpacing: 22,
          crossAxisSpacing: 16,
          childAspectRatio: 0.47,
        ),
        delegate: SliverChildBuilderDelegate(
          (_, i) => _BookTile(book: books[i]),
          childCount: books.length,
        ),
      ),
    );
  }
}

class _BookTile extends StatelessWidget {
  const _BookTile({required this.book});
  final BookMeta book;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      label: book.title,
      child: GestureDetector(
        onTap: () =>
            RouterHandler.navigate(context, AppRouterKeys.reader, extra: book),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          BookCover(title: book.title, author: book.author, url: book.coverUrl),
          const SizedBox(height: 10),
          Directionality(
            textDirection: TextDirection.ltr,
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(book.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 12.5,
                      height: 1.25)),
              if (book.author != null)
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Text(book.author!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                          color: scheme.onSurfaceVariant, fontSize: 11.5)),
                ),
            ]),
          ),
        ]),
      ),
    );
  }
}
