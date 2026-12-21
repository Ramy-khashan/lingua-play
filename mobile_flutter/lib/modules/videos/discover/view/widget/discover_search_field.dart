import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lingua_play/core/constants/app_icons.dart';
import 'package:lingua_play/core/constants/app_strings.dart';
import 'package:lingua_play/core/funcations/translation.dart';
import 'package:lingua_play/modules/videos/discover/controller/discover_bloc.dart';

/// Search YouTube in the language being learned.
class DiscoverSearchField extends StatefulWidget {
  const DiscoverSearchField({super.key});

  @override
  State<DiscoverSearchField> createState() => _DiscoverSearchFieldState();
}

class _DiscoverSearchFieldState extends State<DiscoverSearchField> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final (lang, search) =
        context.select((DiscoverBloc b) => (b.state.lang, b.state.search));
    // A shelf was picked: the search box empties.
    return BlocListener<DiscoverBloc, DiscoverState>(
      listenWhen: (previous, current) =>
          previous.search.isNotEmpty && current.search.isEmpty,
      listener: (_, __) => _controller.clear(),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
        child: TextField(
          controller: _controller,
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            hintText: AppStrings.discoverSearchHint
                .transNamed({'lang': 'lang_name_${lang.code}'.trans}),
            prefixIcon: const Icon(AppIcons.magnifyingGlass),
            isDense: true,
            suffixIcon: search.isEmpty
                ? null
                : IconButton(
                    tooltip: AppStrings.booksClearSearch.trans,
                    icon: const Icon(AppIcons.x),
                    onPressed: () => context
                        .read<DiscoverBloc>()
                        .add(const DiscoverSearched('')),
                  ),
          ),
          onSubmitted: (v) =>
              context.read<DiscoverBloc>().add(DiscoverSearched(v)),
        ),
      ),
    );
  }
}
