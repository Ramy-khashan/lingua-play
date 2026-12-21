import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lingua_play/config/theme/app_theme.dart';
import 'package:lingua_play/core/components/speak_button.dart';
import 'package:lingua_play/core/constants/app_strings.dart';
import 'package:lingua_play/core/funcations/translation.dart';
import 'package:lingua_play/modules/words/review/controller/review_bloc.dart';

/// The word (and where it was met); tap to see its meaning.
class ReviewCard extends StatelessWidget {
  const ReviewCard({super.key});

  @override
  Widget build(BuildContext context) {
    final (word, flipped) =
        context.select((ReviewBloc b) => (b.state.current, b.state.flipped));
    if (word == null) return const SizedBox.shrink();
    final scheme = Theme.of(context).colorScheme;
    return GestureDetector(
      onTap: flipped
          ? null
          : () => context.read<ReviewBloc>().add(const ReviewFlipped()),
      child: Card(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(word.lemma,
                    textAlign: TextAlign.center,
                    textDirection: TextDirection.ltr,
                    style: Theme.of(context).textTheme.displaySmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        fontFamily: Brand.readingFont)),
                const SizedBox(height: 8),
                SpeakButton(word.lemma, tonal: true),
                if (word.context != null) ...[
                  const SizedBox(height: 20),
                  Text('“${word.context}”',
                      textAlign: TextAlign.center,
                      textDirection: TextDirection.ltr,
                      style: TextStyle(
                          fontStyle: FontStyle.italic,
                          fontFamily: Brand.readingFont,
                          color: scheme.onSurfaceVariant,
                          fontSize: 16)),
                ],
                const SizedBox(height: 24),
                AnimatedCrossFade(
                  duration: const Duration(milliseconds: 220),
                  crossFadeState: flipped
                      ? CrossFadeState.showSecond
                      : CrossFadeState.showFirst,
                  firstChild: Text(AppStrings.reviewTapToSee.trans,
                      style: TextStyle(color: scheme.primary)),
                  secondChild: Column(children: [
                    const Divider(),
                    const SizedBox(height: 8),
                    if (word.ipa != null)
                      Text(
                          '/${word.ipa!.replaceAll('/', '')}/  ${word.pos ?? ''}',
                          textDirection: TextDirection.ltr,
                          style: TextStyle(color: scheme.onSurfaceVariant)),
                    const SizedBox(height: 8),
                    Text(word.meaningAr ?? '',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            fontSize: 24, fontWeight: FontWeight.w800)),
                    if ((word.meaningEn ?? '').isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(word.meaningEn!,
                          textAlign: TextAlign.center,
                          textDirection: TextDirection.ltr),
                    ],
                  ]),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
