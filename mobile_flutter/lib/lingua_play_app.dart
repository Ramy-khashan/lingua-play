import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lingua_play/config/app_controller/app_controller_bloc.dart';
import 'package:lingua_play/config/router/app_router.dart';
import 'package:lingua_play/config/theme/app_theme.dart';
import 'package:lingua_play/core/constants/app_strings.dart';
import 'package:lingua_play/core/funcations/responsive.dart';
import 'package:lingua_play/core/funcations/service_locator.dart';
import 'package:lingua_play/core/funcations/translation.dart';

class LinguaPlayApp extends StatelessWidget {
  const LinguaPlayApp({super.key});

  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();

  @override
  Widget build(BuildContext context) {
    return ScreenUtilWrapper(
      child: BlocProvider(
        create: (_) => AppControllerBloc(sl()),
        child: BlocSelector<AppControllerBloc, AppControllerState, ThemeMode>(
          selector: (state) => state.settings.themeMode,
          builder: (context, themeMode) => MaterialApp.router(
            title: AppStrings.appName,
            debugShowCheckedModeBanner: false,
            theme: buildTheme(Brightness.light),
            darkTheme: buildTheme(Brightness.dark),
            themeMode: themeMode,
            themeAnimationDuration: const Duration(milliseconds: 200),
            themeAnimationCurve: Curves.easeOut,
            locale: locale(context),
            supportedLocales: supportedLocales(context),
            localizationsDelegates: localizationDelegates(context),
            routerConfig: appRouter,
          ),
        ),
      ),
    );
  }
}

/// Shown when the app was built without env.json.
class MissingConfigApp extends StatelessWidget {
  const MissingConfigApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        localizationsDelegates: localizationDelegates(context),
        supportedLocales: supportedLocales(context),
        locale: locale(context),
        home: Scaffold(
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(AppStrings.missingConfig.trans,
                  textAlign: TextAlign.center),
            ),
          ),
        ),
      );
}
