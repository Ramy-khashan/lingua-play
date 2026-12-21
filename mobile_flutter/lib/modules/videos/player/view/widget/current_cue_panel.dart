import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lingua_play/config/theme/app_theme.dart';
import 'package:lingua_play/core/components/tappable_text.dart';
import 'package:lingua_play/core/constants/app_enum.dart';
import 'package:lingua_play/core/constants/app_icons.dart';
import 'package:lingua_play/core/constants/app_strings.dart';
import 'package:lingua_play/core/funcations/translation.dart';
import 'package:lingua_play/modules/videos/player/controller/player_bloc.dart';
import 'package:lingua_play/modules/videos/player/view/widget/word_from_player.dart';

/// The sentence being spoken, large, with its translation in "both" mode;
/// hidden until tapped in the listening challenge.
class CurrentCuePanel extends StatelessWidget {
  const CurrentCuePanel({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final s = context.watch<PlayerBloc>().state;
    final i = s.current;
    final hidden = s.mode == SubtitleMode.hidden && !s.revealed.contains(i);
    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(minHeight: 96),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
      color: scheme.surfaceContainerLow,
      child: !s.hasCue
          ? Center(
              child:
                  Text('…', style: TextStyle(color: scheme.onSurfaceVariant)))
          : hidden
              ? Center(
                  child: TextButton.icon(
                    onPressed: () =>
                        context.read<PlayerBloc>().add(PlayerRevealed(i)),
                    icon: const Icon(AppIcons.eye),
                    label: Text(AppStrings.playerReveal.trans),
                  ),
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TappableText(
                      s.cues[i].text,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          fontFamily: Brand.readingFont,
                          fontSize: 21,
                          height: 1.5,
                          color: scheme.onSurface,
                          fontWeight: FontWeight.w600),
                      highlightLemmas: s.saved,
                      onWordTap: (w, at) =>
                          openWordFromPlayer(context, w, s.cues[i].text, at),
                    ),
                    if (s.mode == SubtitleMode.targetAndArabic)
                      _Translation(index: i),
                  ],
                ),
    );
  }
}

class _Translation extends StatelessWidget {
  const _Translation({required this.index});
  final int index;

  @override
  Widget build(BuildContext context) {
    final text = context.select((PlayerBloc b) => b.state.translations[index]);
    if (text == null) {
      context.read<PlayerBloc>().add(PlayerTranslationNeeded(index));
    }
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Text(
        text == null || text.isEmpty ? '…' : text,
        textAlign: TextAlign.center,
        style: TextStyle(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
            fontSize: 15),
      ),
    );
  }
}
