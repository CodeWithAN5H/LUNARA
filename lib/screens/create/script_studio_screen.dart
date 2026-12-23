import 'dart:async';
import 'dart:math' as math;

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;

import '../../core/theme/lunara_theme.dart';
import '../../core/utils/l10n_helpers.dart';
import '../../core/widgets/lunara_widgets.dart';
import '../../data/content/content_library.dart';
import '../../data/models/models.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../services/script/document_importer.dart';
import '../../services/script/script_parser.dart';
import '../../state/providers.dart';
import '../../state/session_actions.dart';

class _SegmentEditResult {
  const _SegmentEditResult.edit({this.text, this.value}) : delete = false;
  const _SegmentEditResult.delete()
      : text = null,
        value = null,
        delete = true;
  final String? text;
  final String? value;
  final bool delete;
}

class ScriptStudioScreen extends ConsumerStatefulWidget {
  const ScriptStudioScreen({super.key});

  @override
  ConsumerState<ScriptStudioScreen> createState() => _ScriptStudioScreenState();
}

class _ScriptStudioScreenState extends ConsumerState<ScriptStudioScreen> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _scriptController = TextEditingController();

  final DocumentImporter _importer = DocumentImporter();
  List<TimelineSegment> _segments = <TimelineSegment>[];
  bool _building = false;
  bool _settingsOpen = false;
  bool _defaultsApplied = false;
  int _lastDraftRevision = 0;
  double _speed = 0.9;
  String _voiceId = '';
  String _ambienceAsset = ContentLibrary.ambRain;
  String _musicAsset = ContentLibrary.musicCalm;
  Timer? _buildTimer;
  int _selectedSegment = -1;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_defaultsApplied) {
      _defaultsApplied = true;
      final l = AppLocalizations.of(context);
      final repo = ref.read(repositoryProvider);
      _titleController.text = l.newSessionDefault;
      _scriptController.text = ContentLibrary.defaultScript;
      _speed = repo.narrationSpeed;
      _voiceId = repo.selectedVoiceId;
      _segments = ScriptParser.parse(_scriptController.text, defaultSpeed: _speed);
    }
  }

  @override
  void dispose() {
    _buildTimer?.cancel();
    _titleController.dispose();
    _descriptionController.dispose();
    _scriptController.dispose();
    super.dispose();
  }

  void _applyDraft(StudioDraft draft) {
    _titleController.text = draft.title;
    _scriptController.text = draft.script;
    _segments = ScriptParser.parse(draft.script, defaultSpeed: _speed);
    setState(() {});
  }

  void _insertCue(String tag) {
    final current = _scriptController.text.trimRight();
    _scriptController.text = current.isEmpty ? tag : '$current\n$tag';
    _reparse();
  }

  void _reparse() {
    setState(() {
      _segments = ScriptParser.parse(_scriptController.text, defaultSpeed: _speed);
    });
  }

  void _buildTimeline(AppLocalizations l) {
    setState(() => _building = true);
    _buildTimer?.cancel();
    _buildTimer = Timer(const Duration(milliseconds: 340), () {
      if (!mounted) return;
      final segments = ScriptParser.parse(_scriptController.text, defaultSpeed: _speed);
      setState(() {
        _segments = segments;
        _building = false;
      });
      showLunaraToast(context, l.timelineBuilt(segments.length));
    });
  }

  Future<void> _importDocument(AppLocalizations l) async {
    try {
      final picked = await FilePicker.pickFile(
        type: FileType.custom,
        allowedExtensions: DocumentImporter.supportedExtensions,
        dialogTitle: l.chooseFile,
      );
      if (picked == null) return;
      final bytes = await picked.xFile.readAsBytes();
      final result = await _importer.importBytes(bytes: bytes, fileName: picked.name);
      if (!result.ok) {
        if (!mounted) return;
        await _showImportError(l, result.fileName, result.error ?? l.genericError);
        return;
      }
      if (!mounted) return;
      final baseTitle = p.basenameWithoutExtension(result.fileName);
      final segments = ScriptParser.parse(result.text, defaultSpeed: _speed);
      setState(() {
        _titleController.text = baseTitle.isEmpty ? l.newSessionDefault : baseTitle;
        _scriptController.text = result.text;
        _segments = segments;
      });
      final repo = ref.read(repositoryProvider);
      await repo.addImportedScript(ImportedScript(
        id: 'script-${DateTime.now().microsecondsSinceEpoch}',
        title: _titleController.text,
        fileName: result.fileName,
        originalPath: result.originalCopyPath ?? result.fileName,
        extractedText: result.text,
        segments: segments.length,
        createdAt: DateTime.now(),
      ));
      if (mounted) {
        setState(() {});
        showLunaraToast(context, l.scriptImported);
      }
    } catch (e) {
      if (!mounted) return;
      await _showImportError(l, '', e.toString());
    }
  }

  Future<void> _showImportError(AppLocalizations l, String name, String error) async {
    final p = context.palette;
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => Dialog(
        backgroundColor: p.bgSecondary,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(LunaraSpace.radiusLg),
          side: BorderSide(color: p.borderMedium),
        ),
        child: Padding(
          padding: const EdgeInsets.all(LunaraSpace.s6),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l.importFailedTitle, style: LunaraText.display(size: 23, color: p.textPrimary)),
              const SizedBox(height: 8),
              Text(l.importFailedBody(name, error), style: LunaraText.sans(size: 13.4, color: p.textSecondary, height: 1.5)),
              const SizedBox(height: 18),
              Align(
                alignment: Alignment.centerRight,
                child: LunaraButton(
                  label: l.understood,
                  small: true,
                  onTap: () => Navigator.of(dialogContext).pop(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _preview(AppLocalizations l) {
    if (_scriptController.text.trim().isEmpty) {
      showLunaraToast(context, l.emptyScript);
      return;
    }
    final title = _titleController.text.trim().isEmpty ? l.untitledScript : _titleController.text.trim();
    final req = PlaybackRequest(
      id: 'studio-preview',
      title: title,
      category: l.savedCustom,
      description: l.sessionPreview,
      background: ContentLibrary.bgMidnight,
      ambienceAsset: _ambienceAsset,
      musicAsset: _musicAsset,
      script: _scriptController.text,
      totalSeconds: 0,
      voiceSpeed: _speed,
      voiceId: _voiceId.isEmpty ? null : _voiceId,
      isCustom: true,
    );
    openRequest(context, request: req);
  }

  Future<void> _saveSession(AppLocalizations l) async {
    if (_scriptController.text.trim().isEmpty) {
      showLunaraToast(context, l.emptyScript);
      return;
    }
    final title = _titleController.text.trim().isEmpty ? l.untitledScript : _titleController.text.trim();
    final segments = ScriptParser.parse(_scriptController.text, defaultSpeed: _speed);
    final timeline = ScriptParser.build(segments);
    final minutes = math.max(1, (timeline.totalDurationSeconds / 60).ceil());
    final session = CustomSession(
      id: 'custom-${DateTime.now().microsecondsSinceEpoch}',
      title: title,
      description: _descriptionController.text.trim(),
      script: _scriptController.text,
      voiceId: _voiceId,
      speed: _speed,
      ambienceAsset: _ambienceAsset,
      musicAsset: _musicAsset,
      backgroundAsset: ContentLibrary.bgMidnight,
      durationMin: minutes,
      createdAt: DateTime.now(),
    );
    await ref.read(repositoryProvider).saveCustomSession(session);
    if (mounted) showLunaraToast(context, l.savedCustomSession);
  }

  Future<void> _editSegment(int index, AppLocalizations l) async {
    if (index < 0 || index >= _segments.length) return;
    final seg = _segments[index];
    final textController = TextEditingController(text: seg.isNarration ? seg.text : '');
    final valueController = TextEditingController(text: seg.value);
    setState(() => _selectedSegment = index);

    final result = await showLunaraSheet<_SegmentEditResult>(
      context: context,
      builder: (sheetContext) {
        final p = sheetContext.palette;
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l.editSegment, style: LunaraText.display(size: 23, color: p.textPrimary)),
            const SizedBox(height: 4),
            LunaraBadge(label: seg.tag, tone: _badgeToneFor(seg.type)),
            const SizedBox(height: 14),
            Text(l.narrationLine, style: LunaraText.sans(size: 12.5, color: p.textSecondary)),
            const SizedBox(height: 4),
            LunaraTextField(
              controller: textController,
              maxLines: 3,
              hint: seg.isNarration ? l.narrationLine : '—',
            ),
            const SizedBox(height: 12),
            Text(l.durationValue, style: LunaraText.sans(size: 12.5, color: p.textSecondary)),
            const SizedBox(height: 4),
            LunaraTextField(controller: valueController, hint: l.durationHint),
            const SizedBox(height: 16),
            Row(
              children: [
                LunaraButton(
                  label: l.deleteSegment,
                  small: true,
                  variant: LunaraButtonVariant.danger,
                  onTap: () => Navigator.of(sheetContext).pop(const _SegmentEditResult.delete()),
                ),
                const Spacer(),
                LunaraButton(
                  label: l.cancel,
                  small: true,
                  variant: LunaraButtonVariant.secondary,
                  onTap: () => Navigator.of(sheetContext).pop(),
                ),
                const SizedBox(width: 8),
                LunaraButton(
                  label: l.apply,
                  small: true,
                  onTap: () => Navigator.of(sheetContext).pop(
                    _SegmentEditResult.edit(
                      text: textController.text.trim(),
                      value: valueController.text.trim(),
                    ),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );

    if (result == null || !mounted) return;
    setState(() {
      if (result.delete) {
        _segments.removeAt(index);
        _selectedSegment = -1;
      } else {
        var updated = seg;
        if (seg.isNarration && (result.text ?? '').isNotEmpty) {
          updated = updated.copyWith(text: result.text);
        }
        final newValue = result.value ?? seg.value;
        if (newValue.isNotEmpty) {
          double duration;
          if (seg.isNarration) {
            duration = ScriptParser.parseSeconds(newValue, fallback: seg.duration).clamp(1.0, 300.0);
          } else if (seg.type == SegmentType.sound || seg.type == SegmentType.speed || seg.type == SegmentType.repeat) {
            duration = 0;
          } else {
            duration = ScriptParser.parseSeconds(newValue, fallback: seg.duration).clamp(0.5, 900.0);
          }
          updated = updated.copyWith(value: newValue, duration: duration);
        }
        _segments[index] = updated;
      }
      _scriptController.text = ScriptParser.serialize(_segments);
    });
    if (!result.delete) showLunaraToast(context, l.segmentUpdated);
  }

  LunaraBadgeTone _badgeToneFor(SegmentType type) {
    return switch (type) {
      SegmentType.narration => LunaraBadgeTone.primary,
      SegmentType.pause => LunaraBadgeTone.teal,
      SegmentType.breathe => LunaraBadgeTone.success,
      SegmentType.sound => LunaraBadgeTone.lavender,
      SegmentType.wait => LunaraBadgeTone.teal,
      SegmentType.speed => LunaraBadgeTone.warm,
      SegmentType.repeat => LunaraBadgeTone.warm,
    };
  }

  Color _colorFor(SegmentType type, LunaraPalette p) {
    return switch (type) {
      SegmentType.narration => p.accentPrimary,
      SegmentType.pause => p.accentSecondary,
      SegmentType.breathe => p.success,
      SegmentType.sound => p.accentLavender,
      SegmentType.wait => p.accentSecondary,
      SegmentType.speed => p.accentWarm,
      SegmentType.repeat => p.accentWarm,
    };
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final l = AppLocalizations.of(context);
    final repo = ref.watch(repositoryProvider);
    final tts = ref.watch(androidTtsProvider);

    ref.listen<StudioDraft>(studioDraftProvider, (previous, next) {
      if (next.revision != _lastDraftRevision) {
        _lastDraftRevision = next.revision;
        _applyDraft(next);
      }
    });

    final totalMinutes = math.max(1, (ScriptParser.build(_segments).totalDurationSeconds / 60).ceil());
    final voices = tts.voices.take(5).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(LunaraSpace.s4, LunaraSpace.s5, LunaraSpace.s4, LunaraSpace.s6),
      children: [
        ScreenHeader(
          eyebrow: l.signatureFeature,
          title: l.scriptStudio,
          trailing: LunaraButton(
            label: l.import,
            small: true,
            variant: LunaraButtonVariant.secondary,
            icon: Icons.file_upload_outlined,
            onTap: () => _importDocument(l),
          ),
        ),

        // Editor card
        SurfaceCard(
          margin: const EdgeInsets.only(bottom: 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l.sessionTitle, style: LunaraText.sans(size: 12.2, color: p.textSecondary)),
              const SizedBox(height: 6),
              LunaraTextField(controller: _titleController),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: Text(l.scriptLabel, style: LunaraText.sans(size: 12.2, color: p.textSecondary)),
                  ),
                  const SizedBox(width: 8),
                  LunaraBadge(label: l.deviceNarration, tone: LunaraBadgeTone.warm),
                ],
              ),
              const SizedBox(height: 6),
              LunaraTextField(
                controller: _scriptController,
                maxLines: 7,
                monospace: true,
                onChanged: (_) => _reparse(),
              ),
              const SizedBox(height: 10),
              SizedBox(
                height: 34,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    for (final tag in const [
                      '[PAUSE: 10s]',
                      '[BREATHE: 4s]',
                      '[WAIT: 30s]',
                      '[REPEAT: 3]',
                      '[SOUND: rain]',
                      '[SPEED: slow]',
                    ])
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: LunaraChip(label: '+ $tag', onTap: () => _insertCue(tag)),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  LunaraButton(label: l.buildTimeline, small: true, onTap: () => _buildTimeline(l)),
                  LunaraButton(
                    label: l.preview,
                    small: true,
                    variant: LunaraButtonVariant.secondary,
                    onTap: () => _preview(l),
                  ),
                  LunaraButton(
                    label: l.saveSession,
                    small: true,
                    variant: LunaraButtonVariant.ghost,
                    onTap: () => _saveSession(l),
                  ),
                ],
              ),

              // Custom session settings
              const SizedBox(height: 12),
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => setState(() => _settingsOpen = !_settingsOpen),
                child: Row(
                  children: [
                    EyebrowText(l.customSettings, size: 10.6),
                    const SizedBox(width: 6),
                    Icon(_settingsOpen ? Icons.expand_less_rounded : Icons.expand_more_rounded, size: 16, color: p.accentSecondary),
                    const Spacer(),
                    Text(
                      '$totalMinutes ${l.minUnit}',
                      style: LunaraText.sans(size: 11.6, color: p.textMuted),
                    ),
                  ],
                ),
              ),
              AnimatedCrossFade(
                duration: LunaraSpace.mid,
                sizeCurve: LunaraSpace.calm,
                crossFadeState: _settingsOpen ? CrossFadeState.showSecond : CrossFadeState.showFirst,
                firstChild: const SizedBox(width: double.infinity),
                secondChild: Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l.sessionDescription, style: LunaraText.sans(size: 12.2, color: p.textSecondary)),
                      const SizedBox(height: 6),
                      LunaraTextField(controller: _descriptionController, maxLines: 2),
                      const SizedBox(height: 12),
                      Text(l.voiceLabel, style: LunaraText.sans(size: 12.2, color: p.textSecondary)),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          LunaraChip(
                            label: l.voiceDefaultOption,
                            active: _voiceId.isEmpty,
                            onTap: () => setState(() => _voiceId = ''),
                          ),
                          for (final v in voices)
                            LunaraChip(
                              label: v.rawName.isEmpty ? l.defaultVoiceName : '${v.rawName} (${v.locale})',
                              active: _voiceId == v.id,
                              onTap: () => setState(() => _voiceId = v.id),
                            ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        '${l.speedLabel}: ${_speed.toStringAsFixed(2)}x',
                        style: LunaraText.sans(size: 12.2, color: p.textSecondary),
                      ),
                      LunaraProgressSlider(
                        value: _speed,
                        min: 0.6,
                        max: 1.2,
                        onChanged: (v) => setState(() => _speed = v),
                      ),
                      Text(l.ambienceLabel, style: LunaraText.sans(size: 12.2, color: p.textSecondary)),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final opt in ContentLibrary.ambienceOptions)
                            LunaraChip(
                              label: assetLabel(l, opt.asset),
                              active: _ambienceAsset == opt.asset,
                              onTap: () => setState(() => _ambienceAsset = opt.asset),
                            ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(l.musicLabel, style: LunaraText.sans(size: 12.2, color: p.textSecondary)),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final opt in ContentLibrary.musicOptions)
                            LunaraChip(
                              label: assetLabel(l, opt.asset),
                              active: _musicAsset == opt.asset,
                              onTap: () => setState(() => _musicAsset = opt.asset),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),

        // Timeline header
        SectionHeader(
          title: l.editableTimeline,
          topSpacing: 10,
          actionLabel: l.tapEditSegment,
          onAction: null,
        ),
        if (_building)
          const Column(
            children: [
              SkeletonBlock(height: 54),
              SizedBox(height: 8),
              SkeletonBlock(height: 54),
            ],
          )
        else if (_segments.isEmpty)
          EmptyStateCard(message: l.emptyScript)
        else
          for (int i = 0; i < _segments.length; i++) _buildSegmentCard(i, l, p, repo),
        if (repo.importedScripts.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(l.importOriginalPreserved, style: LunaraText.sans(size: 11.5, color: p.textMuted)),
        ],
      ],
    );
  }

  Widget _buildSegmentCard(int index, AppLocalizations l, LunaraPalette p, dynamic repo) {
    final seg = _segments[index];
    final selected = _selectedSegment == index;
    final color = _colorFor(seg.type, p);
    final value = seg.value.isEmpty ? '${seg.duration.ceil()}s' : seg.value;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: PressableScale(
        scale: 0.99,
        onTap: () => _editSegment(index, l),
        child: AnimatedContainer(
          duration: LunaraSpace.fast,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: selected ? p.bgElevated : p.bgSecondary,
            borderRadius: BorderRadius.circular(LunaraSpace.radiusSm),
            border: Border.all(color: selected ? p.accentPrimary : p.borderSubtle),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(LunaraSpace.radiusXs),
                ),
                child: Text(
                  seg.tag,
                  style: LunaraText.mono(size: 11.2, weight: FontWeight.w600, color: color),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      seg.isNarration ? seg.text : '${seg.tag} · ${seg.value}',
                      style: LunaraText.sans(size: 13.4, color: p.textPrimary, height: 1.45),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      l.segmentN(index + 1, value),
                      style: LunaraText.sans(size: 11.5, color: p.textMuted),
                    ),
                  ],
                ),
              ),
              LunaraButton(
                label: l.edit,
                small: true,
                variant: LunaraButtonVariant.ghost,
                onTap: () => _editSegment(index, l),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

