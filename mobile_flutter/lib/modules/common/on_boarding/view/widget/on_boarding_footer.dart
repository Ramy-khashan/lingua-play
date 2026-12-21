import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lingua_play/core/constants/app_strings.dart';
import 'package:lingua_play/core/funcations/translation.dart';
import 'package:lingua_play/modules/common/on_boarding/controller/on_boarding_bloc.dart';

class OnBoardingFooter extends StatelessWidget {
  const OnBoardingFooter({super.key});

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<OnBoardingBloc>();
    final state = context.watch<OnBoardingBloc>().state;
    final first = state.step == 0;
    final blocked = !first && state.sameLanguage;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (blocked)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(AppStrings.onboardingSameLang.trans,
                textAlign: TextAlign.center,
                style: TextStyle(color: Theme.of(context).colorScheme.error)),
          ),
        Row(
          children: [
            if (!first)
              TextButton(
                onPressed: () => bloc.add(const OnBoardingStepChanged(0)),
                child: Text(AppStrings.back.trans),
              ),
            const Spacer(),
            FilledButton(
              onPressed: blocked
                  ? null
                  : () => bloc.add(first
                      ? const OnBoardingStepChanged(1)
                      : const OnBoardingFinished()),
              style: FilledButton.styleFrom(minimumSize: const Size(160, 52)),
              child: Text(first
                  ? AppStrings.next.trans
                  : AppStrings.onboardingStart.trans),
            ),
          ],
        ),
      ],
    );
  }
}
