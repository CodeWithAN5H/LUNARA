import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../core/theme/lunara_theme.dart';
import '../../core/widgets/lunara_widgets.dart';
import '../../data/content/content_library.dart';
import '../../data/models/models.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../state/providers.dart';

class PlayerScreen extends ConsumerStatefulWidget {
  const PlayerScreen({super.key});

  @override
  ConsumerState<PlayerScreen> createState() => _PlayerScreenState();
}

class _PlayerScreenState extends ConsumerState<PlayerScreen> {
  double? _dragValue;
  bool _notifiedComplete = false;

  @override
  void initState() {
    super.initState();
    final controller = ref.read(playerControllerProvider);
    controller.addListener(_onPlayerChanged);
  }

  void _onPlayerChanged() {
    final controller = ref.read(playerControllerProvider);
    if (controller.isCompleted && !_notifiedComplete) {
      _notifiedComplete = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          final l = AppLocalizations.of(context);
          showLunaraToast(context, l.sessionComplete);
        }
      });
    } else if (!controller.isCompleted) {
      _notifiedComplete = false;
    }
  }

  @override
  void dispose() {
    ref.read(playerControllerProvider).removeListener(_onPlayerChanged);
    super.dispose();
  }

  Future<void> _requestExit(AppLocalizations l) async {
    final controller = ref.read(playerControllerProvider);
    final ask = controller.isPlaying || controller.positionSeconds > 5;
    if (ask) {
      final leave = await showLunaraConfirmDialog(
        context: context,
        title: l.leaveSessionTitle,
        body: l.leaveSessionBody,
        confirmLabel: l.exitSessionLabel,
        cancelLabel: l.keepListening,
        destructive: true,
      );
      if (leave != true || !mounted) return;
    }
    await controller.exitSession();
    if (mounted) Navigator.of(context).maybePop();
  }

  Future<void> _toggleSave(AppLocalizations l) async {
    final controller = ref.read(playerControllerProvider);
    final repo = ref.read(repositoryProvider);
    final request = controller.request;
    if (request == null) return;
    if (ContentLibrary.sessionById(request.id) != null) {
      final wasSaved = repo.isSaved(request.id);
      await repo.toggleSavedSession(request.id);
      if (mounted) showLunaraToast(context, wasSaved ? l.removedFromSaved : l.savedToLibrary);
    } else if (repo.customSessionById(request.id) != null) {
      if (mounted) showLunaraToast(context, l.savedToLibrary);
    } else {
      // Visualization or preview: persist as a custom session so it appears in Saved.
      final minutes = math.max(1, (request.totalSeconds / 60).ceil());
      final session = CustomSession(
        id: 'custom-${DateTime.now().microsecondsSinceEpoch}',
        title: request.title,
        description: request.description,
        script: request.script,
        voiceId: request.voiceId ?? '',
        speed: request.voiceSpeed,
        ambienceAsset: request.ambienceAsset,
        musicAsset: request.musicAsset,
        backgroundAsset: request.background,
        durationMin: minutes,
        createdAt: DateTime.now(),
      );
      await repo.saveCustomSession(session);
      if (mounted) showLunaraToast(context, l.savedToLibrary);
    }
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final l = AppLocalizations.of(context);
    final controller = ref.watch(playerControllerProvider);
    final repo = ref.watch(repositoryProvider);

    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final request = controller.request;
        final background = request?.background ?? ContentLibrary.bgMidnight;
        final saved = request != null && ContentLibrary.sessionById(request.id) != null && repo.isSaved(request.id);
        final caption = controller.isCompleted
            ? l.sessionComplete
            : controller.caption.isNotEmpty
                ? '"${controller.caption}"'
                : controller.isPreparing
                    ? l.introPreparing
                    : '';
        final quietDim = controller.quietMode && controller.isPlaying;
        final total = math.max(1.0, controller.totalSeconds);
        final displayPosition = _dragValue ?? controller.positionSeconds;

        return PopScope(
          canPop: true,
          child: Scaffold(
            backgroundColor: p.bgPrimary,
            body: Stack(
              fit: StackFit.expand,
              children: [
                SvgPicture.asset(background, fit: BoxFit.cover),
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        p.bgPrimary.withValues(alpha: 0.65),
                        p.bgPrimary.withValues(alpha: 0.35),
                        p.bgPrimary.withValues(alpha: 0.92),
                      ],
                      stops: const [0.0, 0.42, 1.0],
                    ),
                  ),
                ),
                SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.all(LunaraSpace.s5),
                    child: Column(
                      children: [
                        // Top bar
                        Row(
                          children: [
                            LunaraIconButton(
                              icon: Icons.keyboard_arrow_down_rounded,
                              semanticLabel: l.minimizePlayer,
                              onTap: () => Navigator.of(context).maybePop(),
                            ),
                            const Spacer(),
                            LunaraBadge(label: l.playerBadge, tone: LunaraBadgeTone.warm),
                            const Spacer(),
                            Row(
                              children: [
                                LunaraIconButton(
                                  icon: controller.quietMode ? Icons.dark_mode_rounded : Icons.dark_mode_outlined,
                                  semanticLabel: l.toggleQuiet,
                                  active: controller.quietMode,
                                  onTap: () async {
                                    await controller.toggleQuietMode();
                                    if (context.mounted) {
                                      showLunaraToast(context, controller.quietMode ? l.quietModeOn : l.quietModeOff);
                                    }
                                  },
                                ),
                                const SizedBox(width: 8),
                                LunaraIconButton(
                                  icon: saved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                                  semanticLabel: l.saveSession,
                                  active: saved,
                                  onTap: () => _toggleSave(l),
                                ),
                                const SizedBox(width: 8),
                                LunaraIconButton(
                                  icon: Icons.close_rounded,
                                  semanticLabel: l.exitSessionLabel,
                                  onTap: () => _requestExit(l),
                                ),
                              ],
                            ),
                          ],
                        ),

                        // Center + bottom controls
                        Expanded(
                          child: LayoutBuilder(
                            builder: (context, constraints) {
                              return SingleChildScrollView(
                                child: ConstrainedBox(
                                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      const SizedBox(height: 8),
                                      Column(
                                        children: [
                                          const SizedBox(height: 8),
                                          BreathOrb(
                                            size: 184,
                                            animating: controller.isPlaying && !controller.isPreparing,
                                          ),
                                          const SizedBox(height: 12),
                                          Text(
                                            request?.title ?? l.appName,
                                            textAlign: TextAlign.center,
                                            style: LunaraText.display(size: 29.6, color: p.textPrimary, height: 1.15),
                                          ),
                                          const SizedBox(height: 6),
                                          ConstrainedBox(
                                            constraints: const BoxConstraints(maxWidth: 300),
                                            child: Text(
                                              request?.description ?? '',
                                              textAlign: TextAlign.center,
                                              style: LunaraText.sans(size: 13.4, color: p.textSecondary, height: 1.45),
                                            ),
                                          ),
                                          const SizedBox(height: 16),
                                          ConstrainedBox(
                                            constraints: const BoxConstraints(minHeight: 42),
                                            child: Padding(
                                              padding: const EdgeInsets.symmetric(horizontal: 8),
                                              child: Text(
                                                caption,
                                                textAlign: TextAlign.center,
                                                style: LunaraText.sans(
                                                  size: 13.8,
                                                  color: p.accentPrimary,
                                                  fontStyle: FontStyle.italic,
                                                  height: 1.45,
                                                ),
                                              ),
                                            ),
                                          ),
                                          if (!controller.narrationAvailable)
                                            Padding(
                                              padding: const EdgeInsets.only(top: 6, left: 12, right: 12),
                                              child: Text(
                                                l.narrationUnavailable,
                                                textAlign: TextAlign.center,
                                                style: LunaraText.sans(size: 11.6, color: p.textMuted),
                                              ),
                                            ),
                                        ],
                                      ),
                                      Column(
                                        children: [
                                          const SizedBox(height: 16),
                                          // Progress
                                          SliderTheme(
                                            data: SliderTheme.of(context).copyWith(
                                              trackHeight: 3,
                                              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 7),
                                            ),
                                            child: Slider(
                                              value: displayPosition.clamp(0.0, total),
                                              max: total,
                                              onChanged: (value) => setState(() => _dragValue = value),
                                              onChangeEnd: (value) async {
                                                await controller.seekSeconds(value);
                                                if (mounted) setState(() => _dragValue = null);
                                              },
                                            ),
                                          ),
                                          Padding(
                                            padding: const EdgeInsets.symmetric(horizontal: 4),
                                            child: Row(
                                              children: [
                                                Text(formatSeconds(displayPosition), style: LunaraText.sans(size: 12, color: p.textSecondary)),
                                                const Spacer(),
                                                Text(controller.totalLabel, style: LunaraText.sans(size: 12, color: p.textSecondary)),
                                              ],
                                            ),
                                          ),
                                          const SizedBox(height: 12),
                                          // Transport
                                          Row(
                                            mainAxisAlignment: MainAxisAlignment.center,
                                            children: [
                                              LunaraButton(
                                                label: l.rewind15,
                                                variant: LunaraButtonVariant.ghost,
                                                small: true,
                                                onTap: () => controller.skipSeconds(-15),
                                              ),
                                              const SizedBox(width: 20),
                                              PressableScale(
                                                onTap: controller.toggle,
                                                scale: 0.94,
                                                semanticLabel: controller.isPlaying ? l.pauseLabel : l.playLabel,
                                                child: Container(
                                                  width: 64,
                                                  height: 64,
                                                  decoration: BoxDecoration(
                                                    shape: BoxShape.circle,
                                                    color: p.accentPrimary,
                                                    boxShadow: [
                                                      BoxShadow(
                                                        color: p.accentPrimary.withValues(alpha: 0.22),
                                                        blurRadius: 32,
                                                        spreadRadius: 2,
                                                      ),
                                                    ],
                                                  ),
                                                  child: Icon(
                                                    controller.isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                                                    size: 32,
                                                    color: p.textOnAccent,
                                                  ),
                                                ),
                                              ),
                                              const SizedBox(width: 20),
                                              LunaraButton(
                                                label: l.forward15,
                                                variant: LunaraButtonVariant.ghost,
                                                small: true,
                                                onTap: () => controller.skipSeconds(15),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 12),
                                          // Three independent mixers
                                          GestureDetector(
                                            behavior: HitTestBehavior.opaque,
                                            onTap: () {
                                              if (quietDim) controller.toggleQuietMode();
                                            },
                                            child: AnimatedOpacity(
                                              duration: const Duration(milliseconds: 400),
                                              opacity: quietDim ? 0.32 : 1,
                                              child: SurfaceCard(
                                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                                                child: Row(
                                                  children: [
                                                    Expanded(
                                                      child: _MiniMixer(
                                                        label: l.voiceLayer,
                                                        value: controller.voiceVolume,
                                                        onChanged: controller.setVoiceVolume,
                                                      ),
                                                    ),
                                                    const SizedBox(width: 10),
                                                    Expanded(
                                                      child: _MiniMixer(
                                                        label: l.ambienceLayer,
                                                        value: controller.ambienceVolume,
                                                        onChanged: controller.setAmbienceVolume,
                                                      ),
                                                    ),
                                                    const SizedBox(width: 10),
                                                    Expanded(
                                                      child: _MiniMixer(
                                                        label: l.musicLayer,
                                                        value: controller.musicVolume,
                                                        onChanged: controller.setMusicVolume,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ),
                                          ),
                                          if (controller.speed != repo.narrationSpeed)
                                            Padding(
                                              padding: const EdgeInsets.only(top: 8),
                                              child: Text(
                                                '${l.narrationSpeed}: ${controller.speed.toStringAsFixed(2)}x',
                                                style: LunaraText.sans(size: 11.2, color: p.textMuted),
                                              ),
                                            ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _MiniMixer extends StatelessWidget {
  const _MiniMixer({required this.label, required this.value, required this.onChanged});

  final String label;
  final double value;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: LunaraText.sans(size: 11.2, color: p.textSecondary)),
        const SizedBox(height: 2),
        SizedBox(
          height: 26,
          child: SliderTheme(
            data: SliderTheme.of(context).copyWith(
              trackHeight: 3,
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 5.5),
              overlayShape: const RoundSliderOverlayShape(overlayRadius: 10),
            ),
            child: Slider(
              value: value.clamp(0.0, 1.0),
              onChanged: onChanged,
            ),
          ),
        ),
        Text(
          '${(value * 100).round()}%',
          style: LunaraText.sans(size: 10.4, color: p.textMuted),
        ),
      ],
    );
  }
}

