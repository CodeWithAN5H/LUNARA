/// Replaceable narration provider abstraction. The UI and audio engine depend
/// only on this interface, never on a specific TTS engine.
library;

enum VoiceLanguage { english, hindi, other }

class NarrationVoice {
  const NarrationVoice({
    required this.id,
    required this.name,
    required this.locale,
    required this.engine,
    required this.language,
    required this.isOffline,
    this.rawName = '',
    this.quality = '',
    this.latency = '',
    this.providerId = 'android_tts',
  });

  final String id;
  final String rawName;
  final String name;
  final String locale;
  final String engine;
  final VoiceLanguage language;
  final bool isOffline;
  final String quality;
  final String latency;
  final String providerId;

  String get languageCode => switch (language) {
        VoiceLanguage.english => 'en',
        VoiceLanguage.hindi => 'hi',
        VoiceLanguage.other => 'other',
      };

  String get providerLabel => providerId == 'android_tts' ? 'Android System TTS' : providerId;
}

abstract class NarrationProvider {
  String get id;
  String get label;

  bool get isAvailable;
  bool get isInitialized;
  bool get isSpeaking;

  List<NarrationVoice> get voices;
  NarrationVoice? get selectedVoice;

  Future<void> initialize();
  Future<void> refreshVoices();
  Future<bool> selectVoice(NarrationVoice voice);
  Future<bool> selectVoiceById(String id);
  Future<void> speak(String text, {double speed, double pitch, double volume});
  Future<void> stop();
  Future<void> pause();
  Future<void> preview(NarrationVoice voice, String sampleText, {double speed, double pitch});
  Future<void> dispose();
}

/// Metadata for a downloadable neural voice pack. The architecture is ready for
/// additional providers (Kokoro, Piper/Sherpa-ONNX, RHVoice) in later versions.
class VoicePackInfo {
  const VoicePackInfo({
    required this.id,
    required this.name,
    required this.provider,
    required this.languages,
    required this.licence,
    required this.sizeLabel,
    required this.status,
    required this.note,
  });

  final String id;
  final String name;
  final String provider;
  final List<String> languages;
  final String licence;
  final String sizeLabel;

  /// `unavailable` packs are never shown as installed or downloaded.
  final String status;
  final String note;
}

/// Provider contract for future downloadable voice packs. Implementations must
/// verify licence, integrity and offline operation before advertising a pack.
abstract class VoicePackProvider {
  String get providerId;
  Future<List<VoicePackInfo>> listPacks();
  Future<bool> isPackInstalled(String packId);
  Future<bool> downloadPack(String packId, {void Function(double progress)? onProgress});
  Future<void> deletePack(String packId);
}

/// V1 lists candidate neural engines honestly: none are bundled or installed.
class UnavailableNeuralVoicePacks implements VoicePackProvider {
  const UnavailableNeuralVoicePacks();

  @override
  String get providerId => 'neural_packs';

  @override
  Future<List<VoicePackInfo>> listPacks() async => const [
        VoicePackInfo(
          id: 'kokoro-82m',
          name: 'Kokoro-82M',
          provider: 'LiteRT / MediaPipe',
          languages: ['English', 'Hindi'],
          licence: 'Apache-2.0 (bundle)',
          sizeLabel: '~295 MB',
          status: 'unavailable',
          note: 'Not bundled in V1. Needs a native LiteRT/MediaPipe integration.',
        ),
        VoicePackInfo(
          id: 'sherpa-piper-en',
          name: 'Piper / Sherpa-ONNX voice',
          provider: 'Sherpa-ONNX',
          languages: ['English'],
          licence: 'Runtime Apache-2.0; voice licence varies',
          sizeLabel: '~20–64 MB',
          status: 'unavailable',
          note: 'Not bundled in V1. Each voice model needs its own licence check.',
        ),
        VoicePackInfo(
          id: 'rhvoice-en',
          name: 'RHVoice',
          provider: 'RHVoice',
          languages: ['English'],
          licence: 'GPL-3.0-or-later (build)',
          sizeLabel: 'Varies',
          status: 'unavailable',
          note: 'Not bundled in V1. Hindi is not officially supported by RHVoice.',
        ),
      ];

  @override
  Future<bool> isPackInstalled(String packId) async => false;

  @override
  Future<bool> downloadPack(String packId, {void Function(double progress)? onProgress}) async => false;

  @override
  Future<void> deletePack(String packId) async {}
}
