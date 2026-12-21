import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lingua_play/config/theme/app_theme.dart';
import 'package:lingua_play/core/constants/app_icons.dart';
import 'package:lingua_play/core/constants/app_strings.dart';
import 'package:lingua_play/core/funcations/translation.dart';
import 'package:lingua_play/modules/books/reader/controller/reader_bloc.dart';
import 'package:lingua_play/modules/books/reader/view/widget/reader_style_sheet.dart';

/// A quiet bar in the page colour: back, the book's title as a running
/// head, stop reading aloud, and the reading settings.
class ReaderTopBar extends StatelessWidget implements PreferredSizeWidget {
  const ReaderTopBar({super.key});

  @override
  Size get preferredSize => const Size.fromHeight(56);

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final title = context.read<ReaderBloc>().book.title;
    final speaking = context.select((ReaderBloc b) => b.state.speaking >= 0);
    return AppBar(
      toolbarHeight: 56,
      centerTitle: true,
      title: Text(
        title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        textDirection: TextDirection.ltr,
        style: TextStyle(
          fontFamily: Brand.readingFont,
          fontStyle: FontStyle.italic,
          fontSize: 15,
          color: scheme.onSurfaceVariant,
        ),
      ),
      actions: [
        if (speaking)
          IconButton(
            tooltip: AppStrings.readerStopReading.trans,
            onPressed: () =>
                context.read<ReaderBloc>().add(const ReaderStopPressed()),
            icon: const Icon(AppIcons.stopCircle),
          ),
        IconButton(
          tooltip: AppStrings.readerStyle.trans,
          onPressed: () => showReaderStyleSheet(context),
          icon: const Icon(AppIcons.textAa),
        ),
        const SizedBox(width: 4),
      ],
    );
  }
}
