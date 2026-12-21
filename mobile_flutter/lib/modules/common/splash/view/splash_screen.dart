import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lingua_play/core/constants/app_enum.dart';
import 'package:lingua_play/core/funcations/router_handler.dart';
import 'package:lingua_play/modules/common/splash/controller/splash_bloc.dart';
import 'package:lingua_play/core/components/brand_loader.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocListener<SplashBloc, SplashState>(
      listenWhen: (previous, current) =>
          current.route.isNotEmpty && previous.route != current.route,
      listener: (context, state) => RouterHandler.navigate(
        context,
        state.route,
        routerType: RouterType.goName,
        extra: state.error,
      ),
      child: const Scaffold(body: LoadingView(size: 76)),
    );
  }
}
