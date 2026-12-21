import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lingua_play/config/theme/app_theme.dart';
import 'package:lingua_play/core/components/native_direction.dart';
import 'package:lingua_play/core/components/speak_button.dart';
import 'package:lingua_play/core/components/status_views.dart';
import 'package:lingua_play/core/constants/app_strings.dart';
import 'package:lingua_play/core/funcations/translation.dart';
import 'package:lingua_play/modules/profile/profile/controller/profile_bloc.dart';

/// One of the saved words, a different one each day.
class WordOfDayCard extends StatelessWidget {
  const WordOfDayCard({super.key});

  @override
  Widget build(BuildContext context) {
    final word =
        context.select((ProfileBloc b) => b.state.wordOfDay(DateTime.now()));
    if (word == null) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionTitle(AppStrings.profileWordOfDay.trans),
        Card(
          child: ListTile(
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            title: Text(word.lemma,
                textDirection: TextDirection.ltr,
                textAlign: context.startAlign,
                style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    fontFamily: Brand.readingFont)),
            subtitle: Text(word.meaningAr ?? ''),
            trailing: SpeakButton(word.lemma, tonal: true),
          ),
        ),
      ],
    );
  }
}
