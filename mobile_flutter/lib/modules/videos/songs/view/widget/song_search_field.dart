import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lingua_play/core/components/adaptive_page.dart';
import 'package:lingua_play/core/constants/app_icons.dart';
import 'package:lingua_play/core/constants/app_strings.dart';
import 'package:lingua_play/core/funcations/translation.dart';
import 'package:lingua_play/modules/videos/songs/controller/songs_bloc.dart';

/// Searches LRCLIB as the learner types.
class SongSearchField extends StatefulWidget {
  const SongSearchField({super.key});

  @override
  State<SongSearchField> createState() => _SongSearchFieldState();
}

class _SongSearchFieldState extends State<SongSearchField> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _clear() {
    _controller.clear();
    context.read<SongsBloc>().add(const SongsQueryChanged(''));
  }

  @override
  Widget build(BuildContext context) {
    final (inSearch, searching) =
        context.select((SongsBloc b) => (b.state.inSearch, b.state.searching));
    return AdaptivePage(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      child: TextField(
        controller: _controller,
        textInputAction: TextInputAction.search,
        decoration: InputDecoration(
          hintText: AppStrings.songsSearchHint.trans,
          prefixIcon: const Icon(AppIcons.magnifyingGlass),
          isDense: true,
          suffixIcon: searching
              ? const Padding(
                  padding: EdgeInsets.all(12),
                  child: SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(strokeWidth: 2)))
              : inSearch
                  ? IconButton(
                      tooltip: AppStrings.booksClearSearch.trans,
                      icon: const Icon(AppIcons.x),
                      onPressed: _clear)
                  : null,
        ),
        onChanged: (v) => context.read<SongsBloc>().add(SongsQueryChanged(v)),
      ),
    );
  }
}
