# LUNARA Architecture

## Overview

LUNARA is a Flutter Android application built around a small set of layers:

1. **Presentation** (`lib/screens`, `lib/core/widgets`, `lib/core/theme`) — custom widgets reproducing the approved prototype, with centralised colour/typography/spacing/motion tokens.
2. **Application state** (`lib/state`) — Riverpod providers for dependency injection, shell tab selection, Studio drafts and session opening helpers.
3. **Domain and services** (`lib/services`) — audio engine, session player controller, narration providers, script parser, document importer, reminders and native playback bridge.
4. **Data** (`lib/data`) — models, offline content library, SQLite database and repository.

Localisation uses Flutter's `gen-l10n`; all interface strings live in `lib/l10n/app_en.arb` and `lib/l10n/app_hi.arb`. Content (session titles, narration lines, affirmations) lives in `lib/data/content/content_library.dart` with English and Hindi variants, separate from UI code.

## Startup and Live Intro

`main()` runs `LunaraApp`, which builds `MaterialApp.router` and shows the Live Intro at `/`.

`bootstrapProvider` initialises in parallel:

- `LunaraRepository.init()` — SharedPreferences and SQLite.
- `AndroidTtsProvider.initialize()` — engine/voice discovery.
- `AudioEngine.initialize()` — just_audio layers.
- `ReminderService.initialize()` — notification plugin and local timezone.
- `SessionPlayerController.initialize()` — audio session and system audio event listeners.

After these finish, the narration voice is restored (or a default voice for the UI language is selected) and an enabled daily reminder is rescheduled. The intro transitions to `/onboarding` on first launch or `/shell` afterwards. The intro only plays on cold start; returning from the background does not replay it.

## Navigation

`go_router` routes:

| Route | Screen |
|---|---|
| `/` | Live Intro |
| `/onboarding` | Onboarding |
| `/shell` | Root shell with 5 tabs (Home, Explore, Create, Saved, Profile) |
| `/visualization` | Visualization library / active stage / custom builder |
| `/affirmations` | Affirmations & gratitude |
| `/voices` | Voice Library |
| `/breathing` | Guided breathing |
| `/timer` | Silent meditation timer |
| `/player` | Full-screen meditation player (slide-up + fade transition) |

The shell uses an `IndexedStack` so tab state is kept. The bottom navigation is custom to match the prototype. The mini player sits above the navigation whenever a session is loaded.

## Theme and design tokens

`lib/core/theme/lunara_theme.dart` defines:

- `LunaraPalette` (`ThemeExtension`) with all prototype colour tokens for **Midnight Dreamscape** and the **Soft Dusk** variant.
- `LunaraSpace` spacing, radii and motion durations (`180 / 320 / 560 ms`, calm cubic-bezier `0.22, 1, 0.36, 1`).
- `LunaraFonts` and `LunaraText` typography helpers using bundled fonts.
- `buildLunaraTheme()` with slider, dialog, bottom sheet, snack bar and page transition styling.

Reduced motion: ambient stars, breath orb, skeleton shimmer, transitions and icon shifts respect `MediaQuery.disableAnimations`.

## Database structure (SQLite, `lunara.db`, version 1)

| Table | Columns |
|---|---|
| `saved_sessions` | `session_id` PK, `saved_at` |
| `history` | `id` PK autoincrement, `session_id`, `title`, `category`, `seconds`, `completed`, `played_at` |
| `custom_sessions` | `id` PK, `title`, `description`, `script`, `voice_id`, `speed`, `ambience`, `music`, `background`, `duration_min`, `created_at` |
| `imported_scripts` | `id` PK, `title`, `file_name`, `original_path`, `extracted_text`, `segments`, `created_at` |
| `personal_affirmations` | `id` PK, `text`, `created_at` |
| `favourite_affirmations` | `id` PK, `affirmation_id`, `created_at` |
| `gratitude_notes` | `id` PK, `text`, `created_at` |
| `downloaded_voices` | `id` PK, `downloaded_at` |

SharedPreferences keys: `onboarded`, `language`, `theme`, `mood`, `goals`, `profile_name`, `selected_voice_id`, `selected_voice_label`, `reminders_enabled`, `reminder_hour`, `reminder_minute`, `reminder_title`, `reminder_body`, `narration_speed`, `pitch`, `voice_volume`, `ambience_volume`, `music_volume`, `daily_goal_minutes`, `last_session_id`.

Migrations are handled through `onUpgrade` without deleting data. Imported original documents are copied to `<app documents>/imported_originals/`.

## Audio architecture

Three independent layers:

1. **Voice narration** — `NarrationProvider` (V1: `AndroidTtsProvider` using `flutter_tts`).
2. **Ambience** — `AudioEngine` `just_audio` player looping a bundled WAV asset.
3. **Background music** — second `just_audio` player with its own volume and loop.

`AudioEngine` owns asset switching, per-layer volume, fade-in on play, fade-out on pause, `[SOUND: …]` cue switching and clean disposal. `just_audio` players are created with `handleInterruptions: false, handleAudioSessionActivation: false` so focus is handled in one place by `audio_session`.

`SessionPlayerController` is a `ChangeNotifier` (exposed via `playerControllerProvider`) that:

- Parses the session script into a timeline with `ScriptParser`.
- Advances position with a 200 ms timer using real elapsed time.
- Speaks narration lines when entering narration segments, switches ambience on sound cues and applies speed cues.
- Supports play/pause, seek, ±15 s skip, quiet mode, per-layer volume, narration speed, and restart after completion.
- Records completed sessions (and partial listening over 15 s) in history.
- Listens to `audio_session` interruption events (pause and resume) and `becomingNoisy` (pause when headphones disconnect).
- Starts/stops a native Android foreground service (`PlaybackService`) through the `lunara/playback_service` MethodChannel so playback stays alive with the screen off or app backgrounded.

## Script parser and Script Studio

`lib/services/script/script_parser.dart` recognises directives:

```
[PAUSE: 10s] [BREATHE: 4s] [WAIT: 30s] [REPEAT: 3] [SOUND: rain] [SPEED: slow]
```

- Ordinary lines become narration with estimated duration based on word count and speed.
- Blank lines add a short pause; sentence-ending punctuation adds a small automatic pause.
- `[REPEAT: n]` duplicates the previous narration n times in total.
- `[SPEED: slow|fast|normal]` changes the speed for following narration.
- `[SOUND: rain|ocean|forest|none]` maps to bundled ambience assets.

Script Studio keeps the original script text untouched until the user edits, imports or saves. Imported documents are stored as extracted text plus a preserved copy of the original file. Segment edits update the timeline and regenerate the editor text. Custom sessions store the script and settings in SQLite.

## Document importing

`DocumentImporter` supports:

- TXT / Markdown: UTF-8 text read with malformed-sequence fallback.
- PDF: text extraction via `syncfusion_flutter_pdf`.
- DOCX: `archive` unzip + lightweight WordprocessingML text-run/paragraph extraction.

Failures are reported with a dialog; the source file is preserved and the editor content is not silently changed.

## Narration providers

`lib/services/narration/narration_provider.dart` defines:

- `NarrationProvider` interface (availability, voices, selection, speak, stop, pause, preview, dispose).
- `NarrationVoice` model including real offline capability, locale, engine, quality and latency.
- `VoicePackProvider` interface for future downloadable packs and `UnavailableNeuralVoicePacks` that lists candidates honestly as not included in V1.

The UI and player never reference `flutter_tts` directly.
