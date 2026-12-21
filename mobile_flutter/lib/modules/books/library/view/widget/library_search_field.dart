import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lingua_play/core/constants/app_icons.dart';
import 'package:lingua_play/core/constants/app_strings.dart';
import 'package:lingua_play/core/funcations/translation.dart';
import 'package:lingua_play/modules/books/library/controller/library_bloc.dart';

/// Search free books by title or author (a sliver).
class LibrarySearchField extends StatefulWidget {
  const LibrarySearchField({super.key});

  @override
  State<LibrarySearchField> createState() => _LibrarySearchFieldState();
}

class _LibrarySearchFieldState extends State<LibrarySearchField> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final searching = context.select((LibraryBloc b) => b.state.searching);
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
        child: TextField(
          controller: _controller,
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            hintText: AppStrings.booksSearchHint.trans,
            prefixIcon: const Icon(AppIcons.magnifyingGlass),
            isDense: true,
            suffixIcon: searching
                ? IconButton(
                    tooltip: AppStrings.booksClearSearch.trans,
                    icon: const Icon(AppIcons.x),
                    onPressed: () {
                      _controller.clear();
                      context
                          .read<LibraryBloc>()
                          .add(const LibrarySearched(''));
                    },
                  )
                : null,
          ),
          onSubmitted: (v) =>
              context.read<LibraryBloc>().add(LibrarySearched(v)),
        ),
      ),
    );
  }
}
