import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lingua_play/core/funcations/translation.dart';
import 'package:lingua_play/core/repository/books_service.dart';
import 'package:lingua_play/modules/books/library/controller/library_bloc.dart';

/// A scrolling row of book categories (a sliver; hidden while searching).
class CategoryChips extends StatelessWidget {
  const CategoryChips({super.key});

  @override
  Widget build(BuildContext context) {
    final (selected, searching) = context
        .select((LibraryBloc b) => (b.state.category.id, b.state.searching));
    if (searching) return const SliverToBoxAdapter();
    return SliverToBoxAdapter(
      child: SizedBox(
        height: 44,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemCount: bookCategories.length,
          separatorBuilder: (_, __) => const SizedBox(width: 8),
          itemBuilder: (context, i) {
            final c = bookCategories[i];
            return ChoiceChip(
              avatar: Icon(c.icon, size: 18),
              label: Text(c.labelKey.trans),
              selected: selected == c.id,
              onSelected: (_) =>
                  context.read<LibraryBloc>().add(LibraryCategorySelected(c)),
            );
          },
        ),
      ),
    );
  }
}
