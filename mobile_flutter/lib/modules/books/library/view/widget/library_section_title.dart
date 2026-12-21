import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lingua_play/core/constants/app_strings.dart';
import 'package:lingua_play/core/funcations/translation.dart';
import 'package:lingua_play/modules/books/library/controller/library_bloc.dart';
import 'package:lingua_play/core/components/status_views.dart';

/// "Categories", or "Search results" while searching (a sliver).
class LibrarySectionTitle extends StatelessWidget {
  const LibrarySectionTitle({super.key});

  @override
  Widget build(BuildContext context) {
    final searching = context.select((LibraryBloc b) => b.state.searching);
    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      sliver: SliverToBoxAdapter(
        child: SectionTitle(searching
            ? AppStrings.booksResults.trans
            : AppStrings.booksCategories.trans),
      ),
    );
  }
}
