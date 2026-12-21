import 'package:flutter/material.dart';

import 'package:lingua_play/core/constants/app_strings.dart';
import 'package:lingua_play/core/funcations/translation.dart';

/// Asks before deleting a video from the shared library.
Future<bool> confirmDeleteVideo(BuildContext context) async =>
    await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(AppStrings.videosDeleteTitle.trans),
        content: Text(AppStrings.videosDeleteBody.trans),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(AppStrings.cancel.trans)),
          FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(AppStrings.videosDelete.trans)),
        ],
      ),
    ) ??
    false;
