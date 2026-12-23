# LUNARA Development Guide

## Setup (Windows 11)

Prerequisites:

- Flutter 3.50.x stable with Dart 3.14 (the project uses SDK `^3.14.0`).
- Android SDK platform 37 (the `flutter_local_notifications` 23.x plugin requires `compileSdk = 37`; older platforms are backward compatible). Platform 36 is also installed here and is used by the Flutter tool for the default check. A connected Android device or emulator with USB debugging.
- JDK 17 or newer.

```bash
git clone https://github.com/CodeWithAN5H/LUNARA.git
cd LUNARA
flutter pub get
flutter gen-l10n
```

`gen-l10n` writes generated localizations to `lib/l10n/generated/`. The ARB files are `lib/l10n/app_en.arb` and `lib/l10n/app_hi.arb`.

## Running

```bash
flutter devices
flutter run -d <device-id>
```

The debug build uses the application id `com.lunara.lunara`, label `LUNARA`.

## Project conventions

- UI strings must go through `AppLocalizations`; add every new key to both ARB files.
- Content (sessions, affirmations, visualizations) belongs in `lib/data/content/content_library.dart`, not in widgets.
- Use `context.palette`, `LunaraSpace`, `LunaraText` and the shared widgets in `lib/core/widgets/lunara_widgets.dart` for visual consistency.
- Keep services behind interfaces (for example `NarrationProvider`, `VoicePackProvider`).
- Dispose controllers, timers and streams.
- Reduce motion: check `context.reduceMotion` before starting decorative continuous animations.

## Adding a screen

1. Create the screen under `lib/screens/<feature>/`.
2. Add a route in `lib/core/router/app_router.dart` (use `_calmPage` for standard transitions, or custom slide-up for immersive screens).
3. Add ARB strings in English and Hindi, then run `flutter gen-l10n`.

## Adding content

Add a `ContentSession` (or `VisualizationItem` / `AffirmationItem`) entry to `ContentLibrary` with English and Hindi text. Sessions rebuild their timeline automatically from the narration lines with `[PAUSE: 7s]` between lines.

## Changing the database

Increase `_version` in `lib/data/db/app_database.dart`, add new tables/columns in `_onCreate` and migrate non-destructively in `_onUpgrade`.

## Native Android code

- `MainActivity.kt` registers the `lunara/playback_service` MethodChannel (`start`, `stop`, `openTtsSettings`).
- `PlaybackService.kt` is a foreground media playback service with a low-importance notification channel.
- Manifest permissions: INTERNET (optional voice-pack downloads in future), POST_NOTIFICATIONS, FOREGROUND_SERVICE, FOREGROUND_SERVICE_MEDIA_PLAYBACK, WAKE_LOCK, RECEIVE_BOOT_COMPLETED.
- The manifest declares a `TTS_SERVICE` query for Android 11+ engine discovery.

## Assets

- UI assets were copied from the approved prototype (`LUNARA_UI/assets/...`) into `assets/ui/...`. The prototype folder is kept unchanged as reference.
- Fonts in `assets/fonts/` are OFL fonts downloaded from Google Fonts.
- Audio loops in `assets/audio/` are generated with `py -3 tools/gen_audio.py`.
- Launcher icons are generated with `powershell -File tools/make_icons.ps1` from `lunara-app-icon.png`.
- App icon and intro/player logo use the approved LUNARA crescent mark. No new logo was created.

## Testing and checks

```bash
flutter analyze
flutter test
flutter build apk --release
```

See [TESTING.md](TESTING.md) and [RELEASES.md](RELEASES.md).

## Common issues

- **No narration:** install or enable a text-to-speech engine and language data in Android Settings → Text-to-speech output. The Voice Library has a button to open that screen.
- **No offline English/Hindi voice:** the Voice Library shows "Needs network" for voices that require connectivity; install local voice data in Android TTS settings.
- **First Gradle build is slow:** it downloads Gradle and Android dependencies.
- **Android SDK 37 requirement:** `android/app/build.gradle.kts` sets `compileSdk = 37` and enables core library desugaring (`desugar_jdk_libs:2.1.4`), which `flutter_local_notifications` 23.2.0 needs.
- **Kotlin `Could not close incremental caches` on Windows:** `android/gradle.properties` sets `kotlin.incremental=false`. This works around the Kotlin 2.4 / Gradle 9 incremental cache error on this machine. Do not run two Flutter/Gradle builds at the same time.
- **Material import deprecation info:** Flutter 3.50 recommends `material_ui`; the project still uses `package:flutter/material.dart`, which works and is only reported as an info-level lint.
