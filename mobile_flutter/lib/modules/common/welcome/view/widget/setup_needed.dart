import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lingua_play/core/constants/app_icons.dart';

import 'package:lingua_play/core/constants/app_strings.dart';
import 'package:lingua_play/core/funcations/translation.dart';
import 'package:lingua_play/modules/common/welcome/controller/welcome_bloc.dart';

/// The level couldn't load: explain, retry or carry on without one.
class SetupNeeded extends StatelessWidget {
  const SetupNeeded({super.key});

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<WelcomeBloc>();
    final state = context.watch<WelcomeBloc>().state;
    return Center(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(AppIcons.cloudSlashFill, size: 64),
            const SizedBox(height: 16),
            Text(
              state.needsMigration
                  ? AppStrings.levelDbUpdate.trans
                  : AppStrings.levelLoadFailed
                      .transNamed({'error': state.error}),
              textAlign: TextAlign.center,
              style: const TextStyle(height: 1.5),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () => bloc.add(const WelcomeLevelChecked()),
              child: Text(AppStrings.tryAgain.trans),
            ),
            TextButton(
              onPressed: () => bloc.add(const WelcomeLaterPressed()),
              child: Text(AppStrings.continueWithoutLevel.trans),
            ),
          ],
        ),
      ),
    );
  }
}
