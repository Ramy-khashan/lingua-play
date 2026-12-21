import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lingua_play/config/router/app_router_key.dart';
import 'package:lingua_play/core/components/adaptive_page.dart';
import 'package:lingua_play/core/constants/app_enum.dart';
import 'package:lingua_play/core/funcations/responsive.dart';
import 'package:lingua_play/core/funcations/router_handler.dart';
import 'package:lingua_play/modules/common/welcome/controller/welcome_bloc.dart';
import 'package:lingua_play/modules/common/welcome/view/widget/placement_intro.dart';
import 'package:lingua_play/modules/common/welcome/view/widget/setup_needed.dart';
import 'package:lingua_play/core/components/brand_loader.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<WelcomeBloc, WelcomeState>(
      listenWhen: (previous, current) => current.goMain && !previous.goMain,
      listener: (context, state) => RouterHandler.navigate(
          context, AppRouterKeys.mainLayout,
          routerType: RouterType.goName),
      builder: (context, state) => Scaffold(
        body: SafeArea(
          child: AdaptivePage(
            maxWidth: context.formMaxWidth,
            padding: const EdgeInsets.all(24),
            child: state.status == RequestStatus.loading
                ? const LoadingView(size: 76)
                : state.error.isNotEmpty
                    ? const SetupNeeded()
                    : const PlacementIntro(),
          ),
        ),
      ),
    );
  }
}
