import 'package:flutter/material.dart';

import 'package:lingua_play/core/constants/app_constant.dart';
import 'package:lingua_play/core/funcations/responsive.dart';
import 'package:lingua_play/core/funcations/service_locator.dart';
import 'package:lingua_play/core/funcations/translation.dart';
import 'package:lingua_play/core/repository/settings_repository.dart';
import 'package:lingua_play/lingua_play_app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Future.wait([initLocalization(), initScreenUtils(), initService()]);
  runApp(localization(
    Env.isConfigured ? const LinguaPlayApp() : const MissingConfigApp(),
    start: startLocaleFor(sl<SettingsRepository>().current.native.code),
  ));
}
