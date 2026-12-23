import 'dart:async';
import 'dart:math' as math;

import 'package:audio_session/audio_session.dart';
import 'package:flutter/foundation.dart';

import '../../data/models/models.dart';
import '../../data/repositories/lunara_repository.dart';
import '../narration/narration_provider.dart';
import '../platform/playback_service_bridge.dart';
import '../script/script_parser.dart';
import 'audio_engine.dart';

/// Owns the current meditation session: timeline, three audio layers, caption,
/// timer/seek logic, history recording and background playback service.
class SessionPlayerController extends ChangeNotifier {
  SessionPlayerController({
    required this.repository,
    required this.tts,
    required this.audio,
    required this.bridge,
  });

  final LunaraRepository repository;
  final NarrationProvider tts;
  final AudioEngine audio;
  final PlaybackServiceBridge bridge;

  PlaybackRequest? _request;
  List<TimelineSegment> _segments = <TimelineSegment>[];
  double _totalSeconds = 0;
  double _position = 0;
  bool _isPlaying = false;
  bool _isPreparing = false;
  bool _quietMode = true;
  bool _completed = false;
  bool _recorded = false;
  bool _pausedByInterruption = false;

  double _voiceVolume = 0.8;
  double _baseSpeed = 0.9;
  double _currentSpeed = 0.9;
  double _ambienceVolume = 0.55;
  double _musicVolume = 0.35;

  int _cursor = -1;
  int _spokenIndex = -1;
  String _caption = '';
  Timer? _ticker;
  DateTime _lastTick = DateTime.now();
  StreamSubscription<AudioInterruptionEvent>? _interruptionSub;
  StreamSubscription<void>? _noisySub;
  bool _sessionConfigured = false;

  PlaybackRequest? get request => _request;
  List<TimelineSegment> get segments => List.unmodifiable(_segments);
  double get totalSeconds => _totalSeconds;
  double get positionSeconds => _position;
  double get progress => _totalSeconds <= 0 ? 0 : (_position / _totalSeconds).clamp(0.0, 1.0);
  bool get isPlaying => _isPlaying;
  bool get isPreparing => _isPreparing;
  bool get hasSession => _request != null;
  bool get isCompleted => _completed;
  bool get quietMode => _quietMode;
  String get caption => _caption;
  double get speed => _currentSpeed;
  double get voiceVolume => _voiceVolume;
  double get ambienceVolume => _ambienceVolume;
  double get musicVolume => _musicVolume;
  bool get narrationAvailable => tts.isAvailable;
  int get currentSegmentIndex => _cursor;

  String get elapsedLabel => ScriptParser.formatTime(_position);
  String get remainingLabel => ScriptParser.formatTime(math.max(0, _totalSeconds - _position));
  String get totalLabel => ScriptParser.formatTime(_totalSeconds);

  Future<void> initialize() async {
    _voiceVolume = repository.voiceVolume;
    _ambienceVolume = repository.ambienceVolume;
    _musicVolume = repository.musicVolume;
    await _configureSystemAudio();
  }

  Future<void> _configureSystemAudio() async {
    if (_sessionConfigured) return;
    _sessionConfigured = true;
    try {
      final session = await AudioSession.instance;
      await session.configure(const AudioSessionConfiguration.music());
      _interruptionSub = session.interruptionEventStream.listen((event) {
        if (event.begin) {
          if (_isPlaying) {
            _pausedByInterruption = true;
            pause();
          }
        } else if (_pausedByInterruption) {
          _pausedByInterruption = false;
          play();
        }
      });
      _noisySub = session.becomingNoisyEventStream.listen((_) {
        if (_isPlaying) pause();
      });
    } catch (e) {
      debugPrint('Audio session configuration failed: $e');
    }
  }

  Future<void> _setSessionActive(bool active) async {
    try {
      final session = await AudioSession.instance;
      await session.setActive(active);
    } catch (_) {}
  }

  Future<void> openSession(PlaybackRequest request, {bool autoPlay = true}) async {
    await _teardown(recordPartial: true);
    _request = request;
    _segments = ScriptParser.parse(request.script, defaultSpeed: request.voiceSpeed);
    final timeline = ScriptParser.build(_segments);
    final requested = request.totalSeconds > 0 ? request.totalSeconds.toDouble() : 0.0;
    _totalSeconds = math.max(timeline.totalDurationSeconds, requested);
    if (_totalSeconds < 10) _totalSeconds = 10;
    _position = 0;
    _cursor = -1;
    _spokenIndex = -1;
    _caption = '';
    _completed = false;
    _recorded = false;
    _baseSpeed = request.voiceSpeed;
    _currentSpeed = request.voiceSpeed;
    _voiceVolume = repository.voiceVolume;
    _ambienceVolume = repository.ambienceVolume;
    _musicVolume = repository.musicVolume;
    _isPreparing = true;
    notifyListeners();

    try {
      if (request.voiceId != null && request.voiceId!.isNotEmpty) {
        await tts.selectVoiceById(request.voiceId!);
      }
      await audio.initialize();
      await audio.configure(
        ambienceAsset: request.ambienceAsset,
        musicAsset: request.musicAsset,
        ambienceVolume: _ambienceVolume,
        musicVolume: _musicVolume,
      );
      await repository.setLastSession(request.id);
    } catch (e) {
      debugPrint('openSession preparation failed: $e');
    }

    _isPreparing = false;
    if (autoPlay) {
      await play();
    } else {
      notifyListeners();
    }
  }

  Future<void> play() async {
    final request = _request;
    if (request == null) return;
    if (_completed || _position >= _totalSeconds - 0.05) {
      _position = 0;
      _completed = false;
      _recorded = false;
      _cursor = -1;
      _spokenIndex = -1;
    }
    _isPlaying = true;
    _lastTick = DateTime.now();
    await _setSessionActive(true);
    await audio.play();
    await bridge.start(title: request.title, subtitle: request.category);
    _startTicker();
    await tts.stop();
    _spokenIndex = -1;
    _syncSegment();
    notifyListeners();
  }

  Future<void> pause() async {
    if (!_isPlaying) return;
    _isPlaying = false;
    _ticker?.cancel();
    _ticker = null;
    await tts.stop();
    _spokenIndex = -1;
    await audio.pause();
    await bridge.stop();
    await _setSessionActive(false);
    notifyListeners();
  }

  Future<void> toggle() async {
    if (_isPlaying) {
      await pause();
    } else {
      await play();
    }
  }

  Future<void> seekSeconds(double seconds) async {
    if (_request == null) return;
    _position = seconds.clamp(0.0, _totalSeconds);
    _completed = false;
    _spokenIndex = -1;
    _cursor = -1;
    await tts.stop();
    if (_position >= _totalSeconds) {
      await _finish();
      return;
    }
    if (_isPlaying) {
      _syncSegment();
    }
    notifyListeners();
  }

  Future<void> skipSeconds(double delta) => seekSeconds(_position + delta);

  Future<void> toggleQuietMode() async {
    _quietMode = !_quietMode;
    notifyListeners();
  }

  Future<void> setVoiceVolume(double value) async {
    _voiceVolume = value.clamp(0.0, 1.0);
    await repository.setVoiceVolume(_voiceVolume);
    notifyListeners();
  }

  Future<void> setAmbienceVolume(double value) async {
    _ambienceVolume = value.clamp(0.0, 1.0);
    await audio.setAmbienceVolume(_ambienceVolume);
    await repository.setAmbienceVolume(_ambienceVolume);
    notifyListeners();
  }

  Future<void> setMusicVolume(double value) async {
    _musicVolume = value.clamp(0.0, 1.0);
    await audio.setMusicVolume(_musicVolume);
    await repository.setMusicVolume(_musicVolume);
    notifyListeners();
  }

  Future<void> setNarrationSpeed(double value) async {
    _baseSpeed = value.clamp(0.5, 1.4);
    _currentSpeed = _baseSpeed;
    await repository.setNarrationSpeed(_baseSpeed);
    notifyListeners();
  }

  void _startTicker() {
    _ticker?.cancel();
    _lastTick = DateTime.now();
    _ticker = Timer.periodic(const Duration(milliseconds: 200), _onTick);
  }

  void _onTick(Timer timer) {
    if (!_isPlaying || _request == null) return;
    final now = DateTime.now();
    final delta = now.difference(_lastTick).inMilliseconds / 1000.0;
    _lastTick = now;
    _position += delta.clamp(0.0, 1.0);
    if (_position >= _totalSeconds) {
      _position = _totalSeconds;
      _finish();
      return;
    }
    _syncSegment();
    notifyListeners();
  }

  int _segmentIndexAt(double pos) {
    if (_segments.isEmpty) return -1;
    double start = 0;
    for (int i = 0; i < _segments.length; i++) {
      final end = start + _segments[i].duration;
      if (pos < end || i == _segments.length - 1) return i;
      start = end;
    }
    return _segments.length - 1;
  }

  void _syncSegment() {
    if (_segments.isEmpty) return;
    final current = _segmentIndexAt(_position);
    if (current < 0) return;
    if (_cursor > current) _cursor = current - 1;
    for (int i = _cursor + 1; i <= current; i++) {
      _applyCue(_segments[i], entering: i == current);
    }
    _cursor = current;
    final seg = _segments[current];
    if (seg.isNarration && _spokenIndex != current) {
      _spokenIndex = current;
      _caption = seg.text;
      _speak(seg);
    }
  }

  void _applyCue(TimelineSegment seg, {required bool entering}) {
    switch (seg.type) {
      case SegmentType.sound:
        audio.applySoundCue(seg.value);
      case SegmentType.speed:
        _currentSpeed = seg.speed;
      case SegmentType.narration:
        break;
      case SegmentType.pause:
      case SegmentType.wait:
      case SegmentType.breathe:
      case SegmentType.repeat:
        break;
    }
  }

  Future<void> _speak(TimelineSegment seg) async {
    if (!tts.isAvailable) return;
    await tts.speak(
      seg.text,
      speed: _currentSpeed,
      pitch: repository.pitch,
      volume: _voiceVolume,
    );
  }

  Future<void> _finish() async {
    _isPlaying = false;
    _completed = true;
    _ticker?.cancel();
    _ticker = null;
    await tts.stop();
    await audio.stop();
    await bridge.stop();
    await _setSessionActive(false);
    if (!_recorded && _request != null) {
      _recorded = true;
      await repository.addHistory(
        sessionId: _request!.id,
        title: _request!.title,
        category: _request!.category,
        seconds: _totalSeconds.round(),
        completed: true,
      );
    }
    notifyListeners();
  }

  Future<void> _teardown({required bool recordPartial}) async {
    _ticker?.cancel();
    _ticker = null;
    final wasPlaying = _isPlaying || _isPreparing;
    _isPlaying = false;
    if (_request != null && recordPartial && !_recorded && !_completed && wasPlaying && _position >= 15) {
      _recorded = true;
      final req = _request!;
      // Recording is best-effort and must never block navigation.
      unawaited(repository.addHistory(
        sessionId: req.id,
        title: req.title,
        category: req.category,
        seconds: _position.round(),
        completed: false,
      ));
    }
    await tts.stop();
    await audio.stop();
    await bridge.stop();
    await _setSessionActive(false);
  }

  /// Called when the user leaves the player completely.
  Future<void> exitSession() async {
    await _teardown(recordPartial: true);
    _request = null;
    _segments = <TimelineSegment>[];
    _position = 0;
    _totalSeconds = 0;
    _completed = false;
    _recorded = true;
    _caption = '';
    _cursor = -1;
    _spokenIndex = -1;
    _isPreparing = false;
    notifyListeners();
  }

  /// Drops the session without recording (used when opening a new one).
  Future<void> clearSession() async {
    _ticker?.cancel();
    _request = null;
    _segments = <TimelineSegment>[];
    _position = 0;
    _totalSeconds = 0;
    _isPlaying = false;
    _isPreparing = false;
    _caption = '';
    notifyListeners();
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _interruptionSub?.cancel();
    _noisySub?.cancel();
    super.dispose();
  }
}
