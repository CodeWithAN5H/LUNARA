# LUNARA v1.0.0 — first public release

LUNARA is a free, offline-first meditation, visualization and manifestation app for Android. No account, no ads, no subscription, no cloud. All content and your saved items stay on your device.

## Install

1. Download `lunara-v1.0.0.apk` from the Assets section of this release.
2. On Android, allow installation from this source when prompted (Settings → Apps → Special access → Install unknown apps).
3. Open LUNARA, pick English or Hindi, and finish or skip onboarding.
4. For narration, enable a text-to-speech engine in Android Settings → Text-to-speech output. Install English or Hindi voice data there for offline narration.

- APK: `lunara-v1.0.0.apk` (68.0 MB, 71,310,189 bytes)
- Package: `com.lunara.lunara`, version 1.0.0 (build 1)
- Minimum Android: 7.0 (API 24)
- SHA-256: `b0fc77f62388e174afb81891b3afed563f43643aefd26ac221af1dcbadbb752c`
- Signing: local debug keystore (sideload build; not an app-store build)

## What is included

- Live Intro and 4-step onboarding with English/Hindi choice and goals.
- Home with mood check-in, recommended session, quick breath, continue listening, daily affirmation and your rhythm summary.
- Explore library: 16 built-in meditation and sleep sessions with bilingual scripts, plus custom sessions and search/categories.
- Visualization stage: 4 guided visualizations (future self, dream life, manifest, calm ocean) with a custom builder and Script Studio hand-off.
- Affirmations and gratitude journal with favourites and personal entries.
- Script Studio: offline script editor with cue chips (`[PAUSE]`, `[BREATHE]`, `[WAIT]`, `[REPEAT]`, `[SOUND]`, `[SPEED]`), live timeline, segment editor, preview, save to custom sessions, and local import of TXT, MD, PDF and DOCX.
- Player: narration, ambience and music mixed independently, speed and pitch, seek, ±15 s, save, captions, mini player, exit confirmation and foreground playback that keeps running with the screen off or in the background.
- Voice Library: discovers the voices of the Android TTS engine on the device, shows offline/network status, previews and selects voices, and opens Android TTS settings.
- Breathing and silent timer with gentle presets.
- Saved: meditations, affirmations, custom sessions, imported scripts and downloaded packs.
- Profile & settings: local profile name, stats, language, Midnight/Soft Dusk appearance, optional daily reminder with permission request, privacy dialog, audio mixers, narration speed/pitch, optional daily goal, listening history, about.
- 100% offline: no network permission is needed for any feature (INTERNET is declared only for future optional voice-pack downloads).

## Voice engine scope in V1

- Narration uses the device's Android Text-to-Speech engine. Offline availability depends on the voice data installed in Android TTS settings. Network-only voices are labelled "Needs network".
- Neural voice packs (for example Kokoro-82M) are not included in V1. `docs/VOICE_ENGINES.md` records the research and the interface for a future release.

## Verified on device

Installed and run on an Infinix I2011 (Android 13, arm64-v8a): launch, onboarding, Home, Explore, Visualization, Affirmations, Script Studio save, Saved, Profile, Voice Library, English/Hindi switch, playback with ambience/music and TTS engine bound, screen-off and background playback, breathing, daily reminder scheduling and cancel, persistence after force-stop, and offline (airplane mode) launch and playback. `flutter analyze` and 9 tests pass.

## Not verified yet

Audio quality by ear, call/media interruption and headphone-unplug behaviour, completing a full session to history/stats, file import with a real file, Hindi narration listening, reminder firing at the scheduled time, and the OS reduce-motion setting. See `docs/TESTING.md` for details.

## Known limitations

- Release APK is signed with the local debug keystore. It is fine for sideloading, not for Google Play.
- There is no in-app updater in V1.
- On one occasion a transient text-overlap glitch appeared on Home after leaving the player; a fresh launch rendered correctly.
- The app uses `package:flutter/material.dart`; Flutter 3.50 reports it as an info-level deprecation notice only.
