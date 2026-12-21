# LinguaPlay → daleel architecture migration

Reference project: `/Users/ramykhashan/Documents/Flutter_apps/daleel`.

## Decisions (user, 2026-12-08)
- State management: **flutter_bloc** exactly like daleel (`controller/<x>_bloc.dart` + `part` event/state, Equatable, sealed events, `copyWith` states).
- DI: **get_it** `sl` in `core/funcations/service_locator.dart`.
- Routing: **go_router**, `AppRouterKeys` + `getRouteInstance` + `RouterHandler`.
- Translation: **easy_localization**, `assets/languages/{en,ar,fr,de,es}.json`, `.trans` / `.transNamed`. Default **en**. Arabic copy is **Modern Standard Arabic** (no Egyptian dialect). The user picks the UI language from these five.
- Responsive: `ResponsiveUtils` + `context` extension (`useNavRail`, `contentMaxWidth`, …), `flutter_screenutil` via `ScreenUtilWrapper`.
- No `Widget _buildX()` methods: every widget is a class; screen-specific widgets live in `view/widget/<name>.dart`.
- Reader: bundled **Literata** font + reading mode (paper / sepia / night palettes, brightness-friendly, adjustable size/line height/margins) following common comfortable-reading guidance.
- Navbar: new, clearer icons.

## Target layout
```
lib/
  main.dart                     init localization, screenutil, services → runApp(localization(LinguaPlayApp()))
  lingua_play_app.dart          MultiBlocProvider (global blocs) + MaterialApp.router
  config/
    router/app_router.dart, app_router_key.dart
    theme/app_theme.dart        Brand, Lp ThemeExtension, buildTheme
    app_controller/             AppControllerBloc = settings (theme, langs, level, tts, reader prefs, ui locale)
  core/
    components/                 shared widgets (one class per file)
    constants/                  app_constant, app_enum, storage_key, app_images, languages
    funcations/                 service_locator, responsive, translation, router_handler, preference_utils, text_utils, srs …
    repository/                 supabase repository, models, AI/youtube/books/voice/translator services
  modules/
    auth/sign_in
    common/{splash, onboarding, level_gate, navbar}
    pages/{books, reader, videos, discover, player, tests_hub, assessment, practice, result, profile, words, review, quiz, dictation, settings}
```

## Migration strategy
Incremental: each phase leaves the app building and runnable. While both exist, Riverpod providers read the same get_it singletons (settings repository, Supabase repository, services) so old and new screens share state. Riverpod is removed in the last phase.

## Phases
- [x] 0 Foundation: deps, fonts (Literata), core/funcations, constants, translation files, theme move, router skeleton, app root.
- [x] 1 auth, splash/auth gate, onboarding, level gate, navbar (new icons, rail).
- [x] 2 books, reader + reading mode, word popover, tappable text.
- [x] 3 videos, discover, add video, player, shadowing.
- [x] 4 tests hub, assessment, practice, result.
- [x] 5 profile, words, review, quiz, dictation, settings (UI language picker); remove Riverpod, `lib/features`, `lib/state`, `lib/widgets`.

Each phase: analyze clean, tests pass, release build installed and checked on the emulator in portrait + landscape, light + dark.

## Notes
- Strings: add to `tool/strings/<module>.json` as `[en, ar, fr, de, es]` (Arabic = فصحى), then `python3 tool/i18n.py` (writes `assets/languages/*.json` + `AppStrings`).
- Icons: Phosphor fonts vendored (package is dead on Flutter 3.44). Add names to `tool/icons.txt`, run `python3 tool/icons.py` → `AppIcons.x` / `AppIcons.xFill`.
- App language: saved once picked in Settings; before that it follows the learner's native language when the app has it (en/ar/fr/de/es), else English (`startLocaleFor`). `changeLanguage` marks every element for rebuild after `setLocale`, because `.trans` doesn't make widgets depend on the locale.
- `DataBus` (get_it) announces words/activity/books/videos/tests changes; BLoCs subscribe directly. `ActivityRepository` replaced the Riverpod `ActivityService`.
- `TtsService` is configured from `SettingsRepository` in the service locator (no provider needed).
- Reader: `ReaderPalette` (paper/sepia/night/auto, contrast tested), `ReaderTheme.auto` appended last to keep stored indices; `readerBrightness` dims via an overlay. Paragraph headings come from `isHeading` in `core/funcations/book_text.dart`.
- Videos: `VideoLibraryBloc` and `DiscoverBloc` live on the main layout (Discover keeps each shelf's results for the session; `PagerFactory` swaps the YouTube pager in tests). `PlayerBloc` takes the video id as route extra; `AdapterFactory` swaps the player in tests. Subtitle mode and auto-pause are saved to settings. In "both" mode the next line's translation is fetched ahead. YouTube's own captions are unloaded (they repeat ours and spoil the listening challenge). The shadow bar masks the line in the listening challenge until it is revealed.
- Shared components: `core/components/player` (adapters, local video view), `core/components/shadowing` (ShadowingBloc + sheet). Catalog of Discover shelves: `core/constants/discover_catalog.dart`.
- Tests: models in `core/repository/models/assessment.dart`; exam styles in `core/constants/exam_styles.dart`; `QuestionService` (AI + seed bank) and `TestsRepository` (level, history, saving with XP, then `DataTopic.tests`) are in get_it. `TestsHubBloc` lives on the main layout; `AssessmentBloc` (placement/weekly, progress kept 3 days per language) and `PracticeBloc` take the route extra. Answer events run one at a time via `sequential()` in `core/funcations/bloc_transformers.dart`. Shared test widgets in `core/components/test_kit` (MCQ, passage, writing box, grade view, `ListeningBloc`, `SpeakingBloc`).
- Content language: question-bank notes are فصحى and shown only when the UI is Arabic; AI grading feedback is in the learner's native language; built-in task hints are translation keys (`task_<skill>_<level>_<i>`).
- Words and profile (Phase 5): `WordsRepository` (list, due, grade with XP, delete → `DataTopic.words`). `ProfileBloc` lives on the main layout (also feeds the due-words badge) and reloads on every `DataTopic`; `Stats.from` in `core/funcations/stats.dart`. Words, review, quiz, dictation and settings are routes with their own blocs. The old Home cards (goal, level, daily plan, word of the day, continue) now sit in the Profile tab; on wide screens the tab has two columns. AI explanations use the native language's prompt name (Arabic = MSA). Service errors are translated. Riverpod, `lib/features`, `lib/state`, `lib/widgets` are gone; shared widgets live in `core/components` (`top_bar/`, `status_views`, `brand_loader`, `ai_result_sheet`, `speak_button`, `centered_sliver`, `native_direction`).
- Not seen on the device: the Phase 4 result screen (it would overwrite the account's level).

### Songs (karaoke), 2026-12-09
- **Where:** a third tab in Watch, `modules/videos/songs` (`SongsBloc` on the main layout), plus the `karaoke` route (`modules/videos/karaoke`, `KaraokeBloc`).
- **Lyrics:** `LyricsService` reads LRCLIB (`User-Agent: LinguaPlay`, no personal data). With no synced lyrics, `SongsRepository.lyricsFor` asks the AI to transcribe the original song from YouTube.
- **Music:** a YouTube karaoke video, picked by duration (`pickInstrumental`, ±20 s). It is played by `YoutubeAdapter(autoPlay: false)`.
- **Recording:** `RecorderService` (package `record`) writes AAC mono 32 kbps to `song_take.m4a`, with `audioInterruption: none` so the video keeps playing. The take is uploaded to Gemini once after the song (words and pronunciation only) and then deleted.
- **Per-song memory:** SharedPreferences `song_video_`, `song_offset_` and `song_best_` + `SongRef.key`. Nothing goes in Supabase. The video is saved when singing starts, so the saved timing offset keeps matching it.
- **XP:** 20 + score/10, plus the minutes sung, through `ActivityRepository`.
