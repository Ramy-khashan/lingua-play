import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lingua_play/core/components/shadowing/controller/shadowing_bloc.dart';
import 'package:lingua_play/core/constants/app_strings.dart';
import 'package:lingua_play/core/funcations/translation.dart';

/// What to do next under the mic.
class ShadowHint extends StatelessWidget {
  const ShadowHint({super.key});

  @override
  Widget build(BuildContext context) {
    final (listening, scored) = context
        .select((ShadowingBloc b) => (b.state.listening, b.state.scored));
    return Text(
      listening
          ? AppStrings.shadowListening.trans
          : scored
              ? AppStrings.shadowAgainMic.trans
              : AppStrings.shadowTapMic.trans,
      textAlign: TextAlign.center,
      style: TextStyle(
          color: Theme.of(context).colorScheme.onSurfaceVariant, fontSize: 13),
    );
  }
}
