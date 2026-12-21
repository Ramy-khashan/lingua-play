import 'package:flutter/material.dart';

import 'package:lingua_play/config/theme/app_theme.dart';
import 'package:lingua_play/core/constants/app_icons.dart';
import 'package:lingua_play/core/constants/app_strings.dart';
import 'package:lingua_play/core/funcations/service_locator.dart';
import 'package:lingua_play/core/funcations/translation.dart';
import 'package:lingua_play/core/repository/voice_service.dart';
import 'package:lingua_play/core/components/top_bar/lp_top_bar.dart';

/// The word, its part of speech, IPA and CEFR level, and two audio buttons.
class WordCardHeader extends StatelessWidget {
  const WordCardHeader(
      {super.key, required this.word, this.pos, this.ipa, this.cefr});
  final String word;
  final String? pos;
  final String? ipa;
  final String? cefr;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Expanded(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(word,
                style: TextStyle(
                  fontFamily: Brand.readingFont,
                  fontSize: 26,
                  fontWeight: FontWeight.w700,
                  color: scheme.primary,
                  height: 1.15,
                )),
            const SizedBox(height: 4),
            Wrap(
                spacing: 8,
                runSpacing: 4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  if (pos != null && pos!.isNotEmpty)
                    Text(pos!,
                        style: TextStyle(
                            fontStyle: FontStyle.italic,
                            color: scheme.onSurfaceVariant)),
                  if (ipa != null && ipa!.isNotEmpty)
                    Text('/${ipa!.replaceAll('/', '')}/',
                        style: TextStyle(color: scheme.onSurfaceVariant)),
                  if (cefr != null) CefrBadge(cefr!, small: true),
                ]),
          ]),
        ),
        const SizedBox(width: 8),
        IconButton.filled(
          tooltip: AppStrings.wordSpeak.trans,
          onPressed: () => sl<TtsService>().speak(word),
          icon: const Icon(AppIcons.speakerHigh),
        ),
        IconButton(
          tooltip: AppStrings.wordSpeakSlow.trans,
          onPressed: () => sl<TtsService>().speak(word, rate: 0.25),
          icon: const Icon(AppIcons.personSimpleWalk),
        ),
      ]),
    );
  }
}
