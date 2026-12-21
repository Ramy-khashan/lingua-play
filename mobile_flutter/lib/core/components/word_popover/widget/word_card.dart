import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lingua_play/core/components/app_snack.dart';
import 'package:lingua_play/core/components/word_popover/controller/word_card_bloc.dart';
import 'package:lingua_play/core/components/word_popover/widget/word_card_loading.dart';
import 'package:lingua_play/core/components/word_popover/widget/word_card_meaning.dart';
import 'package:lingua_play/core/constants/app_constant.dart';
import 'package:lingua_play/core/constants/app_enum.dart';
import 'package:lingua_play/core/constants/app_strings.dart';
import 'package:lingua_play/core/funcations/translation.dart';
import 'package:lingua_play/core/components/status_views.dart';

/// The dictionary card: word, part of speech, IPA, audio, meaning in
/// context, an example with its translation, CEFR tag and "save".
class WordCard extends StatelessWidget {
  const WordCard({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final dark = Theme.of(context).brightness == Brightness.dark;
    return BlocListener<WordCardBloc, WordCardState>(
      listenWhen: (previous, current) =>
          current.notice != WordNotice.none &&
          previous.notice != current.notice,
      listener: (context, state) {
        AppSnack(
            context,
            switch (state.notice) {
              WordNotice.saved =>
                AppStrings.wordSavedXp.transNamed({'xp': '${Xp.saveWord}'}),
              WordNotice.already => AppStrings.wordAlreadySaved.trans,
              _ => AppStrings.wordSaveFailed.transNamed({'error': state.error}),
            });
        context.read<WordCardBloc>().add(const WordCardNoticeConsumed());
      },
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: dark ? 0.5 : 0.12),
              blurRadius: 24,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Material(
          color: scheme.surfaceContainerLow,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(color: scheme.outlineVariant),
          ),
          clipBehavior: Clip.antiAlias,
          child: AnimatedSize(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOut,
            alignment: Alignment.topCenter,
            child: BlocBuilder<WordCardBloc, WordCardState>(
              buildWhen: (previous, current) =>
                  previous.status != current.status ||
                  previous.quick != current.quick,
              builder: (context, state) => switch (state.status) {
                RequestStatus.success => const WordCardMeaning(),
                RequestStatus.failed => SizedBox(
                    height: 220,
                    child: ErrorBox(
                      message: state.error,
                      onRetry: () => context
                          .read<WordCardBloc>()
                          .add(const WordCardStarted()),
                    ),
                  ),
                _ => WordCardLoading(quick: state.quick),
              },
            ),
          ),
        ),
      ),
    );
  }
}
