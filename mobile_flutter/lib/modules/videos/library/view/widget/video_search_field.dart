import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lingua_play/core/constants/app_icons.dart';
import 'package:lingua_play/core/constants/app_strings.dart';
import 'package:lingua_play/core/funcations/translation.dart';
import 'package:lingua_play/modules/videos/library/controller/video_library_bloc.dart';

/// Filters the library as you type.
class VideoSearchField extends StatelessWidget {
  const VideoSearchField({super.key});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
        child: TextField(
          decoration: InputDecoration(
            hintText: AppStrings.videosSearchHint.trans,
            prefixIcon: const Icon(AppIcons.magnifyingGlass),
            isDense: true,
          ),
          onChanged: (v) =>
              context.read<VideoLibraryBloc>().add(VideoQueryChanged(v)),
        ),
      );
}
