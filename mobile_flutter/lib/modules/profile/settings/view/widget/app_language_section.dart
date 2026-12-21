import 'package:flutter/material.dart';

import 'package:lingua_play/core/funcations/translation.dart';

/// The language of the app itself.
class AppLanguageSection extends StatelessWidget {
  const AppLanguageSection({super.key});

  /// Each language's name written in itself.
  static const _names = {
    'en': 'English',
    'ar': 'العربية',
    'fr': 'Français',
    'de': 'Deutsch',
    'es': 'Español',
  };

  @override
  Widget build(BuildContext context) {
    final current = locale(context).languageCode;
    return Card(
      child: RadioGroup<String>(
        groupValue: current,
        onChanged: (code) {
          if (code != null) changeLanguage(context, code);
        },
        child: Column(children: [
          for (final l in appLocales)
            RadioListTile<String>(
              value: l.languageCode,
              title: Text(_names[l.languageCode]!),
            ),
        ]),
      ),
    );
  }
}
