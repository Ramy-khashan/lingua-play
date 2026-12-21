import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:lingua_play/config/router/app_router_key.dart';
import 'package:lingua_play/core/funcations/router_refresh.dart';
import 'package:lingua_play/core/funcations/service_locator.dart';
import 'package:lingua_play/core/repository/auth_repository.dart';
import 'package:lingua_play/core/repository/models/models.dart';
import 'package:lingua_play/lingua_play_app.dart';
import 'package:lingua_play/modules/books/library/controller/library_bloc.dart';
import 'package:lingua_play/modules/books/reader/controller/reader_bloc.dart';
import 'package:lingua_play/modules/books/reader/view/reader_screen.dart';
import 'package:lingua_play/modules/auth/sign_in/controller/sign_in_bloc.dart';
import 'package:lingua_play/modules/auth/sign_in/view/sign_in_screen.dart';
import 'package:lingua_play/modules/common/navbar/controller/navbar_bloc.dart';
import 'package:lingua_play/modules/common/navbar/view/navbar_screen.dart';
import 'package:lingua_play/modules/common/on_boarding/controller/on_boarding_bloc.dart';
import 'package:lingua_play/modules/common/on_boarding/view/on_boarding_screen.dart';
import 'package:lingua_play/modules/common/splash/controller/splash_bloc.dart';
import 'package:lingua_play/modules/common/splash/view/splash_screen.dart';
import 'package:lingua_play/modules/common/welcome/controller/welcome_bloc.dart';
import 'package:lingua_play/modules/common/welcome/view/welcome_screen.dart';
import 'package:lingua_play/core/constants/exam_styles.dart';
import 'package:lingua_play/core/repository/models/assessment.dart';
import 'package:lingua_play/modules/tests/assessment/controller/assessment_bloc.dart';
import 'package:lingua_play/modules/tests/assessment/view/assessment_screen.dart';
import 'package:lingua_play/modules/tests/hub/controller/tests_hub_bloc.dart';
import 'package:lingua_play/modules/tests/practice/controller/practice_bloc.dart';
import 'package:lingua_play/modules/tests/practice/view/practice_screen.dart';
import 'package:lingua_play/modules/tests/result/view/assessment_result_screen.dart';
import 'package:lingua_play/modules/profile/profile/controller/profile_bloc.dart';
import 'package:lingua_play/modules/profile/settings/controller/settings_bloc.dart';
import 'package:lingua_play/modules/profile/settings/view/settings_screen.dart';
import 'package:lingua_play/core/repository/models/song.dart';
import 'package:lingua_play/modules/videos/karaoke/controller/karaoke_bloc.dart';
import 'package:lingua_play/modules/videos/karaoke/view/karaoke_screen.dart';
import 'package:lingua_play/modules/videos/songs/controller/songs_bloc.dart';
import 'package:lingua_play/modules/words/dictation/controller/dictation_bloc.dart';
import 'package:lingua_play/modules/words/dictation/view/dictation_screen.dart';
import 'package:lingua_play/modules/words/list/controller/words_bloc.dart';
import 'package:lingua_play/modules/words/list/view/words_screen.dart';
import 'package:lingua_play/modules/words/quiz/controller/quiz_bloc.dart';
import 'package:lingua_play/modules/words/quiz/view/quiz_screen.dart';
import 'package:lingua_play/modules/words/review/controller/review_bloc.dart';
import 'package:lingua_play/modules/words/review/view/review_screen.dart';
import 'package:lingua_play/modules/videos/discover/controller/discover_bloc.dart';
import 'package:lingua_play/modules/videos/library/controller/video_library_bloc.dart';
import 'package:lingua_play/modules/videos/player/controller/player_bloc.dart';
import 'package:lingua_play/modules/videos/player/view/player_screen.dart';

final GoRouter appRouter = GoRouter(
  navigatorKey: LinguaPlayApp.navigatorKey,
  initialLocation: AppRouterKeys.splash,
  refreshListenable: RouterRefresh([sl<AuthRepository>().changes]),
  redirect: (context, state) {
    final signedIn = sl<AuthRepository>().hasSession;
    final atLogin = state.matchedLocation == AppRouterKeys.login;
    if (!signedIn && !atLogin) return AppRouterKeys.login;
    if (signedIn && atLogin) return AppRouterKeys.splash;
    return null;
  },
  routes: <RouteBase>[
    getRouteInstance(
      AppRouterKeys.splash,
      (state) => BlocProvider(
        create: (_) => SplashBloc(sl(), sl(), sl(), sl(), sl())
          ..add(const SplashStarted()),
        child: const SplashScreen(),
      ),
    ),
    getRouteInstance(
      AppRouterKeys.login,
      (state) => BlocProvider(
        create: (_) => SignInBloc(sl()),
        child: const SignInScreen(),
      ),
    ),
    getRouteInstance(
      AppRouterKeys.onBoarding,
      (state) => BlocProvider(
        create: (_) => OnBoardingBloc(sl(), sl()),
        child: const OnBoardingScreen(),
      ),
    ),
    getRouteInstance(
      AppRouterKeys.welcome,
      (state) => BlocProvider(
        create: (_) => WelcomeBloc(sl(), sl(), sl(),
            error: state.extra is String ? state.extra! as String : '')
          ..add(const WelcomeStarted()),
        child: const WelcomeScreen(),
      ),
    ),
    getRouteInstance(
      AppRouterKeys.mainLayout,
      (state) => MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => NavbarBloc()),
          BlocProvider(
            create: (_) => LibraryBloc(sl(), sl(), sl(), sl())
              ..add(const LibraryStarted()),
          ),
          BlocProvider(
            create: (_) => VideoLibraryBloc(sl(), sl(), sl())
              ..add(const VideoLibraryStarted()),
          ),
          BlocProvider(
            create: (_) => DiscoverBloc(sl())..add(const DiscoverStarted()),
          ),
          BlocProvider(
            create: (_) => SongsBloc(sl(), sl())..add(const SongsStarted()),
          ),
          BlocProvider(
            create: (_) =>
                TestsHubBloc(sl(), sl(), sl())..add(const TestsHubStarted()),
          ),
          BlocProvider(
            create: (_) => ProfileBloc(sl(), sl(), sl(), sl(), sl(), sl())
              ..add(const ProfileStarted()),
          ),
        ],
        child: const NavbarScreen(),
      ),
    ),
    getRouteInstance(
      AppRouterKeys.karaoke,
      (state) => BlocProvider(
        create: (_) => KaraokeBloc(state.extra! as SongRef, sl(), sl())
          ..add(const KaraokeOpened()),
        child: const KaraokeScreen(),
      ),
    ),
    getRouteInstance(
      AppRouterKeys.reader,
      (state) => BlocProvider(
        create: (_) =>
            ReaderBloc(state.extra! as BookMeta, sl(), sl(), sl(), sl(), sl())
              ..add(const ReaderStarted()),
        child: const ReaderScreen(),
      ),
    ),
    getRouteInstance(
      AppRouterKeys.player,
      (state) => BlocProvider(
        create: (_) =>
            PlayerBloc(state.extra! as String, sl(), sl(), sl(), sl(), sl())
              ..add(const PlayerStarted()),
        child: const PlayerScreen(),
      ),
    ),
    getRouteInstance(
      AppRouterKeys.assessment,
      (state) => BlocProvider(
        create: (_) =>
            AssessmentBloc(state.extra! as TestKind, sl(), sl(), sl(), sl())
              ..add(const AssessmentOpened()),
        child: const AssessmentScreen(),
      ),
    ),
    getRouteInstance(
      AppRouterKeys.practice,
      (state) => BlocProvider(
        create: (_) =>
            PracticeBloc(state.extra! as PracticeArgs, sl(), sl(), sl())
              ..add(const PracticeStarted()),
        child: const PracticeScreen(),
      ),
    ),
    getRouteInstance(
      AppRouterKeys.assessmentResult,
      (state) =>
          AssessmentResultScreen(result: state.extra! as AssessmentResult),
    ),
    getRouteInstance(
      AppRouterKeys.words,
      (state) => BlocProvider(
        create: (_) => WordsBloc(sl(), sl(), sl())..add(const WordsStarted()),
        child: const WordsScreen(),
      ),
    ),
    getRouteInstance(
      AppRouterKeys.review,
      (state) => BlocProvider(
        create: (_) => ReviewBloc(sl())..add(const ReviewStarted()),
        child: const ReviewScreen(),
      ),
    ),
    getRouteInstance(
      AppRouterKeys.quiz,
      (state) => BlocProvider(
        create: (_) => QuizBloc(sl(), sl())..add(const QuizStarted()),
        child: const QuizScreen(),
      ),
    ),
    getRouteInstance(
      AppRouterKeys.dictation,
      (state) => BlocProvider(
        create: (_) => DictationBloc(sl(), sl())..add(const DictationStarted()),
        child: const DictationScreen(),
      ),
    ),
    getRouteInstance(
      AppRouterKeys.settings,
      (state) => BlocProvider(
        create: (_) => SettingsBloc(sl(), sl(), sl(), sl()),
        child: const SettingsScreen(),
      ),
    ),
  ],
);

GoRoute getRouteInstance(
  String path,
  Widget Function(GoRouterState state) screen,
) =>
    GoRoute(
      path: path.startsWith('/') ? path : '/$path',
      name: path,
      builder: (BuildContext context, GoRouterState state) => screen(state),
    );
