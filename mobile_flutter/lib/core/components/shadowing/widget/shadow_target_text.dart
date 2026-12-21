import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lingua_play/config/theme/app_theme.dart';
import 'package:lingua_play/core/components/shadowing/controller/shadowing_bloc.dart';
import 'package:lingua_play/core/constants/app_strings.dart';
import 'package:lingua_play/core/funcations/text_utils.dart';
import 'package:lingua_play/core/funcations/translation.dart';

/// The target sentence with each word coloured by how it was said, and a
/// legend once scored.
class ShadowTargetText extends StatelessWidget {
  const ShadowTargetText({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final lp = Lp.of(context);
    final sentence = context.read<ShadowingBloc>().sentence;
    final (heard, done) =
        context.select((ShadowingBloc b) => (b.state.heard, b.state.scored));
    final marks = heard.isEmpty ? null : wordFeedback(sentence, heard);
    var k = 0;
    final spans = <TextSpan>[];
    for (final t in tokenize(sentence)) {
      if (!t.isWord) {
        spans.add(TextSpan(text: t.text));
        continue;
      }
      final m = marks == null || k >= marks.length ? null : marks[k];
      k++;
      // While listening only confirm what was heard; judge at the end.
      final color = switch (m) {
        WordMark.good => lp.good,
        WordMark.close when done => lp.close,
        WordMark.missed when done => lp.bad,
        _ => scheme.onSurface,
      };
      spans.add(TextSpan(
        text: t.text,
        style: TextStyle(
          color: color,
          fontWeight:
              m == WordMark.good || done ? FontWeight.w700 : FontWeight.w500,
          decoration:
              done && m == WordMark.missed ? TextDecoration.underline : null,
          decorationColor: lp.bad,
          decorationStyle: TextDecorationStyle.wavy,
        ),
      ));
    }
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Directionality(
        textDirection: TextDirection.ltr,
        child: Text.rich(
          TextSpan(children: spans),
          style: const TextStyle(
              fontFamily: Brand.readingFont, fontSize: 22, height: 1.5),
        ),
      ),
      if (done && heard.trim().isNotEmpty)
        Padding(
          padding: const EdgeInsets.only(top: 10),
          child: Wrap(spacing: 14, children: [
            _Legend(color: lp.good, label: AppStrings.shadowRight.trans),
            _Legend(color: lp.close, label: AppStrings.shadowClose.trans),
            _Legend(color: lp.bad, label: AppStrings.shadowMissed.trans),
          ]),
        ),
    ]);
  }
}

class _Legend extends StatelessWidget {
  const _Legend({required this.color, required this.label});
  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) =>
      Row(mainAxisSize: MainAxisSize.min, children: [
        Container(
            width: 9,
            height: 9,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 5),
        Text(label,
            style: TextStyle(
                fontSize: 12,
                color: Theme.of(context).colorScheme.onSurfaceVariant)),
      ]);
}
