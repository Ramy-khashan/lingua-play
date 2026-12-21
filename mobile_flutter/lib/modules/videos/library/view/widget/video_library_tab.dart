import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lingua_play/core/constants/app_enum.dart';
import 'package:lingua_play/core/constants/app_icons.dart';
import 'package:lingua_play/core/constants/app_strings.dart';
import 'package:lingua_play/core/funcations/translation.dart';
import 'package:lingua_play/modules/videos/library/controller/video_library_bloc.dart';
import 'package:lingua_play/modules/videos/library/view/widget/video_filter_chips.dart';
import 'package:lingua_play/modules/videos/library/view/widget/video_grid.dart';
import 'package:lingua_play/modules/videos/library/view/widget/video_search_field.dart';
import 'package:lingua_play/core/components/brand_loader.dart';
import 'package:lingua_play/core/components/status_views.dart';

/// Search, filters and the learner's videos.
class VideoLibraryTab extends StatelessWidget {
  const VideoLibraryTab({super.key, required this.onDiscover});
  final VoidCallback onDiscover;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    return Column(children: [
      // Sideways: search and filters share one row.
      if (size.width > size.height)
        const Row(children: [
          SizedBox(width: 320, child: VideoSearchField()),
          Expanded(child: VideoFilterChips()),
        ])
      else ...const [
        VideoSearchField(),
        VideoFilterChips(),
      ],
      Expanded(
        child: BlocBuilder<VideoLibraryBloc, VideoLibraryState>(
          builder: (context, state) {
            final bloc = context.read<VideoLibraryBloc>();
            if (state.status == RequestStatus.failed && state.videos.isEmpty) {
              return ErrorBox(
                  message: state.error,
                  onRetry: () => bloc.add(const VideoLibraryStarted()));
            }
            if (state.status != RequestStatus.success) {
              return const LoadingView();
            }
            final visible = state.visible;
            if (visible.isEmpty) {
              final none = state.videos.isEmpty;
              return EmptyState(
                icon: AppIcons.monitorPlay,
                title: none
                    ? AppStrings.videosEmptyTitle.trans
                    : AppStrings.videosNoResults.trans,
                subtitle: none ? AppStrings.videosEmptyBody.trans : null,
                action: none
                    ? FilledButton.tonalIcon(
                        onPressed: onDiscover,
                        icon: const Icon(AppIcons.compass),
                        label: Text(AppStrings.videosTabDiscover.trans),
                      )
                    : null,
              );
            }
            return RefreshIndicator(
              onRefresh: () async {
                bloc.add(const VideoLibraryRefreshed());
                await bloc.stream.first;
              },
              child: VideoGrid(videos: visible, state: state),
            );
          },
        ),
      ),
    ]);
  }
}
