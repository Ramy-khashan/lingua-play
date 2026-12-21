import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lingua_play/core/constants/app_enum.dart';
import 'package:lingua_play/core/constants/app_icons.dart';
import 'package:lingua_play/core/constants/app_strings.dart';
import 'package:lingua_play/core/funcations/translation.dart';
import 'package:lingua_play/modules/videos/discover/controller/discover_bloc.dart';
import 'package:lingua_play/modules/videos/discover/view/widget/discover_footer.dart';
import 'package:lingua_play/modules/videos/discover/view/widget/hit_tile.dart';
import 'package:lingua_play/modules/videos/library/controller/video_library_bloc.dart';
import 'package:lingua_play/core/components/brand_loader.dart';
import 'package:lingua_play/core/components/status_views.dart';

/// The shelf's videos; more load as you near the end.
class DiscoverFeed extends StatelessWidget {
  const DiscoverFeed({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<DiscoverBloc>().state;
    final bloc = context.read<DiscoverBloc>();
    final inLibrary =
        context.select((VideoLibraryBloc b) => b.state.youtubeIds);
    return switch (state.status) {
      RequestStatus.failed => ErrorBox(
          message: state.error,
          onRetry: () => bloc.add(const DiscoverRefreshed())),
      RequestStatus.success when state.hits.isEmpty => EmptyState(
          icon: AppIcons.magnifyingGlass,
          title: AppStrings.videosNoResults.trans,
          subtitle: AppStrings.discoverTryOther.trans,
        ),
      RequestStatus.success => RefreshIndicator(
          onRefresh: () async {
            bloc.add(const DiscoverRefreshed());
            await bloc.stream
                .firstWhere((s) => s.status != RequestStatus.loading);
          },
          child: NotificationListener<ScrollNotification>(
            onNotification: (n) {
              if (n.metrics.extentAfter < 600) {
                bloc.add(const DiscoverMoreRequested());
              }
              return false;
            },
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
              itemCount: state.hits.length + 1,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (_, i) => i == state.hits.length
                  ? DiscoverFooter(hasMore: state.hasMore)
                  : HitTile(
                      hit: state.hits[i],
                      libraryId: inLibrary[state.hits[i].id]),
            ),
          ),
        ),
      _ => const LoadingView(),
    };
  }
}
