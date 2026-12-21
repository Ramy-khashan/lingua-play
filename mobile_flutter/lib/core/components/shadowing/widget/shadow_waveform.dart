import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lingua_play/config/theme/app_theme.dart';
import 'package:lingua_play/core/components/shadowing/controller/shadowing_bloc.dart';

/// Live input level as a row of bars (newest on the right).
class ShadowWaveform extends StatelessWidget {
  const ShadowWaveform({super.key});

  @override
  Widget build(BuildContext context) {
    final (levels, active) = context
        .select((ShadowingBloc b) => (b.state.levels, b.state.listening));
    final color = Lp.of(context).accent;
    final idle = Theme.of(context).colorScheme.outlineVariant;
    final still = MediaQuery.disableAnimationsOf(context);
    return ExcludeSemantics(
      child: SizedBox(
        height: 44,
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: Row(children: [
            for (var i = 0; i < levels.length; i++)
              Expanded(
                child: Center(
                  child: AnimatedContainer(
                    duration: still
                        ? Duration.zero
                        : const Duration(milliseconds: 110),
                    curve: Curves.easeOut,
                    width: 4,
                    // A resting shape so it reads as a waveform when quiet.
                    height: 4 +
                        38 * (active ? levels[i] : 0) +
                        (active ? 0 : 2.0 * ((i * 7) % 5)),
                    decoration: BoxDecoration(
                      color: active
                          ? color.withValues(alpha: 0.35 + 0.65 * levels[i])
                          : idle,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
              ),
          ]),
        ),
      ),
    );
  }
}
