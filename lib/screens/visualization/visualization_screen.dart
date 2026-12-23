import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/lunara_theme.dart';
import '../../core/utils/l10n_helpers.dart';
import '../../core/widgets/lunara_widgets.dart';
import '../../data/content/content_library.dart';
import '../../data/models/models.dart';
import '../../data/repositories/lunara_repository.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../state/providers.dart';
import '../../state/session_actions.dart';

class VisualizationScreen extends ConsumerStatefulWidget {
  const VisualizationScreen({super.key, this.initialVisualizationId});

  final String? initialVisualizationId;

  @override
  ConsumerState<VisualizationScreen> createState() => _VisualizationScreenState();
}

class _VisualizationScreenState extends ConsumerState<VisualizationScreen> {
  VisualizationItem? _active;
  final TextEditingController _customPromptController = TextEditingController();
  final TextEditingController _customTitleController = TextEditingController();
  int _customMinutes = 10;

  @override
  void initState() {
    super.initState();
    if (widget.initialVisualizationId != null) {
      for (final v in ContentLibrary.visualizations) {
        if (v.id == widget.initialVisualizationId) _active = v;
      }
    }
  }

  @override
  void dispose() {
    _customPromptController.dispose();
    _customTitleController.dispose();
    super.dispose();
  }

  PlaybackRequest _requestForVisualization(VisualizationItem v, AppLocalizations l, LunaraRepository repo) {
    return playbackFromVisualization(
      v,
      hindi: repo.language == 'hi',
      speed: repo.narrationSpeed,
      categoryLabel: l.catVisualization,
      typeLabel: visualizationTypeLabel(l, v.typeKey),
      voiceId: repo.selectedVoiceId.isEmpty ? null : repo.selectedVoiceId,
    );
  }

  Future<void> _saveCustomVisualization(VisualizationItem v, AppLocalizations l, LunaraRepository repo) async {
    final prompt = _customPromptController.text.trim();
    if (prompt.isEmpty) return;
    final title = _customTitleController.text.trim().isEmpty ? l.customVisualizationTitle : _customTitleController.text.trim();
    final lines = [prompt, ...v.lines(repo.language == 'hi')];
    final script = ContentLibrary.scriptForLines(lines);
    final session = CustomSession(
      id: 'custom-vis-${DateTime.now().microsecondsSinceEpoch}',
      title: title,
      description: l.customSessionTitle,
      script: script,
      voiceId: repo.selectedVoiceId,
      speed: repo.narrationSpeed,
      ambienceAsset: ContentLibrary.ambOcean,
      musicAsset: ContentLibrary.musicNight,
      backgroundAsset: ContentLibrary.bgMidnight,
      durationMin: _customMinutes,
      createdAt: DateTime.now(),
    );
    await repo.saveCustomSession(session);
    if (mounted) showLunaraToast(context, l.customVisualizationSaved);
  }

  void _playCustomVisualization(VisualizationItem v, AppLocalizations l, LunaraRepository repo) {
    final prompt = _customPromptController.text.trim();
    if (prompt.isEmpty) {
      showLunaraToast(context, l.visualizationPromptLabel);
      return;
    }
    final title = _customTitleController.text.trim().isEmpty ? l.customVisualizationTitle : _customTitleController.text.trim();
    final lines = [prompt, ...v.lines(repo.language == 'hi')];
    final req = PlaybackRequest(
      id: 'custom-vis-preview-${DateTime.now().millisecondsSinceEpoch}',
      title: title,
      category: l.catVisualization,
      description: l.customSessionTitle,
      background: ContentLibrary.bgMidnight,
      ambienceAsset: ContentLibrary.ambOcean,
      musicAsset: ContentLibrary.musicNight,
      script: ContentLibrary.scriptForLines(lines),
      totalSeconds: _customMinutes * 60,
      voiceSpeed: repo.narrationSpeed,
      voiceId: repo.selectedVoiceId.isEmpty ? null : repo.selectedVoiceId,
      isCustom: true,
    );
    openRequest(context, request: req);
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final l = AppLocalizations.of(context);
    final repo = ref.watch(repositoryProvider);
    final hindi = repo.language == 'hi';

    return Scaffold(
      backgroundColor: p.bgPrimary,
      body: AmbientBackdrop(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(LunaraSpace.s4, LunaraSpace.s5, LunaraSpace.s4, LunaraSpace.s8),
            children: [
              ScreenHeader(
                title: l.visualizationTitle,
                onBack: () => Navigator.of(context).maybePop(),
              ),

              // Active stage
              AnimatedSize(
                duration: LunaraSpace.mid,
                curve: LunaraSpace.calm,
                child: _active == null
                    ? const SizedBox(width: double.infinity)
                    : Padding(
                        padding: const EdgeInsets.only(bottom: 18),
                        child: HeroCard(
                          backgroundAsset: _active!.background,
                          badge: visualizationTypeLabel(l, _active!.typeKey),
                          badgeTone: LunaraBadgeTone.lavender,
                          title: _active!.title(hindi),
                          subtitle: _active!.prompt(hindi),
                          minHeight: 220,
                          primaryLabel: l.beginVisualization(_active!.durationMin),
                          onPrimary: () => openRequest(context, request: _requestForVisualization(_active!, l, repo)),
                        ),
                      ),
              ),

              // Custom visualization builder
              SectionHeader(title: l.customVisualization, topSpacing: LunaraSpace.s2),
              SurfaceCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l.visualizationPromptLabel,
                      style: LunaraText.sans(size: 12.5, color: p.textSecondary),
                    ),
                    const SizedBox(height: 8),
                    LunaraTextField(
                      controller: _customPromptController,
                      hint: l.customVisualizationHint,
                      maxLines: 3,
                    ),
                    const SizedBox(height: 10),
                    LunaraTextField(
                      controller: _customTitleController,
                      hint: l.customVisualizationTitle,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      '${l.durationLabel}: $_customMinutes ${l.minUnit}',
                      style: LunaraText.sans(size: 12.5, color: p.textSecondary),
                    ),
                    const SizedBox(height: 4),
                    Wrap(
                      spacing: 8,
                      children: [
                        for (final m in [5, 10, 15])
                          LunaraChip(
                            label: '$m ${l.minUnit}',
                            active: _customMinutes == m,
                            onTap: () => setState(() => _customMinutes = m),
                          ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        LunaraButton(
                          label: l.beginSession,
                          small: true,
                          onTap: () {
                            final base = _active ?? ContentLibrary.visualizations[2];
                            _playCustomVisualization(base, l, repo);
                          },
                        ),
                        LunaraButton(
                          label: l.save,
                          small: true,
                          variant: LunaraButtonVariant.secondary,
                          onTap: () {
                            final base = _active ?? ContentLibrary.visualizations[2];
                            _saveCustomVisualization(base, l, repo);
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              SectionHeader(title: l.guidedSpaces),
              for (final v in ContentLibrary.visualizations)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: HeroCard(
                    backgroundAsset: v.background,
                    badge: visualizationTypeLabel(l, v.typeKey),
                    badgeTone: LunaraBadgeTone.lavender,
                    title: v.title(hindi),
                    subtitle: v.prompt(hindi),
                    minHeight: 164,
                    onTap: () => setState(() => _active = v),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
