# LUNARA Testing

## Automated checks

| Check | Command | Scope |
|---|---|---|
| Static analysis | `flutter analyze` | All Dart code. No errors or warnings expected (info-level Material deprecation notices from Flutter 3.50 remain). |
| Unit tests | `flutter test test/script_parser_test.dart` | Script parser directives, REPEAT expansion, automatic interpretation, minimum duration, serialisation, time formatting. |
| Widget tests | `flutter test test/widget_test.dart` | Shared button, session card and English/Hindi localisation rendering. |
| Debug build | `flutter build apk --debug` | Android compilation and plugin integration. |
| Release build | `flutter build apk --release` | Release APK artefact. |

## Manual device test checklist

Device used: Infinix I2011, Android 13 (arm64-v8a), connected via ADB.

### Build and startup

- Install release APK with `adb install -r build/app/outputs/flutter-apk/app-release.apk`.
- Launch and confirm the Live Intro appears, initialises services and moves on without freezing; confirm "Enter now" works once initialisation completes.
- Confirm onboarding appears on first launch; complete or skip it; confirm Home appears.

### UI

- Check Home, Explore, Create, Saved, Profile tabs, bottom navigation, mini player spacing.
- Check Explore search, category chips, featured cards, empty state reset.
- Check Visualization stage, library cards, custom builder.
- Check Affirmations add/favourite, gratitude add/delete.
- Check Voice Library filters, preview, voice selection, TTS settings button.
- Check Script Studio cue chips, Build Timeline, Preview, Save Session, segment editor apply/delete, import error dialog.
- Check Profile language switch (Hindi/English), appearance toggle, privacy dialog, reminders toggle/time, audio sliders, history delete/clear, name edit.
- Check layout overflow in both languages and scrolling on every screen.
- Check Android "Remove animations" accessibility setting reduces decorative motion.

### Audio

- Start a session; verify narration, ambience and music play together.
- Adjust each of the three mixers; verify independent volume changes.
- Use play/pause, seek bar, ±15 s.
- Minimise to mini player, reopen, exit confirmation.
- Lock the device / turn the screen off and confirm playback continues and the foreground notification is present.
- Move the app to the background and confirm playback continues.
- Trigger an interruption (for example a phone call or another media app) and confirm pause/resume behaviour.
- Disconnect headphones while playing and confirm playback pauses.
- Switch language to Hindi and test a Hindi session when a Hindi TTS voice is installed (or confirm the graceful "Narration is not available" / English-voice behaviour).

### Persistence

- Change language, theme, name, voice, volumes, speed, goal.
- Add a personal affirmation, gratitude note, save a custom session, import a script (if a file is available on device).
- Force-stop and reopen the app; confirm everything is preserved.

### Offline

- Enable airplane mode, force-stop and reopen the app.
- Confirm intro, onboarding skip, all tabs, content, Script Studio parsing, local import, saved items, history, breathing, timer and visualization work.
- Confirm Android TTS local voices narrate offline and network-only voices are labelled "Needs network".

### Performance

- Observe startup to intro to home transition, navigation, player opening and scrolling smoothness.

## Actual results

Build tested: v1.0.0+1 release APK (71,310,189 bytes, signed with the local debug keystore) installed with `adb install -r` on an Infinix I2011 (Android 13, arm64-v8a) on 23 December 2026.

| Area | Result | Evidence |
|---|---|---|
| `flutter analyze` | Pass with info notices only (26 info-level notices, mostly Flutter 3.50 Material deprecation and dangling doc comments) | Tool output |
| `flutter test` | Pass (9 tests) | Tool output |
| `flutter build apk --debug` | Pass | APK built |
| `flutter build apk --release` | Pass (68.0 MB) | APK built |
| First launch, onboarding, Home | Verified | Screenshots on device |
| Session playback (timeline, caption changes, ambience and music tracks active, Android TTS engine bound) | Verified | Player screen, `dumpsys audio`, `dumpsys activity services` |
| Screen-off playback | Verified | Timeline advanced from 00:08 to 00:56 while the screen was off; foreground service stayed active |
| Background playback | Verified | Foreground service active with Home pressed; timeline advanced |
| Mini player, exit dialog, Keep listening | Verified | Screenshots on device |
| Explore, Visualization screen, Script Studio (Build Timeline, Save Session), Saved/Custom Sessions, Profile | Verified | Screenshots on device |
| Language switch EN/HI | Verified | Hindi UI rendered; Android TTS voice switched automatically (`af_kore` to `hf_alpha`) |
| Voice Library | Verified | Real Android TTS voices listed with "Offline ready" / "Needs network" labels |
| Appearance toggle (Midnight / Soft Dusk) | Verified | Toast and theme change |
| Daily reminder | Verified | Permission dialog shown, alarm scheduled for 21:30 (RTC_WAKEUP, `ScheduledNotificationReceiver`), alarm removed when turned off, no alarm scheduled after relaunch with reminders off |
| Breathing screen | Verified | Inhale/Exhale phase, cycle counter and countdown run |
| Affirmations screen | Verified | Rendered with built-in affirmations |
| Persistence | Verified | Profile name, language, custom session, last session and progress survived force-stop and relaunch |
| Offline (airplane mode) | Verified | Force-stop and relaunch in airplane mode loaded Home, library and session playback with local TTS |

### Not verified on device

- Audio by ear: narration voice quality, mix balance and per-track volume change on speakers/headphones. Only engine state (TTS engine bound, audio players in `state:started`, foreground service) was checked.
- Interruption handling (incoming call, another media app), headphone unplug, and notification action behaviour.
- Completing a full session to the end and checking history/stats totals.
- File import with a real TXT/MD/PDF/DOCX file from the system file picker.
- Hindi narration heard end to end (Hindi voice was selected, but speech was not listened to).
- Reminder firing at the scheduled time, and changing reminder time with the time picker.
- OS "Remove animations" accessibility setting behaviour.
- One transient Impeller text-rendering glitch was seen once after returning from the player to Home (greeting text overlapped); a fresh launch rendered correctly. The Impeller log showed `Could not find font in the atlas` during that frame window.
