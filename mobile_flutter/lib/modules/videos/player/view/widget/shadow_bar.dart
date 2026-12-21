import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lingua_play/config/theme/app_theme.dart';
import 'package:lingua_play/core/components/shadowing/shadowing_sheet.dart';
import 'package:lingua_play/core/constants/app_enum.dart';
import 'package:lingua_play/core/constants/app_icons.dart';
import 'package:lingua_play/core/constants/app_strings.dart';
import 'package:lingua_play/core/funcations/text_utils.dart';
import 'package:lingua_play/core/funcations/translation.dart';
import 'package:lingua_play/modules/videos/player/controller/player_bloc.dart';

/// Always-there practice bar: the current line and a big coral mic.
class ShadowBar extends StatelessWidget {
  const ShadowBar({super.key});

  static Future<void> _shadow(BuildContext context,
      {bool autoStart = false}) async {
    final bloc = context.read<PlayerBloc>();
    final i = bloc.state.current;
    if (!bloc.state.hasCue) return;
    // Shadowing shows the sentence, so it counts as revealing it.
    bloc
      ..add(PlayerRevealed(i))
      ..add(const PlayerPaused());
    await showShadowingSheet(context, speakableLine(bloc.state.cues[i].text),
        autoStart: autoStart,
        playOriginal: () async => bloc.add(PlayerCuePlayedOnce(i)));
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final lp = Lp.of(context);
    final (line, masked) = context.select((PlayerBloc b) {
      final s = b.state;
      if (!s.hasCue) return ('', false);
      return (
        speakableLine(s.cues[s.current].text),
        // Don't give the answer away in the listening challenge.
        s.mode == SubtitleMode.hidden && !s.revealed.contains(s.current),
      );
    });
    final hasCue = line.isNotEmpty;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 12, 10),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        border: Border(top: BorderSide(color: scheme.outlineVariant)),
      ),
      child: Row(children: [
        Expanded(
          child: InkWell(
            onTap: hasCue ? () => _shadow(context) : null,
            borderRadius: BorderRadius.circular(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(AppStrings.playerShadowLabel.trans,
                    style: TextStyle(
                        fontSize: 12, color: scheme.onSurfaceVariant)),
                const SizedBox(height: 2),
                Text(
                  !hasCue
                      ? AppStrings.playerShadowEmpty.trans
                      : masked
                          ? '•  •  •  •  •'
                          : line,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textDirection: hasCue ? TextDirection.ltr : null,
                  style: TextStyle(
                    fontFamily: hasCue ? Brand.readingFont : null,
                    fontSize: 15.5,
                    fontWeight: FontWeight.w600,
                    color: hasCue ? scheme.onSurface : scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 12),
        Semantics(
          button: true,
          label: AppStrings.playerShadowMic.trans,
          child: Material(
            color: hasCue ? lp.accent : scheme.surfaceContainerHighest,
            shape: const CircleBorder(),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: hasCue ? () => _shadow(context, autoStart: true) : null,
              child: SizedBox.square(
                dimension: 56,
                child: Icon(AppIcons.microphoneFill,
                    size: 28,
                    color: hasCue ? lp.onAccent : scheme.onSurfaceVariant),
              ),
            ),
          ),
        ),
      ]),
    );
  }
}
