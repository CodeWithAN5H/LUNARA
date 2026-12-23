import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

import 'narration_provider.dart';

/// Android system Text-to-Speech provider. Discovers engines and voices that
/// are actually installed on the device and reports real offline capability.
class AndroidTtsProvider implements NarrationProvider {
  AndroidTtsProvider();

  final FlutterTts _tts = FlutterTts();

  bool _available = false;
  bool _initialized = false;
  bool _speaking = false;
  List<NarrationVoice> _voices = <NarrationVoice>[];
  NarrationVoice? _selected;
  List<String> _engines = <String>[];
  String _defaultEngine = '';
  bool _applySelectedBeforeNextSpeech = false;

  @override
  String get id => 'android_tts';

  @override
  String get label => 'Android System TTS';

  @override
  bool get isAvailable => _available;

  @override
  bool get isInitialized => _initialized;

  @override
  bool get isSpeaking => _speaking;

  @override
  List<NarrationVoice> get voices => List.unmodifiable(_voices);

  @override
  NarrationVoice? get selectedVoice => _selected;

  List<String> get engines => List.unmodifiable(_engines);

  String get defaultEngine => _defaultEngine;

  @override
  Future<void> initialize() async {
    if (_initialized) return;
    try {
      _tts.setStartHandler(() {
        _speaking = true;
      });
      _tts.setCompletionHandler(() {
        _speaking = false;
      });
      _tts.setCancelHandler(() {
        _speaking = false;
      });
      _tts.setErrorHandler((msg) {
        _speaking = false;
        debugPrint('TTS error: $msg');
      });
      try {
        await _tts.setVolume(1.0);
        await _tts.setPitch(1.0);
        await _tts.setSpeechRate(0.45);
      } catch (_) {}
      await refreshVoices();
      _available = _voices.isNotEmpty;
    } catch (e) {
      debugPrint('AndroidTtsProvider initialize failed: $e');
      _available = false;
    }
    _initialized = true;
  }

  @override
  Future<void> refreshVoices() async {
    final voices = <NarrationVoice>[];
    try {
      final rawEngines = await _tts.getEngines;
      if (rawEngines is List) {
        _engines = rawEngines.map((e) => e.toString()).toList();
      }
    } catch (_) {
      _engines = <String>[];
    }
    try {
      final rawDefault = await _tts.getDefaultEngine;
      _defaultEngine = rawDefault?.toString() ?? '';
    } catch (_) {
      _defaultEngine = '';
    }
    String engineName() {
      if (_defaultEngine.isNotEmpty) return _defaultEngine;
      if (_engines.isNotEmpty) return _engines.first;
      return 'Android TTS';
    }

    try {
      final rawVoices = await _tts.getVoices;
      if (rawVoices is List) {
        for (final item in rawVoices) {
          if (item is! Map) continue;
          final map = Map<String, dynamic>.from(item);
          final name = (map['name'] ?? '').toString();
          final locale = (map['locale'] ?? '').toString().replaceAll('_', '-');
          if (name.isEmpty || locale.isEmpty) continue;
          final lang = _languageFor(locale);
          if (lang == VoiceLanguage.other) continue; // V1 focuses on English + Hindi
          final networkRequired = (map['network_required'] ?? '1').toString() == '1';
          voices.add(NarrationVoice(
            id: '${engineName()}::$name|$locale',
            rawName: name,
            name: name,
            locale: locale,
            engine: engineName(),
            language: lang,
            isOffline: !networkRequired,
            quality: (map['quality'] ?? '').toString(),
            latency: (map['latency'] ?? '').toString(),
          ));
        }
      }
    } catch (e) {
      debugPrint('TTS getVoices failed: $e');
    }

    // Fallback: use available languages with the system default voice.
    if (voices.isEmpty) {
      try {
        final rawLanguages = await _tts.getLanguages;
        if (rawLanguages is List) {
          final seen = <String>{};
          for (final raw in rawLanguages) {
            final locale = raw.toString().replaceAll('_', '-');
            final lang = _languageFor(locale);
            if (lang == VoiceLanguage.other) continue;
            final prefix = lang == VoiceLanguage.hindi ? 'hi' : 'en';
            if (!seen.add(prefix)) continue;
            voices.add(NarrationVoice(
              id: 'default::$locale',
              rawName: '',
              name: 'System default ($locale)',
              locale: locale,
              engine: engineName(),
              language: lang,
              isOffline: false, // Unknown: never advertise as offline unless verified.
            ));
          }
        }
      } catch (_) {}
    }

    _voices = voices;
    // Keep a valid selection.
    if (_selected != null) {
      final match = _voices.where((v) => v.id == _selected!.id).toList();
      _selected = match.isEmpty ? null : match.first;
    }
    _selected ??= _pickDefaultVoice('en');
  }

  VoiceLanguage _languageFor(String locale) {
    final l = locale.toLowerCase();
    if (l.startsWith('hi')) return VoiceLanguage.hindi;
    if (l.startsWith('en')) return VoiceLanguage.english;
    return VoiceLanguage.other;
  }

  NarrationVoice? _pickDefaultVoice(String languageCode) {
    if (_voices.isEmpty) return null;
    final wanted = languageCode == 'hi' ? VoiceLanguage.hindi : VoiceLanguage.english;
    final candidates = _voices.where((v) => v.language == wanted).toList();
    if (candidates.isEmpty) return _voices.first;
    // Prefer offline local voices reported by the engine.
    final offline = candidates.where((v) => v.isOffline).toList();
    final pool = offline.isNotEmpty ? offline : candidates;
    return pool.first;
  }

  @override
  Future<bool> selectVoice(NarrationVoice voice) async {
    final match = _voices.where((v) => v.id == voice.id).toList();
    if (match.isEmpty) return false;
    _selected = match.first;
    _applySelectedBeforeNextSpeech = true;
    return true;
  }

  @override
  Future<bool> selectVoiceById(String id) async {
    if (id.isEmpty) return false;
    final match = _voices.where((v) => v.id == id).toList();
    if (match.isEmpty) {
      // Selection may come from another provider; select the best voice for the locale.
      if (id.startsWith('default::')) {
        final locale = id.substring('default::'.length);
        final lang = _languageFor(locale);
        final voice = _voices.where((v) => v.language == lang).firstOrNull;
        if (voice != null) {
          _selected = voice;
          _applySelectedBeforeNextSpeech = true;
          return true;
        }
      }
      return false;
    }
    _selected = match.first;
    _applySelectedBeforeNextSpeech = true;
    return true;
  }

  /// Chooses the best available voice for the UI language.
  Future<void> ensureDefaultForLanguage(String languageCode) async {
    if (_selected != null) {
      final wanted = languageCode == 'hi' ? VoiceLanguage.hindi : VoiceLanguage.english;
      if (_selected!.language == wanted) return;
    }
    final voice = _pickDefaultVoice(languageCode);
    if (voice != null) {
      _selected = voice;
      _applySelectedBeforeNextSpeech = true;
    }
  }

  Future<void> _applyVoice(NarrationVoice voice) async {
    try {
      if (voice.rawName.isNotEmpty) {
        await _tts.setVoice({'name': voice.rawName, 'locale': voice.locale});
      }
      await _tts.setLanguage(voice.locale);
    } catch (e) {
      debugPrint('TTS setVoice failed: $e');
    }
  }

  Future<void> _applySelectedVoiceIfNeeded() async {
    if (_applySelectedBeforeNextSpeech && _selected != null) {
      await _applyVoice(_selected!);
      _applySelectedBeforeNextSpeech = false;
    } else if (_selected != null && _selected!.rawName.isEmpty) {
      await _applyVoice(_selected!);
    }
  }

  @override
  Future<void> speak(String text, {double speed = 0.9, double pitch = 1.0, double volume = 0.8}) async {
    if (!_available || text.trim().isEmpty) return;
    try {
      await _applySelectedVoiceIfNeeded();
      // flutter_tts maps 0.5 to Android normal speed (1.0x).
      final rate = (0.5 * speed.clamp(0.4, 1.6)).clamp(0.2, 0.9);
      await _tts.setSpeechRate(rate);
      await _tts.setPitch(pitch.clamp(0.5, 2.0));
      await _tts.setVolume(volume.clamp(0.0, 1.0));
      await _tts.stop();
      await _tts.speak(text);
      _speaking = true;
    } catch (e) {
      debugPrint('TTS speak failed: $e');
      _speaking = false;
    }
  }

  @override
  Future<void> stop() async {
    try {
      await _tts.stop();
    } catch (_) {}
    _speaking = false;
  }

  @override
  Future<void> pause() async {
    try {
      await _tts.pause();
    } catch (_) {}
    _speaking = false;
  }

  @override
  Future<void> preview(NarrationVoice voice, String sampleText, {double speed = 0.9, double pitch = 1.0}) async {
    if (!_available) return;
    try {
      await _applyVoice(voice);
      final rate = (0.5 * speed.clamp(0.4, 1.6)).clamp(0.2, 0.9);
      await _tts.setSpeechRate(rate);
      await _tts.setPitch(pitch.clamp(0.5, 2.0));
      await _tts.setVolume(1.0);
      await _tts.stop();
      await _tts.speak(sampleText);
      _speaking = true;
    } catch (e) {
      debugPrint('TTS preview failed: $e');
    }
    // Restore the selected voice on the next session speech.
    _applySelectedBeforeNextSpeech = true;
  }

  @override
  Future<void> dispose() async {
    try {
      await _tts.stop();
    } catch (_) {}
  }
}
