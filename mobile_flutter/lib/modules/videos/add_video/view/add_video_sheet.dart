import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:lingua_play/config/router/app_router_key.dart';
import 'package:lingua_play/core/constants/app_icons.dart';
import 'package:lingua_play/core/constants/app_strings.dart';
import 'package:lingua_play/core/funcations/service_locator.dart';
import 'package:lingua_play/core/funcations/translation.dart';
import 'package:lingua_play/modules/videos/add_video/controller/add_video_bloc.dart';
import 'package:lingua_play/modules/videos/add_video/view/widget/local_tab.dart';
import 'package:lingua_play/modules/videos/add_video/view/widget/youtube_tab.dart';

/// [initialUrl]: open straight on a YouTube video (from Discover).
Future<void> showAddVideoSheet(BuildContext context, {String? initialUrl}) =>
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => BlocProvider(
        create: (_) {
          final bloc = AddVideoBloc(sl(), sl(), sl(), sl(), sl());
          if (initialUrl != null) bloc.add(AddYoutubeFetched(initialUrl));
          return bloc;
        },
        child: AddVideoSheet(initialUrl: initialUrl),
      ),
    );

class AddVideoSheet extends StatelessWidget {
  const AddVideoSheet({super.key, this.initialUrl});
  final String? initialUrl;

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    return BlocListener<AddVideoBloc, AddVideoState>(
      listenWhen: (previous, current) =>
          current.addedId.isNotEmpty && previous.addedId != current.addedId,
      listener: (context, state) {
        final router = GoRouter.of(context);
        Navigator.of(context).pop();
        router.pushNamed(AppRouterKeys.player, extra: state.addedId);
      },
      child: Padding(
        padding: EdgeInsets.only(bottom: mq.viewInsets.bottom),
        child: SizedBox(
          height: mq.size.height * 0.75,
          child: DefaultTabController(
            length: 2,
            child: Column(children: [
              TabBar(tabs: [
                Tab(
                    icon: const Icon(AppIcons.youtubeLogo),
                    text: AppStrings.addTabYoutube.trans),
                Tab(
                    icon: const Icon(AppIcons.folderSimple),
                    text: AppStrings.addTabLocal.trans),
              ]),
              Expanded(
                child: TabBarView(children: [
                  YoutubeTab(initialUrl: initialUrl),
                  const LocalTab(),
                ]),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}
