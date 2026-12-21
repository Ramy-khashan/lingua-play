# Songs Karaoke Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** A Songs tab in Watch: pick a song (from a curated list for your level, or by search), sing it over its instrumental with timed lyrics, and get one AI report on words and pronunciation after the song ends.

**Architecture:**
- **Lyrics:** timed lyrics come from LRCLIB.
- **Instrumental:** the karaoke version is a YouTube video played through the existing `YoutubeAdapter`.
- **Recording and report:** the learner's singing is recorded to an m4a file with `record`, uploaded to Gemini (`uploadFile`), and judged in one JSON request.
- **Blocs:**
  - `SongsBloc` (on the main layout) runs the tab.
  - `KaraokeBloc` (on the route) runs a song from loading to the report.

**Tech Stack:**
- Flutter 3.44.8 (FVM): `fvm flutter …`.
- flutter_bloc 9, get_it, go_router, easy_localization.
- `record` (new), `http`, `youtube_player_iframe`.

**Spec:** `docs/superpowers/specs/2026-12-09-songs-karaoke-design.md`

## Global Constraints
- **Architecture:** per `docs/plans/2026-12-08-daleel-architecture.md`.
  - The bloc lives in `controller/` with `part` event and state files.
  - The view lives in `view/` and `view/widget/`.
  - DI through `sl`; navigation through `RouterHandler.navigate` and `AppRouterKeys`.
  - No widget-returning methods; private widget classes instead.
- **Strings:**
  - Every UI string goes in `tool/strings/songs.json` as `[en, ar (فصحى), fr, de, es]`, then `python3 tool/i18n.py`.
  - Keys match `[a-z][a-z0-9_]*`.
- **Icons:** Phosphor only (`tool/icons.txt`, then `python3 tool/icons.py`).
- **Lyrics direction:** lyrics are in the learned language: LTR, `Brand.readingFont`, aligned to the page start with `context.startAlign`.
- **Feedback language:** the learner's native language (`settings.native.promptName`).
- **AI judging:** the AI judges words and pronunciation only, never pitch, melody or rhythm.
- **Storage:** nothing new in Supabase. Per-song data goes in SharedPreferences (`PreferenceUtils().raw`).
- **XP and time:** 20 XP for finishing plus `(score / 10).round()` (0–10). The minutes sung go through `ActivityRepository.add(xp:, minutes:)`.
- **LRCLIB:** send `User-Agent: LinguaPlay`, and no personal data.
- **Secrets:** never print env.json values. Build with `--dart-define-from-file=env.json`.
- **Version control:** the project is not a git repo, so the "commit" step is: `fvm flutter analyze` shows "No issues found!" and the task's tests pass.

## Review Focus
1. **A song with no synced lyrics on LRCLIB:** the fallback transcribes the original song. If that fails too, the learner sees a clear error with "Choose another song", not a spinner. Test: `KaraokeBloc` with lyrics returning null and the transcriber throwing ends in `KaraokePhase.failed`.
2. **No instrumental within ±20 s of the lyrics' duration:** the closest result is used anyway, and "Try another version" moves through the rest of the results. Test: `pickInstrumental` with no match in range returns the closest one.
3. **Microphone permission denied:** singing doesn't start, and a message says to allow the microphone. Test: the recorder's `hasPermission` is false, so the phase stays `ready` and `error` is set.
4. **Stopping early or an empty recording:** stopping early still sends what was sung. A recording shorter than 5 s skips the AI and shows "Sing at least a few lines". Test: stop after 2 s reaches `failed` with `songTooShort`, and the AI is never called.
5. **AI failure after singing:** the recording is kept, and Retry sends the same file again without singing again. Test: the AI fails once, then the retry succeeds, and the recording is not restarted.

---

### Task 1: LRCLIB client and LRC parser

**Files:**
- Create: `lib/core/repository/models/song.dart`
- Create: `lib/core/repository/lyrics_service.dart`
- Test: `test/lyrics_service_test.dart`

**Interfaces:**
- Produces:
  - `class LyricLine { final Duration start; final String text; }` (Equatable).
  - `class SongRef { artist, title, String? level, Duration? duration }` (Equatable).
    - `key => '${artist.toLowerCase()}|${title.toLowerCase()}'`.
  - `class SongLyrics { SongRef song; List<LyricLine> lines; bool synced }`.
  - `List<LyricLine> parseLrc(String lrc)`.
  - `LyricsService(http.Client client)`, with:
    - `Future<List<SongRef>> search(String query)`: synced results only, deduplicated by `key`, at most 20.
    - `Future<SongLyrics?> lyrics(SongRef song)`: `/get` first, then `/search` if `/get` returns 404. Null when nothing is synced.

- [ ] **Step 1: Write the failing tests**
```dart
test('parseLrc reads lines, skips tags and blanks, sorts, handles multi-stamps', () {
  final l = parseLrc('[ar:X]\n[00:12.50]Hello\n[00:05.00][00:20.00]Again\n[00:30.00]\n');
  expect(l.map((e) => (e.start.inMilliseconds, e.text)), [(5000,'Again'),(12500,'Hello'),(20000,'Again')]);
});
test('search keeps synced results only, deduped', () async {
  // MockClient returns two entries for the same song (one without syncedLyrics) and one instrumental
  expect((await service.search('adele hello')).map((s) => s.title), ['Hello']);
});
test('lyrics falls back to search when /get is 404, null if nothing synced', ...);
test('requests carry User-Agent LinguaPlay', ...);
```
- [ ] **Step 2: Run** `fvm flutter test test/lyrics_service_test.dart`. Expected: FAIL (`lyrics_service.dart` missing).
- [ ] **Step 3: Implement**
  - The base URL is `https://lrclib.net/api`.
  - Filter out entries where `instrumental == true` or `syncedLyrics` is empty.
  - `duration` comes in seconds as a num.
  - Use `package:http/testing.dart` `MockClient` in the tests.
- [ ] **Step 4: Run.** Expected: PASS.
- [ ] **Step 5: Analyze clean.**

### Task 2: Catalogue, instrumental pick, per-song memory, AI report

**Files:**
- Create: `lib/core/constants/song_catalog.dart`
- Create: `lib/core/repository/songs_repository.dart`
- Modify: `lib/core/funcations/service_locator.dart` to register `LyricsService(http.Client())` and `SongsRepository(...)`.
- Test: `test/songs_repository_test.dart`

**Interfaces:**
- Consumes:
  - `LyricsService` (Task 1).
  - `YoutubeService.search(String, {bool captionsOnly})` → `List<YoutubeHit>` (`id`, `title`, `duration`).
  - `Transcriber.youtube(id, duration, lang)` → `List<Cue>`.
  - `GeminiService.uploadFile(File, mimeType:)` → `GeminiFile(uri, mimeType, name)`.
  - `GeminiService.generate(parts, json: true, schema:, timeout:)`.
  - `GeminiService.deleteFile`.
- Produces:
  - `const Map<String, List<SongRef>> songCatalog` (keys `en`, `es`, `de`, `fr`; each `SongRef` has a level).
  - `List<SongRef> catalogFor(String lang, String level)`: that level first, then neighbours by distance.
  - `YoutubeHit? pickInstrumental(List<YoutubeHit> hits, Duration? target)`:
    - the first hit within ±20 s;
    - else the closest by `duration`;
    - else the first hit;
    - null when `hits` is empty.
  - `class LineResult { int index; LineStatus status /* right|missed|wrong */; String heard; String note; }`.
  - `class WordTip { String word; String tip; String ipa; }`.
  - `class SongReport { int score; String summary; List<LineResult> lines; List<WordTip> words; }`, with `fromJson`.
  - `SongsRepository(LyricsService, YoutubeService, Transcriber, GeminiService, SharedPreferences, SettingsRepository, ActivityRepository)`, with:
    - `Future<List<SongRef>> search(String q)`.
    - `Future<SongLyrics> lyricsFor(SongRef s)`. When LRCLIB returns null it:
      - searches `"<artist> <title> lyrics"`;
      - transcribes the first hit;
      - maps each `Cue` to a `LyricLine`;
      - returns `synced: false`;
      - throws `SongException(AppStrings.songsNoLyrics.trans)` if that fails too.
    - `Future<List<YoutubeHit>> instrumentals(SongRef s)`: query `"<artist> <title> karaoke instrumental"` with `captionsOnly: false`. The saved id, if any, is moved first; otherwise the list is ordered by `pickInstrumental`.
    - `String? savedVideo(SongRef)` / `void saveVideo(SongRef, String id)`.
    - `Duration offset(SongRef)` / `void saveOffset(SongRef, Duration)`.
    - `int? best(SongRef)` / `void saveBest(SongRef, int)`: keeps the max.
    - Pref keys: `song_video_<key>`, `song_offset_<key>`, `song_best_<key>`.
    - `Future<SongReport> judge(SongRef, List<LyricLine> lines, Duration offset, File audio)`:
      - upload with mime `audio/mp4`;
      - make one schema-constrained JSON request with timeout 90 s;
      - `deleteFile` in `finally`.
    - `Future<void> reward(int score, Duration sung)`: `xp = 20 + (score / 10).round()`, `minutes = sung.inMinutes`.

- [ ] **Step 1: Write the failing tests**
```dart
test('pickInstrumental: within 20 s, else closest, else first', () {
  hits([210, 245, 300]) with target 240 → id of 245; target 400 → 300; no durations → first; [] → null
});
test('catalogFor puts the level first then neighbours', () {
  expect(catalogFor('en','B1').first.level, 'B1');
  expect(catalogFor('en','B1').map((s)=>s.level).toSet().containsAll({'A2','B2'}), isTrue);
});
test('per-song memory: video, offset, best keeps the max', ...);
test('SongReport.fromJson clamps score 0..100 and unknown status → wrong', ...);
test('reward gives 20 + score/10 XP and the minutes sung', ...); // fake ActivityRepository
test('lyricsFor falls back to transcription; throws SongException when that fails', ...); // fakes
```
- [ ] **Step 2: Run** `fvm flutter test test/songs_repository_test.dart`. Expected: FAIL.
- [ ] **Step 3: Implement.** Make `GeminiService` and `Transcriber` replaceable with fakes in tests (`implements` plus `noSuchMethod`, as in `test/words_profile_test.dart`).
  - **Prompt** (text part, followed by the `fileData` part):
    - "Learner level {level}; native language {native.promptName}; language {lang.englishName}."
    - "Numbered lyric lines with start times: …"
    - "The audio is the learner singing these lyrics over music. Ignore the music and singing quality, pitch and rhythm. Judge only whether each line's words were sung and how they were pronounced."
    - "Write `summary`, `note` and `tip` in {native.promptName}. Be specific and encouraging."
  - **Schema:**
    - `score` INTEGER and `summary` STRING;
    - `lines[]` with `{index INTEGER, status STRING enum [right, missed, wrong], heard STRING, note STRING}`;
    - `words[]` with `{word, tip, ipa}`.
  - **Catalogue:**
    - English: 5–8 songs per level.
    - es, de, fr: 2–4 per level.
    - Choose well-known songs with clear diction and no explicit lyrics.
- [ ] **Step 4: Run.** Expected: PASS.
- [ ] **Step 5: Analyze clean.**

### Task 3: Recorder

**Files:**
- Modify: `pubspec.yaml` (add `record: ^6.0.0`; use whatever version resolves on Flutter 3.44.8), then `fvm flutter pub get`.
- Create: `lib/core/repository/recorder_service.dart`, registered in `service_locator.dart`.
- Check: `ios/Runner/Info.plist` has `NSMicrophoneUsageDescription`.

**Interfaces:**
- Produces `RecorderService`, with:
  - `Future<bool> hasPermission()`;
  - `Future<void> start()`: AAC-LC, mono, 32000 bps, 44100 Hz, written to `<temp>/song_take.m4a` (overwrites);
  - `Future<void> pause()` / `Future<void> resume()`;
  - `Future<File?> stop()`;
  - `Future<void> cancel()` (deletes the file);
  - `Stream<double> get level`: amplitude 0..1 for a small meter.

- [ ] **Step 1:** Add the dependency and implement the service as a thin wrapper over `AudioRecorder` (nothing to unit test).
- [ ] **Step 2:** `fvm flutter analyze` is clean and `fvm flutter build apk --debug` succeeds.

### Task 4: Songs tab

**Files:**
- Create: `lib/modules/videos/songs/controller/songs_bloc.dart` (+ `songs_event.dart`, `songs_state.dart`).
- Create views:
  - `lib/modules/videos/songs/view/songs_tab.dart`;
  - widgets `song_search_field.dart`, `level_songs_list.dart`, `song_tile.dart`, `headphones_note.dart`.
- Modify:
  - `lib/modules/videos/library/view/videos_screen.dart`: a third tab, "Songs";
  - `lib/config/router/app_router.dart`: add `SongsBloc(sl(), sl())..add(SongsStarted())` to the main layout providers;
  - the `karaoke` route (Task 6 adds the screen).
- Strings: `tool/strings/songs.json`.
- Test: `test/songs_bloc_test.dart`.

**Interfaces:**
- Consumes `SongsRepository.search`, `catalogFor`, `best`, and `SettingsRepository` (lang, level).
- Produces `SongsBloc`:
  - Events: `SongsStarted`, `SongsQueryChanged(String)` (debounced 400 ms; empty shows the catalogue), `_SongsLanguageChanged`.
  - State: `level`, `catalog: List<SongRef>`, `query`, `results: List<SongRef>`, `searching: bool`, `error: String`.
- Tapping a song calls `RouterHandler.navigate(context, AppRouterKeys.karaoke, extra: songRef)`.

- [ ] **Step 1: Failing tests:**
  - the catalogue follows the settings level and language;
  - a query searches, and clearing it returns to the catalogue;
  - a search error sets `error` and keeps the catalogue.
- [ ] **Step 2: Run.** Expected: FAIL.
- [ ] **Step 3: Implement the bloc and the views.**
  - Each tile shows the title, the artist, a level badge (`CefrBadge`) and the best score if any.
  - The list is centered with `AdaptivePage` and laid out as a grid when the width is ≥ 640.
- [ ] **Step 4: Run tests.** Expected: PASS. Analyze clean.

### Task 5: KaraokeBloc

**Files:**
- Create: `lib/modules/videos/karaoke/controller/karaoke_bloc.dart` (+ `karaoke_event.dart`, `karaoke_state.dart`).
- Test: `test/karaoke_bloc_test.dart`.

**Interfaces:**
- Consumes:
  - `SongsRepository` (Task 2);
  - `RecorderService` (Task 3);
  - `PlayerAdapter` via `typedef KaraokePlayerFactory = PlayerAdapter Function(String youtubeId)`, defaulting to `YoutubeAdapter(id)`.
- Produces `KaraokeBloc(SongRef song, SongsRepository, RecorderService, {KaraokePlayerFactory? playerFor})`:
  - `enum KaraokePhase { loading, ready, countIn, singing, paused, judging, report, failed }`.
  - **Events:**
    - `KaraokeOpened`: loads the lyrics and instrumentals, creates and inits the player, then goes to `ready`.
    - `KaraokeStartPressed`: checks the permission, then `countIn` (3 → 1, one per second), then starts the recorder and `player.play()`, then `singing`.
    - `KaraokePausePressed` / `KaraokeResumePressed`.
    - `KaraokeRestartPressed`: cancels the recording, seeks to 0, goes back to `ready`.
    - `KaraokeStopPressed`: the same as the end of the song.
    - `KaraokeOffsetNudged(int stepsOf500ms)`: saved through `saveOffset`.
    - `KaraokeOtherVersionPressed`: next instrumental, `saveVideo`, back to `ready`.
    - `KaraokeRetryPressed`: judges the kept file again.
    - `KaraokeLinePlayed(int index)`: seeks to the line start and plays until the next line's start.
    - `_KaraokeTicked(Duration)`.
  - **State:** `phase`, `lyrics`, `hits`, `hitIndex`, `offset`, `position`, `countdown`, `report`, `error`, `sung` (Duration).
    - `current => index of the last line whose start + offset <= position` (-1 before the first).
  - **End of the song:** the position reaches the player's last known position ≥ `lines.last.start + 8 s`, and the player stops advancing for 2 s, or the video ends.
    - Then: `recorder.stop()`.
    - If `sung < 5 s`: `failed` with `AppStrings.songsTooShort`.
    - Otherwise: `judging` → `judge(...)`, then `report`, `saveBest`, `reward`.
    - On an error: `failed` with the file kept.
  - `close()` cancels the recorder and disposes of the player.

- [ ] **Step 1: Failing tests** (fake player with a controllable position stream, fake recorder, fake repository):
```dart
test('opens: lyrics + saved offset, phase ready');
test('current line follows position + offset', () { offset +1 s shifts which line is current });
test('permission denied keeps ready with an error');
test('start: countdown 3,2,1 then singing, recorder started once');
test('end of song judges, saves best, rewards once');
test('stop after 2 s → failed(tooShort), judge never called');
test('AI fails then Retry succeeds without re-recording');
test('no lyrics anywhere → failed with songsNoLyrics');
test('other version moves to the next hit and saves it');
```
- [ ] **Step 2: Run.** Expected: FAIL.
- [ ] **Step 3: Implement.**
  - Inject a `Duration tick` for the count-in so the tests run fast (default 1 s).
  - Use `sequential()` for the start, stop and retry events.
- [ ] **Step 4: Run.** Expected: PASS. Analyze clean.

### Task 6: Karaoke and report screens

**Files:**
- Create:
  - `lib/modules/videos/karaoke/view/karaoke_screen.dart`;
  - widgets `karaoke_intro.dart` (headphones and recording notice, start, other version), `count_in.dart`, `lyrics_view.dart` (current line large with a left-to-right sweep over its duration, next line dim, previous line fading), `karaoke_controls.dart` (pause or resume, restart, stop, lyrics earlier or later), `judging_view.dart`, `song_report_view.dart` (score, summary, lines coloured by status that replay on tap, word chips that open the existing word popover, sing again, other song), `karaoke_failed.dart`.
- Modify:
  - `lib/config/router/app_router_key.dart`: `karaoke = '/karaoke'`;
  - the route in `app_router.dart`: `KaraokeBloc(state.extra! as SongRef, sl(), sl())..add(const KaraokeOpened())`.
- Strings: add to `tool/strings/songs.json`.

**Interfaces:**
- Consumes `KaraokeBloc` (Task 5) and the word popover from `core/components/word_popover` (open it the way the reader does).

- [ ] **Step 1: Build the views.**
  - Portrait: the video strip (`player.view()`) on top, 16:9, at most 30% of the height, with the lyrics below.
  - Landscape: the video and lyrics side by side.
  - Respect `SafeArea` at the bottom, and keep the screen awake while singing if a wakelock already exists. Otherwise skip it.
- [ ] **Step 2:**
  - `python3 tool/i18n.py`;
  - `fvm flutter analyze` is clean;
  - `fvm flutter test`: all pass.
- [ ] **Step 3: Device check.**
  - Build the release, then `adb -s emulator-5554 install -r`.
  - Songs tab: the catalogue shows and search works.
  - Open a song: the intro shows, then the count-in, the lyrics sweep, and the timing nudge works.
  - Confirm on the device that recording works while the YouTube WebView plays.
  - Stop early, at more than 5 s: the report appears.
  - Check portrait and landscape, light and dark, ar and en.

### Task 7: Docs
- [ ] Add a "Songs" note to `docs/plans/2026-12-08-daleel-architecture.md` (LRCLIB, recorder, per-song prefs, no Supabase), and mark the spec status as Done.
