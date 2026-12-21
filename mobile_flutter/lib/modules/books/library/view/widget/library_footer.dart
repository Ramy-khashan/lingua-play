import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lingua_play/core/constants/app_enum.dart';
import 'package:lingua_play/core/constants/app_strings.dart';
import 'package:lingua_play/core/funcations/translation.dart';
import 'package:lingua_play/modules/books/library/controller/library_bloc.dart';
import 'package:lingua_play/core/components/brand_loader.dart';
import 'package:lingua_play/core/components/status_views.dart';

/// Under the grid: a loader, an error with retry, "load more", or
/// "no books" (a sliver).
class LibraryFooter extends StatelessWidget {
  const LibraryFooter({super.key});

  @override
  Widget build(BuildContext context) {
    return SliverPadding(
      padding: const EdgeInsets.only(bottom: 32),
      sliver: SliverToBoxAdapter(
        child: BlocBuilder<LibraryBloc, LibraryState>(
          buildWhen: (previous, current) =>
              previous.status != current.status ||
              previous.hasMore != current.hasMore ||
              previous.books.isEmpty != current.books.isEmpty,
          builder: (context, state) {
            final bloc = context.read<LibraryBloc>();
            return Center(
              child: switch (state.status) {
                RequestStatus.loading ||
                RequestStatus.init =>
                  const BrandLoader(size: 40),
                RequestStatus.failed => ErrorBox(
                    message: state.error,
                    onRetry: () => bloc.add(state.books.isEmpty
                        ? const LibraryRefreshed()
                        : const LibraryMoreRequested()),
                  ),
                _ when state.hasMore => OutlinedButton(
                    onPressed: () => bloc.add(const LibraryMoreRequested()),
                    child: Text(AppStrings.booksLoadMore.trans),
                  ),
                _ when state.books.isEmpty => Text(AppStrings.booksEmpty.trans),
                _ => const SizedBox.shrink(),
              },
            );
          },
        ),
      ),
    );
  }
}
