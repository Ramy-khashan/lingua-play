import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lingua_play/config/router/app_router_key.dart';
import 'package:lingua_play/core/components/adaptive_page.dart';
import 'package:lingua_play/core/constants/app_enum.dart';
import 'package:lingua_play/core/constants/app_strings.dart';
import 'package:lingua_play/core/funcations/responsive.dart';
import 'package:lingua_play/core/funcations/router_handler.dart';
import 'package:lingua_play/core/funcations/translation.dart';
import 'package:lingua_play/modules/common/on_boarding/controller/on_boarding_bloc.dart';
import 'package:lingua_play/modules/common/on_boarding/view/widget/learn_language_list.dart';
import 'package:lingua_play/modules/common/on_boarding/view/widget/native_language_grid.dart';
import 'package:lingua_play/modules/common/on_boarding/view/widget/on_boarding_footer.dart';
import 'package:lingua_play/modules/common/on_boarding/view/widget/step_progress.dart';

class OnBoardingScreen extends StatelessWidget {
  const OnBoardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return BlocConsumer<OnBoardingBloc, OnBoardingState>(
      listenWhen: (previous, current) => current.done && !previous.done,
      listener: (context, state) => RouterHandler.navigate(
          context, AppRouterKeys.splash,
          routerType: RouterType.goName),
      builder: (context, state) {
        final first = state.step == 0;
        return Scaffold(
          body: SafeArea(
            child: AdaptivePage(
              maxWidth: context.formMaxWidth,
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  StepProgress(step: state.step, count: 2),
                  SizedBox(height: context.isCompactHeight ? 12 : 28),
                  Text(
                    first
                        ? AppStrings.onboardingNativeTitle.trans
                        : AppStrings.onboardingLearnTitle.trans,
                    style: theme.textTheme.headlineMedium
                        ?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    first
                        ? AppStrings.onboardingNativeHint.trans
                        : AppStrings.onboardingLearnHint.trans,
                    style: theme.textTheme.bodyLarge
                        ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                  ),
                  const SizedBox(height: 20),
                  Expanded(
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 220),
                      child: first
                          ? const NativeLanguageGrid(key: ValueKey('native'))
                          : const LearnLanguageList(key: ValueKey('learn')),
                    ),
                  ),
                  const OnBoardingFooter(),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
