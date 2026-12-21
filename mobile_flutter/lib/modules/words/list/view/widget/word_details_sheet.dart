import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lingua_play/config/theme/app_theme.dart';
import 'package:lingua_play/core/components/speak_button.dart';
import 'package:lingua_play/core/constants/app_icons.dart';
import 'package:lingua_play/core/constants/app_strings.dart';
import 'package:lingua_play/core/funcations/translation.dart';
import 'package:lingua_play/core/repository/models/models.dart';
import 'package:lingua_play/modules/words/list/controller/words_bloc.dart';

/// A word's pronunciation, meaning, where it was met and its next review.
class WordDetailsSheet extends StatelessWidget {
  const WordDetailsSheet({super.key, required this.word});
  final SavedWord word;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final muted = TextStyle(color: scheme.onSurfaceVariant, fontSize: 12.5);
    final days = word.dueAt.difference(DateTime.now()).inDays + 1;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Directionality(
            textDirection: TextDirection.ltr,
            child: Row(children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(word.lemma,
                        style: Theme.of(context)
                            .textTheme
                            .headlineSmall
                            ?.copyWith(
                                fontWeight: FontWeight.w800,
                                fontFamily: Brand.readingFont)),
                    if (word.ipa != null)
                      Text(
                          '/${word.ipa!.replaceAll('/', '')}/  ${word.pos ?? ''}',
                          style: TextStyle(color: scheme.onSurfaceVariant)),
                  ],
                ),
              ),
              SpeakButton(word.lemma, tonal: true),
            ]),
          ),
          const SizedBox(height: 12),
          Text(word.meaningAr ?? '',
              style:
                  const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
          if ((word.meaningEn ?? '').isNotEmpty)
            Text(word.meaningEn!, textDirection: TextDirection.ltr),
          if (word.context != null) ...[
            const SizedBox(height: 14),
            Text(
                AppStrings.wordsSeenIn
                    .transNamed({'source': word.sourceTitle ?? ''}),
                style: muted),
            const SizedBox(height: 4),
            Directionality(
              textDirection: TextDirection.ltr,
              child: Row(children: [
                Expanded(
                  child: Text('“${word.context}”',
                      style: const TextStyle(
                          fontStyle: FontStyle.italic,
                          fontFamily: Brand.readingFont)),
                ),
                SpeakButton(word.context!),
              ]),
            ),
          ],
          const SizedBox(height: 14),
          Text(
            word.isDue
                ? AppStrings.wordsNextNow.transNamed({'reps': '${word.reps}'})
                : AppStrings.wordsNextInDays
                    .transNamed({'n': '$days', 'reps': '${word.reps}'}),
            style: muted,
          ),
          const SizedBox(height: 16),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton.icon(
              style: TextButton.styleFrom(foregroundColor: scheme.error),
              onPressed: () {
                context.read<WordsBloc>().add(WordsDeleted(word.id));
                Navigator.pop(context);
              },
              icon: const Icon(AppIcons.trash),
              label: Text(AppStrings.wordsDelete.trans),
            ),
          ),
        ],
      ),
    );
  }
}
