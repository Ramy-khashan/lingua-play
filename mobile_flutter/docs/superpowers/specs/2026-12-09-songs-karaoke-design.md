# Songs: karaoke practice with AI feedback

Date: 2026-12-09 · Status: Done (2026-12-09)

## Why
Learners already watch videos and shadow single sentences in LinguaPlay. Songs are what many people actually listen to in the language they learn, and singing a whole song is repeated, enjoyable speaking practice. This feature lets the learner sing a song over its instrumental, reading the lyrics as they go, and then get AI feedback on the words and pronunciation.

## Goals
- A **Songs** tab in the Watch section, next to Library and Discover.
- Find songs two ways: a curated list for the learner's level (shown first) and a search box for any song.
- Karaoke screen: the instrumental (no singer's voice) plays; the current lyric line is highlighted and large, the next line dim below.
- The learner sings the whole song without interruption while the app records.
- **Only after the song ends**: one AI report on the words and pronunciation.
  - An overall score.
  - Per line: sung right, words missed, or words said wrong.
  - Words whose pronunciation needs work, with a short tip.
  - Feedback is in the learner's native language, like the rest of the app.
- From the report, the learner can save a word to My words and replay a line.
- XP for finishing a song.

## Non-goals
- Judging pitch, melody, rhythm or singing quality.
- Removing vocals from a song ourselves.
- Feedback during the song (no interruptions mid-song).
- Uploading the learner's own audio files as songs.

## Anti-goals
These would count as failure even if the feature technically works:
- Lyrics that drift out of time with no way to fix them.
- Feedback that only says "you said this word / didn't".
- Phrasing that is vague or discouraging.
- Recording or uploading audio without the learner knowing.

## Constraints
- Architecture as in `docs/plans/2026-12-08-daleel-architecture.md`:
  - BLoC with `part` event and state files.
  - get_it `sl`, go_router, and `AppStrings` for every string (en, ar فصحى, fr, de, es).
  - No widget-returning methods; responsive (portrait, landscape and rail).
  - Phosphor icons.
- Music plays through the existing YouTube player (`core/components/player`, `YoutubeAdapter`).
- The AI is the existing `GeminiService`, which already uploads files (`uploadFile`) and returns JSON.
- `RECORD_AUDIO` is already in the Android manifest. iOS needs the microphone usage string, which already exists for speech.
- Lyrics are copyrighted. Fetching them is acceptable for a personal learning app; publishing to a store would need a review.

## Approaches considered
1. **Chosen: LRCLIB timed lyrics, YouTube karaoke instrumental, whole-song audio recording sent to Gemini.**
   - Most accurate lyrics and the only option that can judge pronunciation.
   - Costs a new recording package and one AI call per song.
2. **AI transcribes the lyrics from the original song (existing `Transcriber`), then the same recording-based feedback.**
   - Works for any song.
   - Slower; makes mistakes on sung lyrics; timing needs more adjusting.
3. **LRCLIB lyrics, feedback from on-device speech recognition while singing.**
   - No recording package needed.
   - Recognition fails over music, and it can't judge pronunciation.

The user picked approach 1. *My call:* when LRCLIB has no timed lyrics for a song, fall back to approach 2 for that song only. Without that, search results would often be dead ends. The fallback finds the original song (`"<artist> <title> lyrics"` on YouTube), runs `Transcriber.youtube` on it, and lines the result up with the instrumental using the same offset control.

## Decided design

### Finding a song
- **LRCLIB** (`https://lrclib.net/api`) is free and needs no key.
  - Use `GET /search?track_name=&artist_name=` or `GET /search?q=` for search.
  - Use `GET /get?track_name=&artist_name=&duration=` for an exact match.
  - Responses include `syncedLyrics` (LRC `[mm:ss.xx] line`), `plainLyrics`, `duration` and `instrumental`.
  - Send a generic User-Agent (`LinguaPlay`) and no personal data.
- **Curated list:** a constant catalogue per learning language (en, es, de, fr) and CEFR level, about 5–8 songs per level for English and fewer for the others.
  - Each entry has artist, title and level, plus optionally a YouTube id and offset once verified.
  - Songs should be well known, have clear diction, and avoid explicit lyrics.
- **Search:** the learner types a song or an artist. Show LRCLIB results that have synced lyrics, marked by availability.
- **Instrumental:** search YouTube (existing `YoutubeService.search`) for `"<artist> <title> karaoke instrumental"`. Pick the first result whose length is within ±20 s of the LRCLIB duration. The learner can switch to another result ("Try another version").
- Per song, keep locally (SharedPreferences, keyed by artist and title):
  - the chosen YouTube id;
  - the lyric offset;
  - the best score.

### Karaoke screen
- **Before starting:** a short card that says
  - headphones are needed so the mic doesn't pick up the music;
  - the singing is recorded and sent to the AI after the song;
  - the microphone permission prompt follows.
- **Start:** a 3-2-1 count-in, then the video plays (small or hidden video, focus on the lyrics) and recording starts together.
- **Lyrics:** the current line is highlighted with a sweep across the line, the next line is dim, and the previous line fades out. They are laid out LTR and centered. Portrait shows a video strip on top with the lyrics below; landscape puts the video and lyrics side by side.
- **Timing control:** "Lyrics early / late" in ±0.5 s steps, available during the song and saved per song.
- **Controls:** Pause pauses both playback and recording. Restart discards the recording. Stop early still allows feedback on the part that was sung.
- **When the song ends:** recording stops and the "Getting your feedback" screen shows.

### Feedback
- Record AAC/m4a, mono, about 32 kbps; a 4-minute song is about 1 MB.
- Upload it with `GeminiService.uploadFile`, then make one JSON request containing:
  - the lyric lines with their timestamps, adjusted by the offset;
  - the audio file;
  - the learner's level and native language.
- Ask the model to ignore singing quality and the background music, and to judge words and pronunciation only.
- Delete the uploaded file afterwards (`deleteFile`).
- Response schema:
  - `score` 0–100 and a `summary`;
  - `lines[]` with `index`, `status` (`right` | `missed` | `wrong`), `heard` and `note`;
  - `words[]` with `word`, `tip` and `ipa`.
- **Report screen:**
  - the score and summary;
  - a list of lines coloured by status, where a tap replays that line of the instrumental;
  - the "words to practise" chips, where a tap opens the existing word popover so the word can be saved;
  - buttons to sing again and to choose another song.
- **XP and time:** 20 XP for finishing a song plus up to 10 by score, and the minutes sung count as learning time (*my call*: they also count toward the daily plan's "watch 10 minutes"). Both go through `ActivityRepository`. Nothing new is stored in Supabase.
- On AI failure, show the error with a retry. The recording is kept until the report succeeds or the learner leaves.

### Structure
Following the existing modules:
- `core/repository/lyrics_service.dart`: LRCLIB client and LRC parser into `List<LyricLine(start, text)>`.
- `core/repository/songs_repository.dart`: catalogue, search, instrumental pick, per-song prefs, feedback request.
- `core/repository/recorder_service.dart`: wraps the `record` package.
- `core/constants/song_catalog.dart`: curated list.
- `modules/videos/songs/`:
  - the songs list tab: `SongsBloc` (level shelf and search);
  - `modules/videos/karaoke/`: `KaraokeBloc` (load, count-in, play and record, offset, finish, feedback);
  - a report view.
- Route: `AppRouterKeys.karaoke` with a `SongRef` extra.
- Strings in `tool/strings/songs.json`. New icons as needed (e.g. `microphoneStage`, already present).
- Tests:
  - the LRC parser;
  - instrumental picking by duration;
  - offset applied to the current line;
  - `KaraokeBloc` flow with fake player, recorder and AI.

## Left to the builder
- Exact curated song choices, within the criteria above.
- Visual details of the line sweep and the count-in.
- Gemini prompt wording.
- Whether the video is a small strip or hidden behind an artwork card.

## Open risks
- Karaoke uploads vary: some have long intros or a different key or tempo. The duration filter and the offset control cover most cases; tempo changes can't be fixed.
- Free-tier Gemini limits: one audio request per song should fit.
- Recording while the YouTube WebView plays audio works on Android. It needs checking on the emulator, whose mic is the host mic.
