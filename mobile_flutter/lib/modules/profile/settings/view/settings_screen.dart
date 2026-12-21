import 'package:flutter/material.dart';

import 'package:lingua_play/core/components/status_views.dart';
import 'package:lingua_play/core/constants/app_strings.dart';
import 'package:lingua_play/core/funcations/translation.dart';
import 'package:lingua_play/modules/profile/settings/view/widget/app_language_section.dart';
import 'package:lingua_play/modules/profile/settings/view/widget/goal_section.dart';
import 'package:lingua_play/modules/profile/settings/view/widget/learning_language_section.dart';
import 'package:lingua_play/modules/profile/settings/view/widget/level_section.dart';
import 'package:lingua_play/modules/profile/settings/view/widget/native_language_tile.dart';
import 'package:lingua_play/modules/profile/settings/view/widget/sign_out_button.dart';
import 'package:lingua_play/modules/profile/settings/view/widget/theme_section.dart';
import 'package:lingua_play/modules/profile/settings/view/widget/video_section.dart';
import 'package:lingua_play/modules/profile/settings/view/widget/voice_section.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(AppStrings.settingsTitle.trans)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
        children: [
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SectionTitle(AppStrings.settingsAppLanguage.trans),
                  const AppLanguageSection(),
                  SectionTitle(AppStrings.settingsLearning.trans),
                  const LearningLanguageSection(),
                  SectionTitle(AppStrings.settingsNative.trans),
                  const NativeLanguageTile(),
                  SectionTitle(AppStrings.settingsLevel.trans),
                  const LevelSection(),
                  SectionTitle(AppStrings.settingsGoal.trans),
                  const GoalSection(),
                  SectionTitle(AppStrings.settingsVoice.trans),
                  const VoiceSection(),
                  SectionTitle(AppStrings.settingsVideo.trans),
                  const VideoSection(),
                  SectionTitle(AppStrings.settingsAppearance.trans),
                  const ThemeSection(),
                  const SizedBox(height: 32),
                  const SignOutButton(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
