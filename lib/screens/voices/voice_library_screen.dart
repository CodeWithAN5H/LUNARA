import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/lunara_theme.dart';
import '../../core/widgets/lunara_widgets.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../services/narration/narration_provider.dart';
import '../../state/providers.dart';

class VoiceLibraryScreen extends ConsumerStatefulWidget {
  const VoiceLibraryScreen({super.key});

  @override
  ConsumerState<VoiceLibraryScreen> createState() => _VoiceLibraryScreenState();
}

class _VoiceLibraryScreenState extends ConsumerState<VoiceLibraryScreen> {
  String _filter = 'all';
  bool _busy = false;

  Future<void> _useVoice(NarrationVoice voice, AppLocalizations l) async {
    final repo = ref.read(repositoryProvider);
    final tts = ref.read(androidTtsProvider);
    final ok = await tts.selectVoice(voice);
    if (!ok) return;
    await repo.setSelectedVoice(voice.id, _displayName(voice, l));
    if (mounted) {
      setState(() {});
      showLunaraToast(context, l.voiceUpdated);
    }
  }

  Future<void> _previewVoice(NarrationVoice voice, AppLocalizations l) async {
    final tts = ref.read(androidTtsProvider);
    final repo = ref.read(repositoryProvider);
    if (!tts.isAvailable) return;
    setState(() => _busy = true);
    await tts.preview(
      voice,
      l.voiceSample,
      speed: repo.narrationSpeed,
      pitch: repo.pitch,
    );
    if (mounted) {
      setState(() => _busy = false);
      showLunaraToast(context, l.voicePreviewStarted);
    }
  }

  String _displayName(NarrationVoice voice, AppLocalizations l) {
    if (voice.rawName.isEmpty) return l.defaultVoiceName;
    return '${voice.rawName} (${voice.locale})';
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final l = AppLocalizations.of(context);
    final repo = ref.watch(repositoryProvider);
    final tts = ref.watch(androidTtsProvider);
    final packs = ref.watch(voicePackProvider);
    final voices = tts.voices.where((v) {
      if (_filter == 'english') return v.language == VoiceLanguage.english;
      if (_filter == 'hindi') return v.language == VoiceLanguage.hindi;
      return true;
    }).toList();

    return Scaffold(
      backgroundColor: p.bgPrimary,
      body: AmbientBackdrop(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(LunaraSpace.s4, LunaraSpace.s5, LunaraSpace.s4, LunaraSpace.s8),
            children: [
              ScreenHeader(
                title: l.voiceLibrary,
                onBack: () => Navigator.of(context).maybePop(),
                trailing: LunaraBadge(label: l.deviceNarration, tone: LunaraBadgeTone.warm),
              ),
              Text(
                l.voiceLibraryIntro,
                style: LunaraText.sans(size: 13.1, color: p.textSecondary, height: 1.5),
              ),
              const SizedBox(height: 14),

              if (!tts.isAvailable)
                SurfaceCard(
                  margin: const EdgeInsets.only(bottom: 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l.ttsUnavailableTitle, style: LunaraText.sans(size: 14, weight: FontWeight.w600, color: p.textPrimary)),
                      const SizedBox(height: 6),
                      Text(l.ttsUnavailableBody, style: LunaraText.sans(size: 12.8, color: p.textSecondary, height: 1.5)),
                      const SizedBox(height: 12),
                      LunaraButton(
                        label: l.openTtsSettings,
                        small: true,
                        variant: LunaraButtonVariant.secondary,
                        onTap: () => ref.read(playbackBridgeProvider).openTtsSettings(),
                      ),
                    ],
                  ),
                ),

              // Filter chips
              SizedBox(
                height: 36,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    LunaraChip(label: l.allLanguages, active: _filter == 'all', onTap: () => setState(() => _filter = 'all')),
                    const SizedBox(width: 8),
                    LunaraChip(label: l.englishLang, active: _filter == 'english', onTap: () => setState(() => _filter = 'english')),
                    const SizedBox(width: 8),
                    LunaraChip(label: l.hindiLang, active: _filter == 'hindi', onTap: () => setState(() => _filter = 'hindi')),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // Device voices
              Text(l.deviceVoices, style: LunaraText.sans(size: 14, weight: FontWeight.w600, color: p.textPrimary)),
              const SizedBox(height: 8),
              if (voices.isEmpty)
                EmptyStateCard(message: l.noVoicesFound)
              else
                for (final voice in voices)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _VoiceCard(
                      voice: voice,
                      displayName: _displayName(voice, l),
                      sample: l.voiceSample,
                      selected: tts.selectedVoice?.id == voice.id && repo.selectedVoiceId == voice.id,
                      enabled: tts.isAvailable,
                      busy: _busy,
                      onPreview: () => _previewVoice(voice, l),
                      onUse: () => _useVoice(voice, l),
                      l: l,
                    ),
                  ),

              const SizedBox(height: 12),
              Text(l.voicePacksTitle, style: LunaraText.sans(size: 14, weight: FontWeight.w600, color: p.textPrimary)),
              const SizedBox(height: 6),
              Text(l.voicePacksBody, style: LunaraText.sans(size: 12.8, color: p.textSecondary, height: 1.5)),
              const SizedBox(height: 10),
              FutureBuilder<List<VoicePackInfo>>(
                future: packs.listPacks(),
                builder: (context, snapshot) {
                  final list = snapshot.data ?? const <VoicePackInfo>[];
                  return Column(
                    children: [
                      for (final pack in list)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: SurfaceCard(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(pack.name, style: LunaraText.sans(size: 14, weight: FontWeight.w600, color: p.textPrimary)),
                                    ),
                                    LunaraBadge(label: l.packNotIncluded, tone: LunaraBadgeTone.warm),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${pack.provider} · ${pack.languages.join(" / ")} · ${pack.sizeLabel}',
                                  style: LunaraText.sans(size: 12, color: p.textSecondary),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${l.voiceEngineLabel}: ${pack.licence}',
                                  style: LunaraText.sans(size: 11.8, color: p.textMuted),
                                ),
                                const SizedBox(height: 6),
                                Text(pack.note, style: LunaraText.sans(size: 12.4, color: p.textSecondary, height: 1.45)),
                              ],
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _VoiceCard extends StatelessWidget {
  const _VoiceCard({
    required this.voice,
    required this.displayName,
    required this.sample,
    required this.selected,
    required this.enabled,
    required this.busy,
    required this.onPreview,
    required this.onUse,
    required this.l,
  });

  final NarrationVoice voice;
  final String displayName;
  final String sample;
  final bool selected;
  final bool enabled;
  final bool busy;
  final VoidCallback onPreview;
  final VoidCallback onUse;
  final AppLocalizations l;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final languageLabel = voice.language == VoiceLanguage.hindi ? l.hindiLang : l.englishLang;
    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(displayName, style: LunaraText.sans(size: 14.4, weight: FontWeight.w600, color: p.textPrimary)),
                    const SizedBox(height: 2),
                    Text(
                      '${voice.providerLabel} · $languageLabel · ${voice.locale}',
                      style: LunaraText.sans(size: 12, color: p.textSecondary),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              LunaraBadge(
                label: voice.isOffline ? l.voiceOfflineReady : l.voiceOnline,
                tone: voice.isOffline ? LunaraBadgeTone.teal : LunaraBadgeTone.warm,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '"$sample"',
            style: LunaraText.sans(size: 12.4, color: p.textMuted, fontStyle: FontStyle.italic),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              if (voice.quality.isNotEmpty)
                _MetaPill(label: '${l.voiceQualityLabel}: ${voice.quality}'),
              if (voice.latency.isNotEmpty)
                _MetaPill(label: '${l.voiceLatencyLabel}: ${voice.latency}'),
              _MetaPill(label: '${l.voiceEngineLabel}: ${voice.engine}'),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              LunaraButton(
                label: l.voicePreview,
                small: true,
                variant: LunaraButtonVariant.secondary,
                busy: busy,
                onTap: enabled ? onPreview : null,
              ),
              LunaraButton(
                label: selected ? l.activeVoice : l.useVoice,
                small: true,
                variant: selected ? LunaraButtonVariant.primary : LunaraButtonVariant.ghost,
                onTap: enabled ? onUse : null,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MetaPill extends StatelessWidget {
  const _MetaPill({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: p.bgElevated.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(LunaraSpace.radiusXs),
        border: Border.all(color: p.borderSubtle),
      ),
      child: Text(label, style: LunaraText.sans(size: 10.6, color: p.textSecondary)),
    );
  }
}
