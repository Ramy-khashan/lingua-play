import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lingua_play/config/router/app_router_key.dart';
import 'package:lingua_play/core/constants/app_icons.dart';

import 'package:lingua_play/core/constants/app_strings.dart';
import 'package:lingua_play/core/funcations/router_handler.dart';
import 'package:lingua_play/core/funcations/translation.dart';
import 'package:lingua_play/core/repository/models/assessment.dart';
import 'package:lingua_play/modules/common/welcome/controller/welcome_bloc.dart';

class PlacementIntro extends StatelessWidget {
  const PlacementIntro({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bloc = context.read<WelcomeBloc>();
    final name = context.select((WelcomeBloc b) => b.state.name);
    return LayoutBuilder(
      builder: (context, box) => SingleChildScrollView(
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: box.maxHeight),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 24),
              Column(
                children: [
                  Icon(AppIcons.targetFill,
                      size: 84, color: theme.colorScheme.primary),
                  const SizedBox(height: 20),
                  Text(
                    name.isEmpty
                        ? AppStrings.welcomeHello.trans
                        : AppStrings.welcomeHelloName
                            .transNamed({'name': name}),
                    textAlign: TextAlign.center,
                    style: theme.textTheme.headlineSmall
                        ?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    AppStrings.welcomeBody.trans,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        color: theme.colorScheme.onSurfaceVariant, height: 1.6),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.only(top: 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    FilledButton.icon(
                      onPressed: () async {
                        await RouterHandler.navigate(
                            context, AppRouterKeys.assessment,
                            extra: TestKind.placement);
                        bloc.add(const WelcomeLevelChecked());
                      },
                      icon: const Icon(AppIcons.playFill),
                      label: Text(AppStrings.welcomeStart.trans),
                    ),
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: () => bloc.add(const WelcomeLaterPressed()),
                      child: Text(AppStrings.later.trans),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
