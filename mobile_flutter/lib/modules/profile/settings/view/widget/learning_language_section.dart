import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lingua_play/core/constants/languages.dart';
import 'package:lingua_play/core/funcations/translation.dart';
import 'package:lingua_play/modules/profile/settings/controller/settings_bloc.dart';

/// The language being learned.
class LearningLanguageSection extends StatelessWidget {
  const LearningLanguageSection({super.key});

  @override
  Widget build(BuildContext context) {
    final lang = context.select((SettingsBloc b) => b.state.settings.lang);
    return Card(
      child: RadioGroup<LearningLanguage>(
        groupValue: lang,
        onChanged: (v) {
          if (v != null) {
            context.read<SettingsBloc>().add(SettingsLearningChanged(v));
          }
        },
        child: Column(children: [
          for (final l in enabledLanguages)
            RadioListTile<LearningLanguage>(
              value: l,
              title: Text('${l.flag}  ${'lang_name_${l.code}'.trans}'),
            ),
        ]),
      ),
    );
  }
}
