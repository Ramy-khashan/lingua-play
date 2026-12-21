import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lingua_play/config/router/app_router_key.dart';
import 'package:lingua_play/config/theme/app_theme.dart';
import 'package:lingua_play/core/constants/app_icons.dart';
import 'package:lingua_play/core/constants/app_strings.dart';
import 'package:lingua_play/core/funcations/router_handler.dart';
import 'package:lingua_play/core/funcations/service_locator.dart';
import 'package:lingua_play/core/funcations/translation.dart';
import 'package:lingua_play/core/repository/voice_service.dart';
import 'package:lingua_play/modules/profile/profile/controller/profile_bloc.dart';

/// Word counts, the latest words, and the way to review or browse them.
class SavedWordsCard extends StatelessWidget {
  const SavedWordsCard({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<ProfileBloc>().state;
    final words = state.words;
    final due = state.dueCount;
    final scheme = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              words.isEmpty
                  ? AppStrings.profileWordsEmpty.trans
                  : AppStrings.profileWordsCounts.transNamed({
                      'n': '${words.length}',
                      'mastered': '${state.masteredCount}',
                      'due': '$due',
                    }),
              style: TextStyle(color: scheme.onSurfaceVariant),
            ),
            if (words.isNotEmpty) ...[
              const SizedBox(height: 10),
              Directionality(
                textDirection: TextDirection.ltr,
                child: Wrap(spacing: 6, runSpacing: 6, children: [
                  for (final w in words.take(8))
                    ActionChip(
                      label: Text(w.lemma,
                          style:
                              const TextStyle(fontFamily: Brand.readingFont)),
                      onPressed: () => sl<TtsService>().speak(w.lemma),
                    ),
                ]),
              ),
            ],
            const SizedBox(height: 12),
            Row(children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: due == 0
                      ? null
                      : () =>
                          RouterHandler.navigate(context, AppRouterKeys.review),
                  icon: const Icon(AppIcons.cards),
                  label: Text(
                    due == 0
                        ? AppStrings.profileNoReview.trans
                        : AppStrings.profileReviewN.transNamed({'n': '$due'}),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () =>
                      RouterHandler.navigate(context, AppRouterKeys.words),
                  icon: const Icon(AppIcons.bookmarks),
                  label: Text(AppStrings.profileAllWords.trans,
                      maxLines: 1, overflow: TextOverflow.ellipsis),
                ),
              ),
            ]),
          ],
        ),
      ),
    );
  }
}
