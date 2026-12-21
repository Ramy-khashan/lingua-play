import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

/// App UI languages. English is the default; Arabic is Modern Standard Arabic.
const appLocales = [
  Locale('en'),
  Locale('ar'),
  Locale('fr'),
  Locale('de'),
  Locale('es'),
];

Future<void> initLocalization() async {
  await EasyLocalization.ensureInitialized();
  EasyLocalization.logger.enableBuildModes = [];
}

/// Until the learner picks the app's language, it follows their own
/// language when the app speaks it, else English.
Locale startLocaleFor(String nativeCode) =>
    appLocales.firstWhere((l) => l.languageCode == nativeCode,
        orElse: () => const Locale('en'));

EasyLocalization localization(Widget app,
        {Locale start = const Locale('en')}) =>
    EasyLocalization(
      supportedLocales: appLocales,
      path: 'assets/languages',
      fallbackLocale: const Locale('en'),
      startLocale: start,
      saveLocale: true,
      useFallbackTranslations: true,
      child: app,
    );

List<LocalizationsDelegate<dynamic>> localizationDelegates(
        BuildContext context) =>
    context.localizationDelegates;

List<Locale> supportedLocales(BuildContext context) => context.supportedLocales;

Locale locale(BuildContext context) => context.locale;

/// Switches the app's language. Strings are read with [Translation.trans],
/// which doesn't tie a widget to the locale, so every widget is rebuilt
/// (keeping its state) once the new strings are loaded.
Future<void> changeLanguage(BuildContext context, String lang) async {
  await context.setLocale(Locale(lang));
  WidgetsBinding.instance.addPostFrameCallback((_) {
    void rebuild(Element e) {
      e.markNeedsBuild();
      e.visitChildren(rebuild);
    }

    WidgetsBinding.instance.rootElement?.visitChildren(rebuild);
  });
}

extension Translation on String {
  String get trans => tr(this);

  String transNamed(Map<String, String> args) => tr(this, namedArgs: args);

  String transArgs(List<String> args) => tr(this, args: args);

  bool get hasTrans {
    try {
      return trExists(this);
    } catch (_) {
      return false;
    }
  }

  String get transIfExists => hasTrans ? trans : this;
}
