import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lingua_play/config/app_controller/app_controller_bloc.dart';
import 'package:lingua_play/core/components/word_popover/controller/word_card_bloc.dart';
import 'package:lingua_play/core/components/word_popover/widget/word_card_actions.dart';
import 'package:lingua_play/core/components/word_popover/widget/word_card_header.dart';
import 'package:lingua_play/core/components/word_popover/widget/word_example.dart';

/// The meaning as used in this sentence, a note, the English gloss and an
/// example.
class WordCardMeaning extends StatelessWidget {
  const WordCardMeaning({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final e = context.read<WordCardBloc>().state.entry!;
    final rtl =
        context.select((AppControllerBloc b) => b.state.settings.native.isRtl);
    final dir = rtl ? TextDirection.rtl : TextDirection.ltr;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(18),
      child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            WordCardHeader(word: e.lemma, pos: e.pos, ipa: e.ipa, cefr: e.cefr),
            const SizedBox(height: 12),
            Divider(color: scheme.outlineVariant),
            const SizedBox(height: 10),
            Text(e.meaningAr,
                textDirection: dir,
                style:
                    const TextStyle(fontSize: 19, fontWeight: FontWeight.w700)),
            if (e.contextNoteAr != null && e.contextNoteAr!.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(e.contextNoteAr!,
                  textDirection: dir,
                  style:
                      TextStyle(color: scheme.onSurfaceVariant, height: 1.45)),
            ],
            if (e.meaningEn.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(e.meaningEn,
                  textDirection: TextDirection.ltr,
                  style: TextStyle(
                      fontSize: 14,
                      color: scheme.onSurfaceVariant,
                      height: 1.4)),
            ],
            if (e.example != null) ...[
              const SizedBox(height: 12),
              WordExample(
                  example: e.example!, translation: e.exampleAr, dir: dir),
            ],
            const SizedBox(height: 14),
            const WordCardActions(),
          ]),
    );
  }
}
