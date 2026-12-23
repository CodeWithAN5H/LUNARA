# LUNARA Voice Engines

## V1 implementation

### Android System TTS (bundled provider)

- Implemented by `AndroidTtsProvider` (`lib/services/narration/android_tts_provider.dart`) using `flutter_tts`.
- On startup it queries the installed engine(s), default engine, all voices and available languages.
- Voice metadata comes from the engine itself: name, locale, quality, latency and `network_required`.
- **Offline status is real:** a voice is marked "Offline Ready" only when the engine reports `network_required = "0"`. Network voices are marked "Needs network". Voices that fall back to a system default are never marked offline unless verified.
- English (`en`) and Hindi (`hi`) voices are listed; other languages are filtered out in V1.
- Supports voice selection, real voice preview, speed mapping (flutter_tts 0.5 ≈ Android normal speed), pitch and volume.
- Handles a missing engine gracefully with a clear message and a button that opens Android TTS settings.
- Offline caveat: Android does not guarantee that an offline voice is installed. Users can install voice data through Android Settings → Text-to-speech output. LUNARA explains this in the Voice Library.

### Replaceable provider architecture

`lib/services/narration/narration_provider.dart` defines `NarrationProvider`, `NarrationVoice`, `VoicePackProvider` and `VoicePackInfo`. The player and UI depend only on `NarrationProvider`. A future `KokoroProvider`, `SherpaOnnxProvider` or `RHVoiceProvider` can implement the same interface and be selected in `narrationProvider` without changing the audio engine or screens.

`UnavailableNeuralVoicePacks` lists candidate downloadable packs in the Voice Library as **"Not included in V1"** and reports `isPackInstalled == false`, so nothing is falsely advertised as downloaded or offline.

## Research findings for additional providers (2026)

| Provider | Licence | Languages | Size / runtime | V1 decision |
|---|---|---|---|---|
| **Kokoro-82M** | Upstream weights Apache-2.0; Google LiteRT/MediaPipe all-in-one bundle states Apache-2.0 for weights, front-ends and runtime. | English and Hindi voices included in the LiteRT package. | About 295 MB all-in-one bundle. Runs on Android via LiteRT/MediaPipe TTS (GPU recommended, CPU variant available). Needs native Kotlin + platform channel work; no official Flutter plugin found. | **Not bundled.** Legally the most promising option for free offline English and Hindi neural voices, but large download, native integration and device performance testing are needed. Architecture ready. |
| **Piper TTS** | Piper `piper1-gpl` engine is GPL-3.0-or-later. Voice weights are licensed separately from datasets; Piper's licensing guide warns dataset licences do not automatically grant weight rights. Hindi voice Pratham model card lists CC BY-NC-SA 4.0 dataset terms. | English, Hindi (e.g. Pratham, ~63.5 MB ONNX). | Works offline with a local model. Sherpa-ONNX provides Android builds and a Flutter TTS example; INT8 archives around 20 MB. | **Not bundled.** Clear GPL engine obligation and uncertain/non-commercial Hindi voice terms. Each voice needs individual licence review before shipping. |
| **Sherpa-ONNX** | Runtime is Apache-2.0. Each model/voice keeps its own licence (some Piper-derived Hindi voices share the Piper licensing concerns). | Catalogue includes English and Hindi models. | Official `sherpa-onnx` Flutter package supports Android TTS with local model assets. | **Not bundled in V1.** The most practical future integration path technically, but model licences must be verified individually. Architecture ready. |
| **RHVoice** | Core LGPL-2.1-or-later, combined build GPL-3.0-or-later due to MAGE. Some voices have extra restrictions (RHVoice Lab voices CC BY-NC-ND 4.0). | English supported; **Hindi not on the official language list.** | Android app downloads voice data separately. No official Flutter embedding package found. | **Not bundled.** GPL obligations, per-voice restrictions and no Hindi support. |

### Summary

- **Supported in V1:** Android System TTS — English and Hindi when device voices are installed (offline when local voice data is installed).
- **Most practical future English/Hindi neural option:** Kokoro-82M via LiteRT/MediaPipe (Apache-2.0 bundle, ~295 MB optional download, requires native integration and device testing).
- **Most practical future Flutter integration route:** `sherpa_onnx` package with individually verified model licences.
- **Not integrated and why:** Kokoro (size/native integration not completed in V1), Piper and Sherpa-ONNX voice models (model-specific licence verification), RHVoice (GPL build, voice restrictions, no Hindi).

## How a new provider should be added

1. Implement `NarrationProvider` (discover voices, report real offline status, speak/stop/pause/preview).
2. Implement `VoicePackProvider` if the engine needs optional model downloads (size, licence, integrity check, storage location under app support directory, delete support).
3. Register it in `lib/state/providers.dart` and surface it through the existing Voice Library UI.
4. Never mark a voice offline unless synthesis has been verified with the network disabled.
