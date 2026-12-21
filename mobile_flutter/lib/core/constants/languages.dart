/// Every language the app knows about.
///
/// The whole app is driven by [LearningLanguage] (captions, TTS, speech
/// recognition, AI prompts, book search, DB rows all carry a `lang` code),
/// so Phase 2 = add the language to [enabledLanguages] and test it.
enum LearningLanguage {
  en(
    code: 'en',
    englishName: 'English',
    flag: '🇬🇧',
    ttsLocale: 'en-US',
    sttLocale: 'en_US',
  ),
  es(
    code: 'es',
    englishName: 'Spanish',
    flag: '🇪🇸',
    ttsLocale: 'es-ES',
    sttLocale: 'es_ES',
  ),
  de(
    code: 'de',
    englishName: 'German',
    flag: '🇩🇪',
    ttsLocale: 'de-DE',
    sttLocale: 'de_DE',
  ),
  fr(
    code: 'fr',
    englishName: 'French',
    flag: '🇫🇷',
    ttsLocale: 'fr-FR',
    sttLocale: 'fr_FR',
  );

  const LearningLanguage({
    required this.code,
    required this.englishName,
    required this.flag,
    required this.ttsLocale,
    required this.sttLocale,
  });

  final String code;
  final String englishName;
  final String flag;
  final String ttsLocale;
  final String sttLocale;

  bool get isEnabled => enabledLanguages.contains(this);

  static LearningLanguage fromCode(String? code) => LearningLanguage.values
      .firstWhere((l) => l.code == code, orElse: () => LearningLanguage.en);
}

const enabledLanguages = LearningLanguage.values;

/// The language the learner already speaks: meanings and translations are
/// written in it.
enum NativeLanguage {
  ar('ar', 'العربية', 'Arabic', 'Modern Standard Arabic'),
  en('en', 'English', 'English', 'English'),
  fr('fr', 'Français', 'French', 'French'),
  de('de', 'Deutsch', 'German', 'German'),
  es('es', 'Español', 'Spanish', 'Spanish'),
  it('it', 'Italiano', 'Italian', 'Italian'),
  pt('pt', 'Português', 'Portuguese', 'Portuguese'),
  tr('tr', 'Türkçe', 'Turkish', 'Turkish'),
  ru('ru', 'Русский', 'Russian', 'Russian'),
  ur('ur', 'اردو', 'Urdu', 'Urdu'),
  hi('hi', 'हिन्दी', 'Hindi', 'Hindi'),
  zh('zh', '中文', 'Chinese', 'Simplified Chinese'),
  id('id', 'Bahasa Indonesia', 'Indonesian', 'Indonesian');

  const NativeLanguage(
      this.code, this.nativeName, this.englishName, this.promptName);
  final String code;

  /// The language's name written in itself.
  final String nativeName;
  final String englishName;

  /// How prompts ask the AI to write in this language.
  final String promptName;

  bool get isRtl => this == ar || this == ur;

  static NativeLanguage fromCode(String? code) => NativeLanguage.values
      .firstWhere((l) => l.code == code, orElse: () => NativeLanguage.ar);
}

/// CEFR levels, lowest first. Index = numeric level (A1 = 0 … C2 = 5).
const cefrLevels = ['A1', 'A2', 'B1', 'B2', 'C1', 'C2'];

int cefrIndex(String level) {
  final i = cefrLevels.indexOf(level.toUpperCase());
  return i < 0 ? 2 : i;
}

/// Continuous score (0 = start of A1 … 6 = top of C2) → level label.
String cefrFromScore(double score) =>
    cefrLevels[score.floor().clamp(0, cefrLevels.length - 1)];
