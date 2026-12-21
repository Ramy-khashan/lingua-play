import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lingua_play/config/router/app_router_key.dart';
import 'package:lingua_play/core/components/native_direction.dart';
import 'package:lingua_play/core/components/status_views.dart';
import 'package:lingua_play/core/constants/app_icons.dart';
import 'package:lingua_play/core/constants/app_strings.dart';
import 'package:lingua_play/core/funcations/router_handler.dart';
import 'package:lingua_play/core/funcations/translation.dart';
import 'package:lingua_play/modules/profile/profile/controller/profile_bloc.dart';
import 'package:lingua_play/modules/videos/library/view/widget/video_card.dart';

/// The last unfinished video and the book being read.
class ContinueSection extends StatelessWidget {
  const ContinueSection({super.key});

  @override
  Widget build(BuildContext context) {
    final (video, at, book) = context.select((ProfileBloc b) =>
        (b.state.lastVideo, b.state.lastVideoAt, b.state.lastBook));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (video != null) ...[
          SectionTitle(AppStrings.profileContinueVideo.trans),
          VideoCard(video: video, progress: at, compact: true),
        ],
        if (book != null) ...[
          SectionTitle(AppStrings.profileContinueBook.trans),
          Card(
            child: ListTile(
              leading: const Icon(AppIcons.bookOpenText),
              title: Text(book.title,
                  textDirection: TextDirection.ltr,
                  textAlign: context.startAlign,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis),
              subtitle: Padding(
                padding: const EdgeInsets.only(top: 6),
                child: LinearProgressIndicator(
                    value: book.percent,
                    borderRadius: BorderRadius.circular(4)),
              ),
              trailing: Text('${(book.percent * 100).round()}%'),
              onTap: () => RouterHandler.navigate(context, AppRouterKeys.reader,
                  extra: book.toMeta()),
            ),
          ),
        ],
      ],
    );
  }
}
