import 'package:get_it/get_it.dart';
import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:lingua_play/core/constants/app_constant.dart';
import 'package:lingua_play/core/funcations/preference_utils.dart';
import 'package:lingua_play/core/repository/activity_repository.dart';
import 'package:lingua_play/core/repository/ai_tutor.dart';
import 'package:lingua_play/core/repository/auth_repository.dart';
import 'package:lingua_play/core/repository/books_service.dart';
import 'package:lingua_play/core/repository/data_bus.dart';
import 'package:lingua_play/core/repository/gemini_service.dart';
import 'package:lingua_play/core/repository/lyrics_service.dart';
import 'package:lingua_play/core/repository/question_service.dart';
import 'package:lingua_play/core/repository/quick_translator.dart';
import 'package:lingua_play/core/repository/recorder_service.dart';
import 'package:lingua_play/core/repository/repository.dart';
import 'package:lingua_play/core/repository/settings_repository.dart';
import 'package:lingua_play/core/repository/songs_repository.dart';
import 'package:lingua_play/core/repository/tests_repository.dart';
import 'package:lingua_play/core/repository/transcriber.dart';
import 'package:lingua_play/core/repository/voice_service.dart';
import 'package:lingua_play/core/repository/words_repository.dart';
import 'package:lingua_play/core/repository/youtube_service.dart';

final sl = GetIt.instance;

Future<void> initService() async {
  await PreferenceUtils.init();
  if (Env.isConfigured) {
    await Supabase.initialize(
        url: Env.supabaseUrl, publishableKey: Env.supabaseAnonKey);
  }

  sl.registerLazySingleton<PreferenceUtils>(() => PreferenceUtils());
  sl.registerLazySingleton<SettingsRepository>(() => SettingsRepository(sl()));
  sl.registerLazySingleton<DataBus>(() => DataBus());
  sl.registerLazySingleton<Repository>(
      () => Repository(Supabase.instance.client));
  sl.registerLazySingleton<ActivityRepository>(
      () => ActivityRepository(sl(), sl()));
  sl.registerLazySingleton<AuthRepository>(
      () => AuthRepository(Supabase.instance.client));
  sl.registerLazySingleton<GeminiService>(() => GeminiService());
  sl.registerLazySingleton<AiTutor>(
      () => AiTutor(sl(), sl(), () => sl<SettingsRepository>().current.native));
  sl.registerLazySingleton<QuestionService>(() => QuestionService(
      sl(),
      sl(),
      sl<PreferenceUtils>().raw,
      () => sl<SettingsRepository>().current.native));
  sl.registerLazySingleton<TestsRepository>(
      () => TestsRepository(sl(), sl(), sl(), sl()));
  sl.registerLazySingleton<WordsRepository>(
      () => WordsRepository(sl(), sl(), sl(), sl()));
  sl.registerLazySingleton<QuickTranslator>(() => QuickTranslator());
  sl.registerLazySingleton<Transcriber>(() => Transcriber(sl()));
  sl.registerLazySingleton<YoutubeService>(() => YoutubeService(sl()));
  sl.registerLazySingleton<RecorderService>(() => RecorderService());
  sl.registerLazySingleton<LyricsService>(() => LyricsService(http.Client()));
  sl.registerLazySingleton<SongsRepository>(() => SongsRepository(sl(), sl(),
      sl(), sl(), sl<PreferenceUtils>().raw, sl(), sl()));
  sl.registerLazySingleton<BooksService>(() => BooksService());
  sl.registerLazySingleton<SpeechService>(() => SpeechService());
  sl.registerLazySingleton<TtsService>(() {
    // Speaks the language being learned, at the learner's speed.
    final settings = sl<SettingsRepository>();
    final tts = TtsService()
      ..configure(settings.current.lang, settings.current.ttsRate);
    settings.changes.listen((s) => tts.configure(s.lang, s.ttsRate));
    return tts;
  });
}
