import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';

import '../../data/content/content_library.dart';

/// Three-layer audio engine. Voice narration is handled by a NarrationProvider;
/// this class owns the independent ambience and background music layers.
class AudioEngine {
  AudioEngine();

  final AudioPlayer _ambience = AudioPlayer(handleInterruptions: false, handleAudioSessionActivation: false);
  final AudioPlayer _music = AudioPlayer(handleInterruptions: false, handleAudioSessionActivation: false);

  String _ambienceAsset = '';
  String _musicAsset = '';
  double _ambienceVolume = 0.55;
  double _musicVolume = 0.35;
  bool _isPlaying = false;
  bool _initialized = false;
  Timer? _ambienceFade;
  Timer? _musicFade;

  double get ambienceVolume => _ambienceVolume;
  double get musicVolume => _musicVolume;
  String get ambienceAsset => _ambienceAsset;
  String get musicAsset => _musicAsset;
  bool get isPlaying => _isPlaying;

  Future<void> initialize() async {
    if (_initialized) return;
    try {
      await _ambience.setLoopMode(LoopMode.one);
      await _music.setLoopMode(LoopMode.one);
      _initialized = true;
    } catch (e) {
      debugPrint('AudioEngine initialize: $e');
    }
  }

  Future<void> configure({
    required String ambienceAsset,
    required String musicAsset,
    required double ambienceVolume,
    required double musicVolume,
  }) async {
    _ambienceVolume = ambienceVolume.clamp(0.0, 1.0);
    _musicVolume = musicVolume.clamp(0.0, 1.0);
    await setAmbienceAsset(ambienceAsset);
    await setMusicAsset(musicAsset);
    try {
      await _ambience.setVolume(_ambienceVolume);
      await _music.setVolume(_musicVolume);
    } catch (_) {}
  }

  Future<void> setAmbienceAsset(String asset) async {
    if (asset == _ambienceAsset) return;
    _ambienceAsset = asset;
    _ambienceFade?.cancel();
    try {
      if (asset.isEmpty) {
        await _ambience.stop();
      } else {
        await _ambience.setAsset(asset);
        await _ambience.setLoopMode(LoopMode.one);
        await _ambience.setVolume(_isPlaying ? _ambienceVolume : 0);
        if (_isPlaying && _ambienceVolume > 0) {
          _ambience.play();
          _fade(_ambience, to: _ambienceVolume, isAmbience: true);
        }
      }
    } catch (e) {
      debugPrint('AudioEngine setAmbienceAsset($asset): $e');
    }
  }

  Future<void> setMusicAsset(String asset) async {
    if (asset == _musicAsset) return;
    _musicAsset = asset;
    _musicFade?.cancel();
    try {
      if (asset.isEmpty) {
        await _music.stop();
      } else {
        await _music.setAsset(asset);
        await _music.setLoopMode(LoopMode.one);
        await _music.setVolume(_isPlaying ? _musicVolume : 0);
        if (_isPlaying && _musicVolume > 0) {
          _music.play();
          _fade(_music, to: _musicVolume, isAmbience: false);
        }
      }
    } catch (e) {
      debugPrint('AudioEngine setMusicAsset($asset): $e');
    }
  }

  /// Switches ambience from a script `[SOUND: name]` cue.
  Future<void> applySoundCue(String value) async {
    final v = value.trim().toLowerCase();
    String asset;
    if (v.isEmpty || v == 'none' || v == 'off' || v == 'silence') {
      asset = '';
    } else if (v.contains('rain')) {
      asset = ContentLibrary.ambRain;
    } else if (v.contains('ocean') || v.contains('sea') || v.contains('wave')) {
      asset = ContentLibrary.ambOcean;
    } else if (v.contains('forest') || v.contains('wind') || v.contains('night') || v.contains('cricket')) {
      asset = ContentLibrary.ambForest;
    } else {
      // Unknown cue: keep the current ambience.
      return;
    }
    await setAmbienceAsset(asset);
  }

  Future<void> play() async {
    _isPlaying = true;
    try {
      if (_ambienceAsset.isNotEmpty && _ambienceVolume > 0) {
        await _ambience.setVolume(0);
        _ambience.play();
        _fade(_ambience, to: _ambienceVolume, isAmbience: true);
      }
      if (_musicAsset.isNotEmpty && _musicVolume > 0) {
        await _music.setVolume(0);
        _music.play();
        _fade(_music, to: _musicVolume, isAmbience: false);
      }
    } catch (e) {
      debugPrint('AudioEngine play: $e');
    }
  }

  Future<void> pause() async {
    _isPlaying = false;
    _ambienceFade?.cancel();
    _musicFade?.cancel();
    try {
      await _fadeOutAndPause();
    } catch (e) {
      debugPrint('AudioEngine pause: $e');
    }
  }

  Future<void> _fadeOutAndPause() async {
    // Fade out briefly, then pause both layers.
    final steps = 4;
    for (int i = 0; i < steps; i++) {
      final t = 1 - (i + 1) / steps;
      try {
        if (_ambience.playing) await _ambience.setVolume((_ambienceVolume * t).clamp(0.0, 1.0));
        if (_music.playing) await _music.setVolume((_musicVolume * t).clamp(0.0, 1.0));
      } catch (_) {}
      await Future.delayed(const Duration(milliseconds: 55));
    }
    try {
      await _ambience.pause();
      await _music.pause();
    } catch (_) {}
  }

  Future<void> stop() async {
    _isPlaying = false;
    _ambienceFade?.cancel();
    _musicFade?.cancel();
    try {
      await _ambience.stop();
      await _music.stop();
    } catch (e) {
      debugPrint('AudioEngine stop: $e');
    }
  }

  Future<void> setAmbienceVolume(double volume) async {
    _ambienceVolume = volume.clamp(0.0, 1.0);
    try {
      await _ambience.setVolume(_ambienceVolume);
      if (_isPlaying && _ambienceVolume > 0 && _ambienceAsset.isNotEmpty && !_ambience.playing) {
        await _ambience.setAsset(_ambienceAsset);
        await _ambience.play();
      }
    } catch (_) {}
  }

  Future<void> setMusicVolume(double volume) async {
    _musicVolume = volume.clamp(0.0, 1.0);
    try {
      await _music.setVolume(_musicVolume);
      if (_isPlaying && _musicVolume > 0 && _musicAsset.isNotEmpty && !_music.playing) {
        await _music.setAsset(_musicAsset);
        await _music.play();
      }
    } catch (_) {}
  }

  void _fade(AudioPlayer player, {required double to, required bool isAmbience}) {
    Timer? timer = Timer(Duration.zero, () {});
    int step = 0;
    const totalSteps = 6;
    final from = 0.0;
    timer.cancel();
    timer = Timer.periodic(const Duration(milliseconds: 100), (t) async {
      step++;
      final v = from + (to - from) * (step / totalSteps);
      try {
        if (player.playing) await player.setVolume(v.clamp(0.0, 1.0));
      } catch (_) {}
      if (step >= totalSteps) t.cancel();
    });
    if (isAmbience) {
      _ambienceFade = timer;
    } else {
      _musicFade = timer;
    }
  }

  Future<void> dispose() async {
    _ambienceFade?.cancel();
    _musicFade?.cancel();
    try {
      await _ambience.dispose();
      await _music.dispose();
    } catch (_) {}
  }
}
