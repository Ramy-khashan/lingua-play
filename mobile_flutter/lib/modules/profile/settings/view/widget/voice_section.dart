import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lingua_play/core/constants/app_icons.dart';
import 'package:lingua_play/core/constants/app_strings.dart';
import 'package:lingua_play/core/funcations/service_locator.dart';
import 'package:lingua_play/core/funcations/translation.dart';
import 'package:lingua_play/core/repository/voice_service.dart';
import 'package:lingua_play/modules/profile/settings/controller/settings_bloc.dart';

/// How fast the app reads aloud, with a sample.
class VoiceSection extends StatelessWidget {
  const VoiceSection({super.key});

  static const _samples = {
    'en': 'This is how I sound.',
    'fr': 'Voici comment je parle.',
    'de': 'So klinge ich.',
    'es': 'Así suena mi voz.',
  };

  @override
  Widget build(BuildContext context) {
    final (rate, lang) = context.select((SettingsBloc b) =>
        (b.state.settings.ttsRate, b.state.settings.lang.code));
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(children: [
          Text(AppStrings.settingsSpeechRate.trans),
          Expanded(
            child: Slider(
              value: rate,
              min: 0.2,
              max: 0.7,
              divisions: 10,
              label: rate.toStringAsFixed(2),
              onChanged: (v) =>
                  context.read<SettingsBloc>().add(SettingsTtsRateChanged(v)),
            ),
          ),
          IconButton(
            tooltip: AppStrings.settingsHearSample.trans,
            onPressed: () =>
                sl<TtsService>().speak(_samples[lang] ?? _samples['en']!),
            icon: const Icon(AppIcons.playCircle),
          ),
        ]),
      ),
    );
  }
}
