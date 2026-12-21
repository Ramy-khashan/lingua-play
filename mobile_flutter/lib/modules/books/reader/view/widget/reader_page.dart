import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';

import 'package:lingua_play/config/app_controller/app_controller_bloc.dart';
import 'package:lingua_play/config/theme/reader_palette.dart';
import 'package:lingua_play/modules/books/reader/controller/reader_bloc.dart';
import 'package:lingua_play/modules/books/reader/view/widget/book_end_mark.dart';
import 'package:lingua_play/modules/books/reader/view/widget/book_title_page.dart';
import 'package:lingua_play/modules/books/reader/view/widget/reader_paragraph.dart';

/// The running text: a title page, then the paragraphs, then "The end".
/// Lines stay near 65 characters (the comfortable measure) however wide
/// the screen is.
class ReaderPage extends StatefulWidget {
  const ReaderPage({super.key, required this.palette});
  final ReaderPalette palette;

  @override
  State<ReaderPage> createState() => _ReaderPageState();
}

class _ReaderPageState extends State<ReaderPage> {
  final _positions = ItemPositionsListener.create();

  @override
  void initState() {
    super.initState();
    _positions.itemPositions.addListener(_onScroll);
  }

  @override
  void dispose() {
    _positions.itemPositions.removeListener(_onScroll);
    super.dispose();
  }

  /// Item 0 is the title page, so paragraph i is item i + 1.
  void _onScroll() {
    int? first;
    for (final p in _positions.itemPositions.value) {
      if (p.itemTrailingEdge > 0.05 && (first == null || p.index < first)) {
        first = p.index;
      }
    }
    if (first == null) return;
    final bloc = context.read<ReaderBloc>();
    final paragraph = (first - 1).clamp(0, bloc.state.paragraphs.length - 1);
    if (paragraph != bloc.state.visible) {
      bloc.add(ReaderPositionChanged(paragraph));
    }
  }

  @override
  Widget build(BuildContext context) {
    final (fontSize, lineHeight, margins) =
        context.select((AppControllerBloc b) => (
              b.state.settings.readerFontSize,
              b.state.settings.readerLineHeight,
              b.state.settings.readerMargins,
            ));
    final bloc = context.read<ReaderBloc>();
    final count = bloc.state.paragraphs.length;
    final start = bloc.state.initialIndex;
    final style = ReaderTextStyle(
        palette: widget.palette, fontSize: fontSize, lineHeight: lineHeight);

    return LayoutBuilder(builder: (context, box) {
      final measure = fontSize * 34;
      final text = (box.maxWidth - 2 * margins).clamp(0.0, measure);
      final side = (box.maxWidth - text) / 2;
      return ScrollablePositionedList.builder(
        itemPositionsListener: _positions,
        initialScrollIndex: start == 0 ? 0 : start + 1,
        padding: EdgeInsets.fromLTRB(side, 8, side, 48),
        itemCount: count + 2,
        itemBuilder: (_, i) {
          if (i == 0) return BookTitlePage(style: style);
          if (i == count + 1) return BookEndMark(style: style);
          return ReaderParagraph(index: i - 1, style: style);
        },
      );
    });
  }
}
