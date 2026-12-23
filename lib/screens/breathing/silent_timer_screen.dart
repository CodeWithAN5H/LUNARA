import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/lunara_theme.dart';
import '../../core/widgets/lunara_widgets.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../state/providers.dart';

/// Functional silent meditation timer for unguided sitting.
class SilentTimerScreen extends ConsumerStatefulWidget {
  const SilentTimerScreen({super.key});

  @override
  ConsumerState<SilentTimerScreen> createState() => _SilentTimerScreenState();
}

class _SilentTimerScreenState extends ConsumerState<SilentTimerScreen> {
  int _minutes = 10;
  int _remainingSeconds = 10 * 60;
  bool _running = false;
  bool _paused = false;
  Timer? _timer;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _selectMinutes(int minutes) {
    if (_running) return;
    setState(() {
      _minutes = minutes;
      _remainingSeconds = minutes * 60;
    });
  }

  void _start() {
    setState(() {
      _running = true;
      _paused = false;
    });
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted || !_running || _paused) return;
      if (_remainingSeconds <= 1) {
        _finish();
        return;
      }
      setState(() => _remainingSeconds--);
    });
  }

  Future<void> _finish() async {
    _timer?.cancel();
    final l = AppLocalizations.of(context);
    final total = _minutes * 60;
    setState(() {
      _running = false;
      _paused = false;
      _remainingSeconds = total;
    });
    final repo = ref.read(repositoryProvider);
    await repo.addHistory(
      sessionId: 'silent-timer',
      title: l.silentTimerTitle,
      category: l.catMeditation,
      seconds: total,
      completed: true,
    );
    if (mounted) showLunaraToast(context, l.timerDone);
  }

  void _reset() {
    _timer?.cancel();
    setState(() {
      _running = false;
      _paused = false;
      _remainingSeconds = _minutes * 60;
    });
  }

  void _togglePause() {
    setState(() => _paused = !_paused);
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final l = AppLocalizations.of(context);
    final total = _minutes * 60;
    final progress = total <= 0 ? 0.0 : 1 - (_remainingSeconds / total);

    return Scaffold(
      backgroundColor: p.bgPrimary,
      body: AmbientBackdrop(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(LunaraSpace.s4, LunaraSpace.s5, LunaraSpace.s4, LunaraSpace.s8),
            children: [
              ScreenHeader(
                title: l.silentTimerTitle,
                onBack: () => Navigator.of(context).maybePop(),
              ),
              SurfaceCard(
                child: Column(
                  children: [
                    Text(
                      l.silentTimerDesc,
                      textAlign: TextAlign.center,
                      style: LunaraText.sans(size: 13.4, color: p.textSecondary),
                    ),
                    const SizedBox(height: 18),
                    SizedBox(
                      width: 190,
                      height: 190,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          SizedBox(
                            width: 190,
                            height: 190,
                            child: CircularProgressIndicator(
                              value: progress,
                              strokeWidth: 3,
                              backgroundColor: p.accentPrimary.withValues(alpha: 0.14),
                              valueColor: AlwaysStoppedAnimation(p.accentPrimary),
                            ),
                          ),
                          BreathOrb(
                            size: 150,
                            animating: _running && !_paused,
                            pulseSeconds: 10,
                            child: Text(
                              formatSeconds(_remainingSeconds.toDouble()),
                              style: LunaraText.display(size: 40, color: p.textPrimary),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (!_running)
                          LunaraButton(label: l.startTimer, onTap: _start)
                        else ...[
                          LunaraButton(
                            label: _paused ? l.resumeTimer : l.pauseTimer,
                            onTap: _togglePause,
                          ),
                          const SizedBox(width: 10),
                          LunaraButton(
                            label: l.resetTimer,
                            variant: LunaraButtonVariant.secondary,
                            onTap: _reset,
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              SurfaceCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l.timerLengthLabel, style: LunaraText.sans(size: 13, color: p.textSecondary)),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final m in [3, 5, 10, 15, 20, 30])
                          LunaraChip(
                            label: '$m ${l.minUnit}',
                            active: _minutes == m,
                            onTap: () => _selectMinutes(m),
                          ),
                      ],
                    ),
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
