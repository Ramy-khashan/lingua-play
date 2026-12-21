import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lingua_play/config/router/app_router_key.dart';
import 'package:lingua_play/core/components/brand_loader.dart';
import 'package:lingua_play/core/components/status_views.dart';
import 'package:lingua_play/core/components/top_bar/lp_top_bar.dart';
import 'package:lingua_play/core/constants/app_enum.dart';
import 'package:lingua_play/core/constants/app_icons.dart';
import 'package:lingua_play/core/constants/app_strings.dart';
import 'package:lingua_play/core/funcations/router_handler.dart';
import 'package:lingua_play/core/funcations/translation.dart';
import 'package:lingua_play/modules/profile/profile/controller/profile_bloc.dart';
import 'package:lingua_play/modules/profile/profile/view/widget/profile_body.dart';

/// The Profile tab.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: LpTopBar(
        subtitle: AppStrings.navProfile.trans,
        actions: [
          IconButton(
            tooltip: AppStrings.settingsTitle.trans,
            onPressed: () =>
                RouterHandler.navigate(context, AppRouterKeys.settings),
            icon: const Icon(AppIcons.gear),
          ),
        ],
      ),
      body: BlocBuilder<ProfileBloc, ProfileState>(
        buildWhen: (previous, current) => previous.status != current.status,
        builder: (context, state) => switch (state.status) {
          RequestStatus.failed => ErrorBox(
              message: state.error,
              onRetry: () =>
                  context.read<ProfileBloc>().add(const ProfileStarted()),
            ),
          RequestStatus.success => const ProfileBody(),
          _ => const LoadingView(),
        },
      ),
    );
  }
}
