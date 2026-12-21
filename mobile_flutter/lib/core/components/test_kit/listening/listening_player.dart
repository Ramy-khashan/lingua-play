import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lingua_play/core/components/test_kit/listening/controller/listening_bloc.dart';
import 'package:lingua_play/core/constants/app_icons.dart';
import 'package:lingua_play/core/constants/app_strings.dart';
import 'package:lingua_play/core/funcations/service_locator.dart';
import 'package:lingua_play/core/funcations/translation.dart';
import 'package:lingua_play/core/repository/models/assessment.dart';

/// Plays a listening script (twice at most) and says how many plays are
/// left.
class ListeningPlayer extends StatelessWidget {
  const ListeningPlayer({super.key, required this.script, required this.level});
  final String script;
  final String level;

  @override
  Widget build(BuildContext context) => BlocProvider(
        create: (_) => ListeningBloc(sl(), script: script, level: level),
        child: const _ListeningCard(),
      );
}

class _ListeningCard extends StatelessWidget {
  const _ListeningCard();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final bloc = context.read<ListeningBloc>();
    final s = context.watch<ListeningBloc>().state;
    final left = bloc.maxPlays - s.plays;
    const color = Skill.listening;
    return Card(
      color: color.color.withValues(alpha: 0.08),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(children: [
          IconButton.filled(
            iconSize: 34,
            tooltip: AppStrings.testsPlay.trans,
            style: IconButton.styleFrom(backgroundColor: color.color),
            onPressed: s.playing || left <= 0
                ? null
                : () => bloc.add(const ListeningPlayPressed()),
            icon: Icon(s.playing ? AppIcons.waveform : AppIcons.playFill,
                color: Colors.white),
          ),
          const SizedBox(width: 14),
          Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(
                  s.playing
                      ? AppStrings.testsListenNow.trans
                      : AppStrings.testsListenAndAnswer.trans,
                  style: const TextStyle(fontWeight: FontWeight.w800)),
              Text(
                left > 0
                    ? AppStrings.testsPlaysLeft.transNamed({'n': '$left'})
                    : AppStrings.testsNoPlays.trans,
                style: TextStyle(color: scheme.onSurfaceVariant, fontSize: 12),
              ),
            ]),
          ),
        ]),
      ),
    );
  }
}
