import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lingua_play/config/theme/app_theme.dart';
import 'package:lingua_play/core/components/tappable_text.dart';
import 'package:lingua_play/core/funcations/text_utils.dart';
import 'package:lingua_play/modules/videos/player/controller/player_bloc.dart';
import 'package:lingua_play/modules/videos/player/view/widget/word_from_player.dart';

/// One sentence: tap the row to jump there, tap a word for its meaning.
class TranscriptRow extends StatelessWidget {
  const TranscriptRow({super.key, required this.index});
  final int index;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final bloc = context.read<PlayerBloc>();
    final cue = bloc.state.cues[index];
    final (active, saved) = context
        .select((PlayerBloc b) => (b.state.current == index, b.state.saved));
    return InkWell(
      onTap: () => bloc.add(PlayerCueSought(index)),
      child: Container(
        decoration: BoxDecoration(
          color: active ? scheme.primary.withValues(alpha: 0.08) : null,
          border: BorderDirectional(
            start: BorderSide(
                color: active ? scheme.primary : Colors.transparent, width: 3),
          ),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            SizedBox(
              width: 48,
              child: Text(formatDuration(cue.start),
                  style:
                      TextStyle(fontSize: 12, color: scheme.onSurfaceVariant)),
            ),
            Expanded(
              child: TappableText(
                cue.text,
                style: TextStyle(
                  fontFamily: Brand.readingFont,
                  fontSize: 16.5,
                  height: 1.55,
                  color: active
                      ? scheme.onSurface
                      : scheme.onSurface.withValues(alpha: 0.75),
                  fontWeight: active ? FontWeight.w600 : FontWeight.normal,
                ),
                highlightLemmas: saved,
                onWordTap: (w, at) =>
                    openWordFromPlayer(context, w, cue.text, at),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}
