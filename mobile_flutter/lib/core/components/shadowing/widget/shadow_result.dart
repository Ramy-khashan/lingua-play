import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lingua_play/config/theme/app_theme.dart';
import 'package:lingua_play/core/components/shadowing/controller/shadowing_bloc.dart';
import 'package:lingua_play/core/constants/app_strings.dart';
import 'package:lingua_play/core/funcations/translation.dart';

/// What was heard and the score, or a nudge to speak up, or an error.
class ShadowResult extends StatelessWidget {
  const ShadowResult({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final lp = Lp.of(context);
    final state = context.watch<ShadowingBloc>().state;
    final score = state.score;
    final silent = state.heard.trim().isEmpty;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      if (state.scored && !silent) ...[
        const SizedBox(height: 8),
        Text('"${state.heard}"',
            textAlign: TextAlign.center,
            textDirection: TextDirection.ltr,
            style: TextStyle(
                color: scheme.onSurfaceVariant, fontStyle: FontStyle.italic)),
        const SizedBox(height: 10),
        Text(
          '${(score * 100).round()}%   ${score >= 0.9 ? AppStrings.shadowExcellent.trans : score >= 0.7 ? AppStrings.shadowVeryGood.trans : AppStrings.shadowTryAgain.trans}',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            color: score >= 0.7
                ? lp.good
                : score >= 0.4
                    ? lp.close
                    : lp.bad,
          ),
        ),
      ],
      if (state.scored && silent) ...[
        const SizedBox(height: 10),
        Text(
          AppStrings.shadowNotHeard.trans,
          textAlign: TextAlign.center,
          style: TextStyle(
              fontSize: 15, fontWeight: FontWeight.w700, color: lp.close),
        ),
      ],
      if (state.error.isNotEmpty)
        Padding(
          padding: const EdgeInsets.only(top: 12),
          child: Text(state.error,
              textAlign: TextAlign.center,
              style: TextStyle(color: scheme.error)),
        ),
    ]);
  }
}
