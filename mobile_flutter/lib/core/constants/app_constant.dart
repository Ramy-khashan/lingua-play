/// Values come from `--dart-define-from-file=env.json`.
class Env {
  static const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const supabaseAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');
  static const geminiApiKey = String.fromEnvironment('GEMINI_API_KEY');
  static const geminiModel = String.fromEnvironment('GEMINI_MODEL',
      defaultValue: 'gemini-3.5-flash-lite');

  static bool get isConfigured =>
      supabaseUrl.isNotEmpty && supabaseAnonKey.isNotEmpty;
  static bool get hasAi => geminiApiKey.isNotEmpty;
}

/// XP rewards — tweak freely.
class Xp {
  static const saveWord = 5;
  static const review = 2;
  static const quizCorrect = 1;
  static const dictationGood = 2;
  static const shadowingGood = 3;
  static const perMinute = 1; // watching or reading
}
