import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lingua_play/config/theme/app_theme.dart';
import 'package:lingua_play/core/components/native_direction.dart';
import 'package:lingua_play/core/components/speak_button.dart';
import 'package:lingua_play/core/repository/models/models.dart';
import 'package:lingua_play/modules/words/list/controller/words_bloc.dart';
import 'package:lingua_play/modules/words/list/view/widget/word_details_sheet.dart';
import 'package:lingua_play/modules/words/list/view/widget/word_status_chip.dart';

/// A saved word with its meaning; tap for details.
class WordTile extends StatelessWidget {
  const WordTile({super.key, required this.word});
  final SavedWord word;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        onTap: () => showModalBottomSheet<void>(
          context: context,
          showDragHandle: true,
          isScrollControlled: true,
          builder: (_) => BlocProvider.value(
            value: context.read<WordsBloc>(),
            child: WordDetailsSheet(word: word),
          ),
        ),
        leading: SpeakButton(word.lemma),
        title: Text(word.lemma,
            textDirection: TextDirection.ltr,
            textAlign: context.startAlign,
            style: const TextStyle(
                fontWeight: FontWeight.w700, fontFamily: Brand.readingFont)),
        subtitle: Text(word.meaningAr ?? '',
            maxLines: 1, overflow: TextOverflow.ellipsis),
        trailing: WordStatusChip(word: word),
      ),
    );
  }
}
