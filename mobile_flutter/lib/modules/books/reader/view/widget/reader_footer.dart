import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lingua_play/config/theme/reader_palette.dart';
import 'package:lingua_play/core/constants/app_strings.dart';
import 'package:lingua_play/core/funcations/translation.dart';
import 'package:lingua_play/modules/books/reader/controller/reader_bloc.dart';

/// A hairline of progress, the percent read and the time left in the book.
class ReaderFooter extends StatelessWidget {
  const ReaderFooter({super.key, required this.palette});
  final ReaderPalette palette;

  @override
  Widget build(BuildContext context) {
    final (progress, minutes) = context
        .select((ReaderBloc b) => (b.state.progress, b.state.minutesLeft));
    final left = minutes < 60
        ? AppStrings.readerLeftMin.transNamed({'min': '$minutes'})
        : AppStrings.readerLeftHours.transNamed(
            {'hours': '${minutes ~/ 60}', 'min': '${minutes % 60}'});
    final style = TextStyle(
      fontSize: 12,
      color: palette.muted,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    return Padding(
      padding: EdgeInsets.fromLTRB(
          20, 0, 20, 10 + MediaQuery.paddingOf(context).bottom),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(2),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 2,
            color: palette.muted,
            backgroundColor: palette.rule,
          ),
        ),
        const SizedBox(height: 8),
        Row(children: [
          Text('${(progress * 100).toStringAsFixed(progress < 0.1 ? 1 : 0)}%',
              style: style),
          const Spacer(),
          Text(left, style: style),
        ]),
      ]),
    );
  }
}
