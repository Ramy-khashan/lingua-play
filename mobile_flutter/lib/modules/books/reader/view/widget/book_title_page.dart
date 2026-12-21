import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lingua_play/config/theme/app_theme.dart';
import 'package:lingua_play/core/constants/app_strings.dart';
import 'package:lingua_play/core/funcations/translation.dart';
import 'package:lingua_play/modules/books/reader/controller/reader_bloc.dart';
import 'package:lingua_play/modules/books/reader/view/widget/fleuron.dart';
import 'package:lingua_play/modules/books/reader/view/widget/reader_paragraph.dart';

/// The book's half-title: title, a small fleuron, the author, and how to
/// use the page.
class BookTitlePage extends StatelessWidget {
  const BookTitlePage({super.key, required this.style});
  final ReaderTextStyle style;

  @override
  Widget build(BuildContext context) {
    final book = context.read<ReaderBloc>().book;
    final palette = style.palette;
    return Padding(
      padding: const EdgeInsets.fromLTRB(0, 40, 0, 48),
      child: Column(children: [
        Directionality(
          textDirection: TextDirection.ltr,
          child: Column(children: [
            Text(
              book.title,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: Brand.readingFont,
                fontSize: 28,
                fontWeight: FontWeight.w600,
                height: 1.25,
                color: palette.ink,
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 18),
              child: Fleuron(color: palette.muted),
            ),
            if (book.author != null)
              Text(
                book.author!,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: Brand.readingFont,
                  fontStyle: FontStyle.italic,
                  fontSize: 17,
                  color: palette.muted,
                ),
              ),
          ]),
        ),
        const SizedBox(height: 36),
        Text(
          AppStrings.readerHint.trans,
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 13, height: 1.6, color: palette.muted),
        ),
        const SizedBox(height: 28),
        Container(width: 48, height: 1, color: palette.rule),
      ]),
    );
  }
}
