import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lingua_play/core/constants/app_strings.dart';
import 'package:lingua_play/core/funcations/translation.dart';
import 'package:lingua_play/modules/videos/add_video/controller/add_video_bloc.dart';

/// A progress bar with what is happening, and a "keep the app open" note
/// while the AI works.
class AddProgress extends StatelessWidget {
  const AddProgress({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final (status, progress, ai) = context.select((AddVideoBloc b) =>
        (b.state.status, b.state.progress, b.state.aiWorking));
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: Column(children: [
        LinearProgressIndicator(
            value: progress,
            minHeight: 6,
            borderRadius: BorderRadius.circular(3)),
        const SizedBox(height: 10),
        Text(status.isEmpty ? AppStrings.addWait.trans : status,
            textAlign: TextAlign.center),
        if (ai)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(AppStrings.addKeepOpen.trans,
                textAlign: TextAlign.center,
                style: TextStyle(color: scheme.onSurfaceVariant, fontSize: 12)),
          ),
      ]),
    );
  }
}
