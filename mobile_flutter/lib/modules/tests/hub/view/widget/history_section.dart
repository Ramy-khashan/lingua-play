import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lingua_play/core/constants/app_strings.dart';
import 'package:lingua_play/core/funcations/translation.dart';
import 'package:lingua_play/modules/tests/hub/controller/tests_hub_bloc.dart';
import 'package:lingua_play/modules/tests/hub/view/widget/history_tile.dart';

/// The learner's last 25 tests.
class HistorySection extends StatelessWidget {
  const HistorySection({super.key});

  @override
  Widget build(BuildContext context) {
    final history = context.select((TestsHubBloc b) => b.state.history);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Text(AppStrings.testsHistory.trans,
          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
      const SizedBox(height: 8),
      if (history.isEmpty)
        Text(AppStrings.testsHistoryEmpty.trans,
            style: TextStyle(
                color: Theme.of(context).colorScheme.onSurfaceVariant))
      else
        for (final t in history.take(25)) HistoryTile(record: t),
    ]);
  }
}
