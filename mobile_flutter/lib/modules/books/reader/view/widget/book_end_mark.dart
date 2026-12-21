import 'package:flutter/material.dart';

import 'package:lingua_play/config/theme/app_theme.dart';
import 'package:lingua_play/core/constants/app_strings.dart';
import 'package:lingua_play/core/funcations/translation.dart';
import 'package:lingua_play/modules/books/reader/view/widget/fleuron.dart';
import 'package:lingua_play/modules/books/reader/view/widget/reader_paragraph.dart';

/// "The end", set under a fleuron after the last paragraph.
class BookEndMark extends StatelessWidget {
  const BookEndMark({super.key, required this.style});
  final ReaderTextStyle style;

  @override
  Widget build(BuildContext context) {
    final muted = style.palette.muted;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 48),
      child: Column(children: [
        Fleuron(color: muted),
        const SizedBox(height: 12),
        Text(
          AppStrings.readerTheEnd.trans,
          style: TextStyle(
              fontFamily: Brand.readingFont,
              fontStyle: FontStyle.italic,
              fontSize: 17,
              color: muted),
        ),
      ]),
    );
  }
}
