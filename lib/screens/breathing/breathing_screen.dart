import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:just_audio/just_audio.dart';

import '../../core/theme/lunara_theme.dart';
import '../../core/widgets/lunara_widgets.dart';
import '../../data/content/content_library.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../state/providers.dart';

class BreathingScreen extends ConsumerStatefulWidget {
  const BreathingScreen({super.key, this.initialPresetId});

  final String? initialPresetId;

  @override
  ConsumerState<BreathingScreen> createState() => _BreathingScreenState();
}

class _BreathingScreenState extends ConsumerState<BreathingScreen> {
  BreathingPreset _preset = ContentLibrary.breathingPresets.first;
  int _inhale = 4;
  int _hold = 4;
  int _exhale = 6;
  int _cycles = 8;
  bool _voiceCues = false;
  bool _ambience = true;

  bool _running = false;
  bool _paused = false;
  Timer? _timer;
  double _elapsed = 0; // seconds inside current breathing run
  int _currentCycle = 0;
  String _phase = 'inhale';
  int _lastPhaseKey = -1;
  AudioPlayer? _player;

  @override
  void initState() {
    super.initState();
    final preset = ContentLibrary.breathingPresets.firstWhere(
      (p) => p.id == widget.initialPresetId,
      orElse: () => ContentLibrary.breathingPresets.first,
    );
    _applyPreset(preset);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _player?.dispose();
    super.dispose();
  }

  void _applyPreset(BreathingPreset preset) {
    _preset = preset;
    _inhale = preset.inhale;
    _hold = preset.hold;
    _exhale = preset.exhale;
    _cycles = preset.cycles;
  }

  int get _cycleLength => math.max(1, _inhale + _hold + _exhale);

  Future<void> _start() async {
    final l = AppLocalizations.of(context);
    setState(() {
      _running = true;
      _paused = false;
      _elapsed = 0;
      _currentCycle = 0;
      _phase = 'inhale';
      _lastPhaseKey = -1;
    });
    if (_ambience && _preset.ambienceAsset.isNotEmpty) {
      try {
        _player ??= AudioPlayer(handleInterruptions: false, handleAudioSessionActivation: false);
        await _player!.setAsset(_preset.ambienceAsset);
        await _player!.setLoopMode(LoopMode.one);
        await _player!.setVolume(ref.read(repositoryProvider).ambienceVolume);
        await _player!.play();
      } catch (_) {}
    }
    _updatePhase(forceSpeak: true);
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(milliseconds: 100), (_) {
      if (!mounted || !_running || _paused) return;
      final next = _elapsed + 0.1;
      final totalSeconds = _cycleLength * _cycles;
      if (next >= totalSeconds) {
        _finish(l);
        return;
      }
      setState(() {
        _elapsed = next;
        _currentCycle = (_elapsed / _cycleLength).floor();
      });
      _updatePhase();
    });
  }

  void _updatePhase({bool forceSpeak = false}) {
    final inCycle = _elapsed % _cycleLength;
    String phase;
    if (inCycle < _inhale) {
      phase = 'inhale';
    } else if (inCycle < _inhale + _hold) {
      phase = 'hold';
    } else {
      phase = 'exhale';
    }
    final cycleIndex = (_elapsed / _cycleLength).floor();
    final key = cycleIndex * 10 + (phase == 'inhale' ? 0 : phase == 'hold' ? 1 : 2);
    if (phase != _phase || forceSpeak || key != _lastPhaseKey) {
      final changed = key != _lastPhaseKey;
      _phase = phase;
      _lastPhaseKey = key;
      if (mounted) setState(() {});
      if (_voiceCues && changed) {
        final l = AppLocalizations.of(context);
        final word = phase == 'inhale' ? l.inhale : phase == 'hold' ? l.hold : l.exhale;
        final repo = ref.read(repositoryProvider);
        ref.read(androidTtsProvider).speak(
              word,
              speed: repo.narrationSpeed,
              pitch: repo.pitch,
              volume: repo.voiceVolume,
            );
      }
    }
  }

  Future<void> _finish(AppLocalizations l) async {
    _timer?.cancel();
    final seconds = (_cycleLength * _cycles);
    setState(() {
      _running = false;
      _paused = false;
      _elapsed = 0;
      _currentCycle = 0;
    });
    try {
      await _player?.stop();
    } catch (_) {}
    await ref.read(androidTtsProvider).stop();
    final repo = ref.read(repositoryProvider);
    await repo.addHistory(
      sessionId: 'breathing-${_preset.id}',
      title: _preset.title(repo.language == 'hi'),
      category: l.catBreathing,
      seconds: seconds,
      completed: true,
    );
    if (mounted) showLunaraToast(context, l.breathingComplete);
  }

  Future<void> _stop({required bool announce}) async {
    final l = AppLocalizations.of(context);
    _timer?.cancel();
    setState(() {
      _running = false;
      _paused = false;
      _elapsed = 0;
      _currentCycle = 0;
      _phase = 'inhale';
      _lastPhaseKey = -1;
    });
    try {
      await _player?.stop();
    } catch (_) {}
    await ref.read(androidTtsProvider).stop();
    if (announce) showLunaraToast(context, l.breathingStopped);
  }

  void _togglePause() {
    setState(() => _paused = !_paused);
    if (_paused) {
      _player?.pause();
      ref.read(androidTtsProvider).stop();
    } else {
      _player?.play();
    }
  }

  String _phaseLabel(AppLocalizations l) {
    return _phase == 'inhale' ? l.inhale : _phase == 'hold' ? l.hold : l.exhale;
  }

  int _phaseRemaining() {
    final inCycle = _elapsed % _cycleLength;
    if (_phase == 'inhale') return (_inhale - inCycle).ceil().clamp(1, 99);
    if (_phase == 'hold') return (_inhale + _hold - inCycle).ceil().clamp(1, 99);
    return (_cycleLength - inCycle).ceil().clamp(1, 99);
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final l = AppLocalizations.of(context);
    final hindi = ref.watch(repositoryProvider).language == 'hi';
    final totalSeconds = _cycleLength * _cycles;
    final remaining = math.max(0, totalSeconds - _elapsed);

    return Scaffold(
      backgroundColor: p.bgPrimary,
      body: AmbientBackdrop(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(LunaraSpace.s4, LunaraSpace.s5, LunaraSpace.s4, LunaraSpace.s8),
            children: [
              ScreenHeader(
                title: l.breathingTitle,
                onBack: () => Navigator.of(context).maybePop(),
              ),

              // Preset chips
              SizedBox(
                height: 36,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: ContentLibrary.breathingPresets.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (context, i) {
                    final preset = ContentLibrary.breathingPresets[i];
                    return LunaraChip(
                      label: preset.title(hindi),
                      active: _preset.id == preset.id,
                      onTap: _running
                          ? null
                          : () => setState(() {
                                _applyPreset(preset);
                              }),
                    );
                  },
                ),
              ),
              const SizedBox(height: 12),

              SurfaceCard(
                margin: const EdgeInsets.only(bottom: 16),
                child: Column(
                  children: [
                    Text(
                      _preset.title(hindi),
                      textAlign: TextAlign.center,
                      style: LunaraText.display(size: 25, color: p.textPrimary),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      _preset.desc(hindi),
                      textAlign: TextAlign.center,
                      style: LunaraText.sans(size: 13.4, color: p.textSecondary, height: 1.5),
                    ),
                    const SizedBox(height: 12),
                    BreathOrb(
                      size: 190,
                      animating: _running && !_paused,
                      pulseSeconds: _cycleLength.toDouble(),
                      child: _running
                          ? Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  _phaseLabel(l),
                                  style: LunaraText.sans(size: 13, weight: FontWeight.w600, color: p.accentPrimary),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${_phaseRemaining()}',
                                  style: LunaraText.display(size: 28, color: p.textPrimary),
                                ),
                              ],
                            )
                          : Text(l.breathe, style: LunaraText.sans(size: 13, color: p.accentPrimary)),
                    ),
                    const SizedBox(height: 4),
                    if (_running)
                      Text(
                        '${l.cyclesLabel}: ${_currentCycle + 1} / $_cycles  ·  ${formatSeconds(remaining.toDouble())}',
                        style: LunaraText.sans(size: 12, color: p.textSecondary),
                      )
                    else
                      Text(
                        '${_inhale}s · ${_hold}s · ${_exhale}s  ·  $_cycles ×',
                        style: LunaraText.sans(size: 12, color: p.textSecondary),
                      ),
                    const SizedBox(height: 14),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        LunaraButton(
                          label: _running ? l.stopBreathing : l.startBreathing,
                          onTap: _running ? () => _stop(announce: true) : _start,
                        ),
                        if (_running) ...[
                          const SizedBox(width: 10),
                          LunaraButton(
                            label: _paused ? l.resumeTimer : l.pauseTimer,
                            variant: LunaraButtonVariant.secondary,
                            onTap: _togglePause,
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),

              // Configuration
              SurfaceCard(
                margin: const EdgeInsets.only(bottom: 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l.customSettings, style: LunaraText.sans(size: 14, weight: FontWeight.w600, color: p.textPrimary)),
                    const SizedBox(height: 8),
                    _StepperRow(
                      label: l.inhaleSeconds,
                      value: _inhale,
                      min: 2,
                      max: 12,
                      onChanged: _running ? null : (v) => setState(() => _inhale = v),
                    ),
                    _StepperRow(
                      label: l.holdSeconds,
                      value: _hold,
                      min: 0,
                      max: 12,
                      onChanged: _running ? null : (v) => setState(() => _hold = v),
                    ),
                    _StepperRow(
                      label: l.exhaleSeconds,
                      value: _exhale,
                      min: 2,
                      max: 16,
                      onChanged: _running ? null : (v) => setState(() => _exhale = v),
                    ),
                    _StepperRow(
                      label: l.cyclesLabel,
                      value: _cycles,
                      min: 1,
                      max: 30,
                      onChanged: _running ? null : (v) => setState(() => _cycles = v),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Expanded(
                          child: Text(l.withNarration, style: LunaraText.sans(size: 13, color: p.textSecondary)),
                        ),
                        LunaraToggle(
                          value: _voiceCues,
                          semanticLabel: l.withNarration,
                          onChanged: _running ? (_) {} : (v) => setState(() => _voiceCues = v),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: Text(l.withAmbience, style: LunaraText.sans(size: 13, color: p.textSecondary)),
                        ),
                        LunaraToggle(
                          value: _ambience,
                          semanticLabel: l.withAmbience,
                          onChanged: _running ? (_) {} : (v) => setState(() => _ambience = v),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Silent timer link
              SurfaceCard(
                onTap: () => context.push('/timer'),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(l.silentTimerTitle, style: LunaraText.sans(size: 14, weight: FontWeight.w600, color: p.textPrimary)),
                          const SizedBox(height: 2),
                          Text(l.silentTimerDesc, style: LunaraText.sans(size: 12.2, color: p.textSecondary)),
                        ],
                      ),
                    ),
                    Icon(Icons.chevron_right_rounded, color: p.textSecondary),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StepperRow extends StatelessWidget {
  const _StepperRow({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
  });

  final String label;
  final int value;
  final int min;
  final int max;
  final ValueChanged<int>? onChanged;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(child: Text(label, style: LunaraText.sans(size: 13, color: p.textSecondary))),
          LunaraIconButton(
            icon: Icons.remove_rounded,
            size: 34,
            semanticLabel: '$label -',
            onTap: onChanged == null || value <= min ? null : () => onChanged!(value - 1),
          ),
          SizedBox(
            width: 44,
            child: Text(
              '$value',
              textAlign: TextAlign.center,
              style: LunaraText.sans(size: 14, weight: FontWeight.w600, color: p.textPrimary),
            ),
          ),
          LunaraIconButton(
            icon: Icons.add_rounded,
            size: 34,
            semanticLabel: '$label +',
            onTap: onChanged == null || value >= max ? null : () => onChanged!(value + 1),
          ),
        ],
      ),
    );
  }
}
