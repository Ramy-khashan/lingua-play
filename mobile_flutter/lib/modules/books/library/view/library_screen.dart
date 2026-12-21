import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lingua_play/config/router/app_router_key.dart';
import 'package:lingua_play/core/constants/app_enum.dart';
import 'package:lingua_play/core/constants/app_strings.dart';
import 'package:lingua_play/core/funcations/router_handler.dart';
import 'package:lingua_play/core/funcations/translation.dart';
import 'package:lingua_play/modules/books/library/controller/library_bloc.dart';
import 'package:lingua_play/modules/books/library/view/widget/book_grid.dart';
import 'package:lingua_play/modules/books/library/view/widget/category_chips.dart';
import 'package:lingua_play/modules/books/library/view/widget/continue_shelf.dart';
import 'package:lingua_play/modules/books/library/view/widget/import_book_button.dart';
import 'package:lingua_play/modules/books/library/view/widget/library_footer.dart';
import 'package:lingua_play/modules/books/library/view/widget/library_search_field.dart';
import 'package:lingua_play/modules/books/library/view/widget/library_section_title.dart';
import 'package:lingua_play/core/components/top_bar/lp_top_bar.dart';

class LibraryScreen extends StatelessWidget {
  const LibraryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final lang = context.select((LibraryBloc b) => b.state.lang);
    return BlocListener<LibraryBloc, LibraryState>(
      listenWhen: (previous, current) =>
          current.openedCount != previous.openedCount,
      listener: (context, state) => RouterHandler.navigate(
          context, AppRouterKeys.reader,
          extra: state.opened),
      child: Scaffold(
        appBar: LpTopBar(
          subtitle: AppStrings.booksSubtitle
              .transNamed({'lang': 'lang_name_${lang.code}'.trans}),
          actions: const [ImportBookButton()],
        ),
        body: RefreshIndicator(
          onRefresh: () async {
            final bloc = context.read<LibraryBloc>()
              ..add(const LibraryRefreshed());
            await bloc.stream
                .firstWhere((s) => s.status != RequestStatus.loading);
          },
          child: const CustomScrollView(slivers: [
            LibrarySearchField(),
            ContinueShelf(),
            LibrarySectionTitle(),
            CategoryChips(),
            BookGrid(),
            LibraryFooter(),
          ]),
        ),
      ),
    );
  }
}
