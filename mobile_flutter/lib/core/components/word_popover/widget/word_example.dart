import 'package:flutter/material.dart';

import 'package:lingua_play/config/theme/app_theme.dart';
import 'package:lingua_play/core/constants/app_icons.dart';
import 'package:lingua_play/core/constants/app_strings.dart';
import 'package:lingua_play/core/funcations/service_locator.dart';
import 'package:lingua_play/core/funcations/translation.dart';
import 'package:lingua_play/core/repository/voice_service.dart';

/// An example sentence with a listen button and its translation.
class WordExample extends StatelessWidget {
  const WordExample(
      {super.key, required this.example, this.translation, required this.dir});
  final String example;
  final String? translation;
  final TextDirection dir;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 8, 4, 10),
      decoration: BoxDecoration(
        color: scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Directionality(
          textDirection: TextDirection.ltr,
          child: Row(children: [
            Expanded(
              child: Text(example,
                  style: const TextStyle(
                      fontFamily: Brand.readingFont,
                      fontStyle: FontStyle.italic,
                      fontSize: 16,
                      height: 1.45)),
            ),
            IconButton(
              tooltip: AppStrings.wordListenExample.trans,
              icon: const Icon(AppIcons.playCircle),
              onPressed: () => sl<TtsService>().speak(example),
            ),
          ]),
        ),
        if (translation != null)
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 8),
            child: Text(translation!,
                textDirection: dir,
                style: TextStyle(color: scheme.onSurfaceVariant)),
          ),
      ]),
    );
  }
}
