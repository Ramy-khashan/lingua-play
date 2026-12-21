import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lingua_play/config/theme/app_theme.dart';
import 'package:lingua_play/config/theme/reader_palette.dart';
import 'package:lingua_play/core/components/tappable_text.dart';
import 'package:lingua_play/core/components/word_popover/word_popover.dart';
import 'package:lingua_play/modules/books/reader/controller/reader_bloc.dart';
import 'package:lingua_play/modules/books/reader/view/widget/paragraph_actions_sheet.dart';

/// The reader's type settings, passed down the page.
class ReaderTextStyle {
  const ReaderTextStyle(
      {required this.palette,
      required this.fontSize,
      required this.lineHeight});
  final ReaderPalette palette;
  final double fontSize;
  final double lineHeight;

  TextStyle get body => TextStyle(
        fontFamily: Brand.readingFont,
        fontSize: fontSize,
        height: lineHeight,
        color: palette.ink,
      );
}

/// One paragraph, set like a printed book: a first-line indent (none at
/// the start of a chapter), or a centred heading. Tap a word for its
/// meaning; press and hold for paragraph tools.
class ReaderParagraph extends StatelessWidget {
  const ReaderParagraph({super.key, required this.index, required this.style});
  final int index;
  final ReaderTextStyle style;

  /// The sentence around [word] (better context for the dictionary).
  static String _sentenceAround(String paragraph, String word) {
    final sentences = paragraph.split(RegExp(r'(?<=[.!?])\s+'));
    return sentences.firstWhere((s) => s.contains(word),
        orElse: () => paragraph);
  }

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<ReaderBloc>();
    final text = bloc.state.paragraphs[index];
    final heading = bloc.state.headings[index];
    final afterHeading = index == 0 || bloc.state.headings[index - 1];
    final (speaking, saved) = context
        .select((ReaderBloc b) => (b.state.speaking == index, b.state.saved));
    final palette = style.palette;
    final size = style.fontSize;

    final body = TappableText(
      text,
      style: heading
          ? style.body.copyWith(
              fontSize: size * 1.12,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.8,
              height: 1.4,
            )
          : style.body,
      textAlign: heading ? TextAlign.center : TextAlign.start,
      leadingIndent: heading || afterHeading ? 0 : size * 1.5,
      highlightLemmas: saved,
      activeColor: palette.mark,
      activeTextColor: palette.onMark,
      onWordTap: (w, at) => showWordPopover(
        context,
        anchor: at,
        word: w,
        sentence: _sentenceAround(text, w),
        sourceType: 'book',
        sourceTitle: bloc.book.title,
      ),
    );

    return GestureDetector(
      onLongPress: heading ? null : () => showParagraphActions(context, index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: EdgeInsets.only(
          top: heading ? size * 2.2 : 0,
          bottom: heading ? size * 1.2 : size * 0.45,
        ),
        padding: EdgeInsets.symmetric(
            horizontal: speaking ? 8 : 0, vertical: speaking ? 6 : 0),
        decoration: BoxDecoration(
          color: speaking ? palette.mark.withValues(alpha: 0.35) : null,
          borderRadius: BorderRadius.circular(8),
        ),
        child: body,
      ),
    );
  }
}
