import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lingua_play/core/constants/app_strings.dart';
import 'package:lingua_play/core/funcations/translation.dart';
import 'package:lingua_play/modules/videos/karaoke/controller/karaoke_bloc.dart';

/// 3, 2, 1 before the music starts.
class CountIn extends StatelessWidget {
  const CountIn({super.key});

  @override
  Widget build(BuildContext context) {
    final n = context.select((KaraokeBloc b) => b.state.countdown);
    final scheme = Theme.of(context).colorScheme;
    final reduce = MediaQuery.disableAnimationsOf(context);
    return Center(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Text(AppStrings.songsGetReady.trans,
            style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        AnimatedSwitcher(
          duration: Duration(milliseconds: reduce ? 0 : 250),
          transitionBuilder: (child, a) => ScaleTransition(
              scale: Tween(begin: 1.4, end: 1.0).animate(a),
              child: FadeTransition(opacity: a, child: child)),
          child: Text('$n',
              key: ValueKey(n),
              style: Theme.of(context).textTheme.displayLarge?.copyWith(
                  fontWeight: FontWeight.w800, color: scheme.primary)),
        ),
        const SizedBox(height: 16),
        TextButton(
          onPressed: () =>
              context.read<KaraokeBloc>().add(const KaraokeStopPressed()),
          child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
        ),
      ]),
    );
  }
}
