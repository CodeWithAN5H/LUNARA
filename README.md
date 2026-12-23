# LUNARA

LUNARA is a free, offline-first meditation, mindfulness, visualization and manifestation companion for Android, built with Flutter.

It follows the approved Antigravity UI prototype kept in [`LUNARA_UI/`](LUNARA_UI) (the original prototype and its assets are preserved there as reference).

## Principles

- Completely free: no ads, no subscriptions, no paywalls.
- No account, no login, no cloud server.
- Offline-first: content, timeline parsing, local files, SQLite storage and device TTS all work without internet.
- English and Hindi interface (`en`, `hi`), switchable at any time and preserved after restart.
- No guilt-based streak pressure.
- All user data stays on the device.

## Features (V1)

| Area | What is implemented |
|---|---|
| Live Intro | Animated crescent/aura intro that initialises preferences, SQLite, audio, narration engine and reminders in parallel, with a skip option and no artificial delay. |
| Onboarding | 4 slides, language choice (EN/HI), optional goals, skip always available. |
| Home | Time-aware greeting, optional 6-state mood check-in (tailors recommendations), recommended hero session, continue listening, daily affirmation, visualizations strip, recently played, gentle rhythm summary and optional daily goal. |
| Explore | Live search, featured collections, all 10 categories, brief skeleton loading, custom sessions, visualizations, empty state with reset. |
| Meditation player | Full-screen immersive player with SVG environment, breathing orb, captions, play/pause, seek, ±15 s skip, 3 independent mixers (voice, ambience, music), quiet mode, save, minimize to mini player, exit confirmation, completion tracking. |
| Audio engine | Three layers: device TTS narration, looping ambience and looping background music. Fade in/out, per-layer volume, audio focus/interruption handling, headphone (becoming noisy) pause, native Android foreground playback service for screen-off/background playback. |
| Narration | Replaceable `NarrationProvider` interface. `AndroidTtsProvider` discovers real engines/voices, reports real offline capability from the engine (`network_required`), supports English and Hindi voices, speed, pitch, voice selection and preview. |
| Voice Library | Filters by language, shows real device voices with quality/latency/offline status, previews via the real TTS engine, selects the default voice, opens Android TTS settings, and honestly lists future neural voice packs as not included in V1. |
| Breathing | Guided breathing with configurable inhale/hold/exhale and cycles, animated orb + phase countdown, optional voice cues and ambience, 3 presets. |
| Silent timer | Functional silent meditation timer with progress ring, pause/resume/reset. |
| Visualization | Future-self, goal, dream-life and guided imagery sessions plus a custom visualization builder that can play or save. |
| Affirmations & gratitude | Curated bilingual affirmations, personal affirmations, favourites, gratitude notes. |
| Script Studio | Monospace editor, cue chips (`PAUSE`, `BREATHE`, `WAIT`, `REPEAT`, `SOUND`, `SPEED`), automatic parsing of plain scripts, editable timeline segments (edit/delete), TXT/MD/PDF/DOCX import with original preserved, real TTS preview, custom session settings (voice, speed, description, ambience, music), save to Saved. |
| Saved | Meditations, affirmations, custom sessions, imported scripts (open in Studio / delete), downloaded/offline device voices. |
| Profile & Settings | Local profile name, stats, language, voice library, Midnight/Soft Dusk appearance, optional daily reminders with time picker, privacy dialog, audio mixers, narration speed/pitch, optional daily goal, history with delete/clear, about. |
| Persistence | SQLite (sqflite) for saved items, history, custom sessions, imported scripts, affirmations, gratitude notes and downloads; SharedPreferences for settings. |
| Localization | Flutter `gen-l10n` with `app_en.arb` and `app_hi.arb`; content library localized per item. |

## Repository layout

```
lib/
  core/            theme tokens, router, shared widgets, l10n helpers
  data/            models, content library, SQLite database, repository
  services/        audio engine, session player, narration providers, script parser, document importer, reminders, platform bridge
  state/           Riverpod providers, playback request builders
  screens/         intro, onboarding, shell, home, explore, visualization, affirmations, create (Script Studio), voices, saved, profile, player, breathing
  l10n/            ARB files and generated localizations
assets/
  ui/              approved logo, backgrounds and illustrations (from the prototype)
  audio/           original generated looping ambience and music
  fonts/           bundled OFL fonts (Cormorant Garamond, Plus Jakarta Sans, Noto Sans Devanagari, JetBrains Mono)
android/           Android project incl. MainActivity MethodChannel and PlaybackService
LUNARA_UI/         original approved HTML/CSS/JS prototype and assets (reference only)
tools/             asset generators (audio loops, app icons)
docs/              architecture, development, voice engines, testing, releases
test/              unit and widget tests
```

## Requirements

- Flutter 3.50.x (Dart 3.14)
- Android SDK platform 37 (`compileSdk = 37`, required by `flutter_local_notifications` 23.x), JDK 17+
- Android 7.0+ device (API 24, Flutter default `minSdk`)

## Run and build

```bash
flutter pub get
flutter gen-l10n
flutter analyze
flutter test
flutter run -d <android-device>
flutter build apk --release
```

Release APK output: `build/app/outputs/flutter-apk/app-release.apk`.

## Voice engines in V1

- **Android System TTS** is the bundled narration provider. English and Hindi work when the device has those voices; offline operation depends on installed local voice data, which the Voice Library reports accurately.
- **Kokoro, Piper/Sherpa-ONNX and RHVoice** are intentionally not bundled in V1. The provider architecture is ready for them. See [`docs/VOICE_ENGINES.md`](docs/VOICE_ENGINES.md) for licence and technical findings.

## Documentation

- [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md)
- [docs/DEVELOPMENT.md](docs/DEVELOPMENT.md)
- [docs/VOICE_ENGINES.md](docs/VOICE_ENGINES.md)
- [docs/TESTING.md](docs/TESTING.md)
- [docs/RELEASES.md](docs/RELEASES.md)

## Credits and licences

- UI design and original SVG/PNG assets: the LUNARA Antigravity prototype in `LUNARA_UI/`.
- Bundled fonts: Cormorant Garamond, Plus Jakarta Sans, JetBrains Mono, Noto Sans Devanagari (SIL Open Font License).
- Looping ambience and music assets are original synthetic audio generated by `tools/gen_audio.py`.
- Flutter packages are used under their respective open-source licences.
