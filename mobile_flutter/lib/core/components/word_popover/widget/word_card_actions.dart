import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lingua_play/core/components/word_popover/controller/word_card_bloc.dart';
import 'package:lingua_play/core/constants/app_icons.dart';
import 'package:lingua_play/core/constants/app_strings.dart';
import 'package:lingua_play/core/funcations/service_locator.dart';
import 'package:lingua_play/core/funcations/translation.dart';
import 'package:lingua_play/core/repository/ai_tutor.dart';
import 'package:lingua_play/core/repository/settings_repository.dart';
import 'package:lingua_play/core/components/ai_result_sheet.dart';

/// "Save to my words" and "Explain the sentence".
class WordCardActions extends StatelessWidget {
  const WordCardActions({super.key});

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<WordCardBloc>();
    return Row(children: [
      Expanded(
        child: BlocBuilder<WordCardBloc, WordCardState>(
          buildWhen: (previous, current) =>
              previous.saved != current.saved ||
              previous.saving != current.saving,
          builder: (context, state) => AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            child: state.saved
                ? FilledButton.tonalIcon(
                    key: const ValueKey('saved'),
                    onPressed: null,
                    icon: const Icon(AppIcons.bookmarkSimpleFill),
                    label: Text(AppStrings.wordInList.trans),
                  )
                : FilledButton.icon(
                    key: const ValueKey('save'),
                    onPressed: state.saving
                        ? null
                        : () => bloc.add(const WordCardSavePressed()),
                    icon: const Icon(AppIcons.bookmarkSimple),
                    label: Text(AppStrings.wordSave.trans),
                  ),
          ),
        ),
      ),
      const SizedBox(width: 8),
      TextButton.icon(
        onPressed: () {
          final s = sl<SettingsRepository>().current;
          showAiResultSheet(
            context,
            title: AppStrings.wordExplainTitle.trans,
            task: () =>
                sl<AiTutor>().explainSentence(bloc.sentence, s.lang, s.level),
          );
        },
        icon: const Icon(AppIcons.sparkle, size: 18),
        label: Text(AppStrings.wordExplainSentence.trans),
      ),
    ]);
  }
}
