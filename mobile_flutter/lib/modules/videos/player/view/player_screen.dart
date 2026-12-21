import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lingua_play/core/constants/app_enum.dart';
import 'package:lingua_play/modules/videos/player/controller/player_bloc.dart';
import 'package:lingua_play/modules/videos/player/view/widget/player_body.dart';
import 'package:lingua_play/modules/videos/player/view/widget/player_menu.dart';
import 'package:lingua_play/core/components/brand_loader.dart';
import 'package:lingua_play/core/components/status_views.dart';
import 'package:lingua_play/core/components/top_bar/lp_top_bar.dart';

/// A video with its subtitles, sentence tools and shadowing.
class PlayerScreen extends StatelessWidget {
  const PlayerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PlayerBloc, PlayerState>(
      buildWhen: (previous, current) =>
          previous.status != current.status ||
          previous.progress != current.progress,
      builder: (context, state) => switch (state.status) {
        RequestStatus.failed =>
          Scaffold(appBar: AppBar(), body: ErrorBox(message: state.error)),
        RequestStatus.success => Scaffold(
            appBar: LpTopBar(
              subtitle: state.video!.title,
              subtitleLtr: true,
              progress: state.progress,
              actions: const [PlayerMenu()],
            ),
            body: const SafeArea(top: false, child: PlayerBody()),
          ),
        _ => const Scaffold(body: LoadingView()),
      },
    );
  }
}
