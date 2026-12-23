import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/lunara_theme.dart';
import '../../core/widgets/lunara_widgets.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../state/providers.dart';

class IntroScreen extends ConsumerStatefulWidget {
  const IntroScreen({super.key});

  @override
  ConsumerState<IntroScreen> createState() => _IntroScreenState();
}

class _IntroScreenState extends ConsumerState<IntroScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _entry;
  Timer? _phaseTimer;
  int _phase = 0;
  bool _navigated = false;
  bool _finishing = false;

  @override
  void initState() {
    super.initState();
    _entry = AnimationController(vsync: this, duration: const Duration(milliseconds: 900))..forward();
    _phaseTimer = Timer.periodic(const Duration(milliseconds: 700), (_) {
      if (!mounted) return;
      if (_phase < 2 && !_finishing) setState(() => _phase++);
    });
  }

  @override
  void dispose() {
    _phaseTimer?.cancel();
    _entry.dispose();
    super.dispose();
  }

  void _navigateAfterBootstrap() {
    if (_navigated || !mounted) return;
    final repo = ref.read(repositoryProvider);
    if (!repo.initialized) return;
    _navigated = true;
    context.go(repo.onboarded ? '/shell' : '/onboarding');
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final l = AppLocalizations.of(context);
    final bootstrap = ref.watch(bootstrapProvider);

    ref.listen(bootstrapProvider, (previous, next) {
      if (next.hasValue && !_finishing) {
        setState(() => _finishing = true);
        _phaseTimer?.cancel();
        Future.delayed(const Duration(milliseconds: 350), _navigateAfterBootstrap);
      }
    });

    if (bootstrap.hasValue && _finishing) {
      // Scheduled in listen; also guard for synchronous completion before listen attached.
      Future.microtask(_navigateAfterBootstrap);
    }

    final phases = [l.introPreparing, l.introLoadingLibrary, l.introCheckingVoices, l.introWelcome];
    final statusText = bootstrap.hasValue ? l.introWelcome : phases[_phase.clamp(0, 2)];
    final progress = bootstrap.hasValue ? 1.0 : [0.28, 0.62, 0.88][_phase.clamp(0, 2)];
    final reduce = context.reduceMotion;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: const Alignment(0, -0.16),
            radius: 1.05,
            colors: [const Color(0xFF111D35), p.bgPrimary, p.bgDeep],
            stops: const [0.0, 0.68, 1.0],
          ),
        ),
        child: SafeArea(
          child: Stack(
            children: [
              Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 32),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      FadeTransition(
                        opacity: CurvedAnimation(parent: _entry, curve: LunaraSpace.calm),
                        child: ScaleTransition(
                          scale: Tween<double>(begin: 0.94, end: 1).animate(
                            CurvedAnimation(parent: _entry, curve: LunaraSpace.calm),
                          ),
                          child: _IntroAura(reduceMotion: reduce),
                        ),
                      ),
                      const SizedBox(height: LunaraSpace.s6),
                      Text(
                        l.appName,
                        style: LunaraText.display(
                          size: 36,
                          weight: FontWeight.w500,
                          color: p.textPrimary,
                          letterSpacing: 10.1,
                        ),
                      ),
                      const SizedBox(height: LunaraSpace.s2),
                      Text(
                        l.tagline,
                        textAlign: TextAlign.center,
                        style: LunaraText.sans(
                          size: 14,
                          color: p.textSecondary,
                          letterSpacing: 1.1,
                        ),
                      ),
                      const SizedBox(height: LunaraSpace.s8),
                      SizedBox(
                        height: 44,
                        child: Column(
                          children: [
                            AnimatedSwitcher(
                              duration: const Duration(milliseconds: 260),
                              child: Text(
                                statusText,
                                key: ValueKey(statusText),
                                style: LunaraText.sans(
                                  size: 12,
                                  color: p.accentPrimary.withValues(alpha: 0.9),
                                  letterSpacing: 0.6,
                                ),
                              ),
                            ),
                            const SizedBox(height: LunaraSpace.s3),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(99),
                              child: SizedBox(
                                width: 140,
                                height: 2,
                                child: Stack(
                                  children: [
                                    Container(color: p.accentPrimary.withValues(alpha: 0.14)),
                                    TweenAnimationBuilder<double>(
                                      tween: Tween(begin: 0, end: progress),
                                      duration: const Duration(milliseconds: 480),
                                      curve: LunaraSpace.calm,
                                      builder: (context, value, _) => FractionallySizedBox(
                                        widthFactor: value,
                                        child: Container(
                                          decoration: BoxDecoration(
                                            gradient: LinearGradient(
                                              colors: [p.accentSecondary, p.accentPrimary],
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (bootstrap.hasError) ...[
                        const SizedBox(height: LunaraSpace.s5),
                        Text(
                          l.genericError,
                          style: LunaraText.sans(size: 12, color: p.dangerText),
                        ),
                        const SizedBox(height: 8),
                        LunaraButton(
                          label: l.retry,
                          small: true,
                          variant: LunaraButtonVariant.secondary,
                          onTap: () => ref.invalidate(bootstrapProvider),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: LunaraSpace.s8,
                child: Center(
                  child: PressableScale(
                    onTap: () {
                      if (bootstrap.hasValue) {
                        _navigateAfterBootstrap();
                      } else {
                        setState(() => _finishing = false);
                      }
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: p.bgSecondary.withValues(alpha: 0.5),
                        borderRadius: BorderRadius.circular(LunaraSpace.radiusPill),
                        border: Border.all(color: p.borderSubtle),
                      ),
                      child: Text(
                        l.introEnterNow,
                        style: LunaraText.sans(size: 12, color: p.textSecondary),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _IntroAura extends StatefulWidget {
  const _IntroAura({required this.reduceMotion});
  final bool reduceMotion;

  @override
  State<_IntroAura> createState() => _IntroAuraState();
}

class _IntroAuraState extends State<_IntroAura> with SingleTickerProviderStateMixin {
  late final AnimationController _pulse;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(vsync: this, duration: const Duration(milliseconds: 4500));
    if (!widget.reduceMotion) _pulse.repeat();
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return SizedBox(
      width: 176,
      height: 176,
      child: Stack(
        alignment: Alignment.center,
        children: [
          AnimatedBuilder(
            animation: _pulse,
            builder: (context, _) {
              final wave = 0.5 - 0.5 * (1 - (2 * _pulse.value - 1).abs());
              final scale = widget.reduceMotion ? 1.0 : 0.96 + 0.10 * wave;
              final opacity = widget.reduceMotion ? 0.4 : 0.35 + 0.4 * wave;
              return Transform.scale(
                scale: scale,
                child: Container(
                  width: 176,
                  height: 176,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: p.accentSecondary.withValues(alpha: 0.14 * opacity * 2)),
                  ),
                ),
              );
            },
          ),
          AnimatedBuilder(
            animation: _pulse,
            builder: (context, _) {
              final wave = 0.5 - 0.5 * (1 - (2 * _pulse.value - 1).abs());
              final scale = widget.reduceMotion ? 1.0 : 0.96 + 0.10 * wave;
              final opacity = widget.reduceMotion ? 0.5 : 0.35 + 0.4 * wave;
              return Transform.scale(
                scale: scale,
                child: Container(
                  width: 148,
                  height: 148,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: p.accentPrimary.withValues(alpha: 0.2 * opacity * 1.6)),
                  ),
                ),
              );
            },
          ),
          Container(
            width: 110,
            height: 110,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [p.accentPrimary.withValues(alpha: 0.16), Colors.transparent],
              ),
            ),
          ),
          SizedBox(
            width: 96,
            height: 96,
            child: SvgPicture.asset('assets/ui/logo/lunara-icon.svg'),
          ),
        ],
      ),
    );
  }
}
