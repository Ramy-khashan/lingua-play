import 'package:flutter/material.dart';

import 'package:lingua_play/core/constants/app_icons.dart';
import 'package:lingua_play/core/constants/app_strings.dart';
import 'package:lingua_play/core/funcations/service_locator.dart';
import 'package:lingua_play/core/funcations/translation.dart';
import 'package:lingua_play/core/repository/voice_service.dart';

/// Reads [text] aloud in the language being learned.
class SpeakButton extends StatelessWidget {
  const SpeakButton(this.text, {super.key, this.tonal = false, this.size});
  final String text;
  final bool tonal;
  final double? size;

  @override
  Widget build(BuildContext context) {
    void speak() => sl<TtsService>().speak(text);
    const icon = Icon(AppIcons.speakerHigh);
    final tip = AppStrings.wordSpeak.trans;
    return tonal
        ? IconButton.filledTonal(
            tooltip: tip, iconSize: size, onPressed: speak, icon: icon)
        : IconButton(
            tooltip: tip, iconSize: size, onPressed: speak, icon: icon);
  }
}
