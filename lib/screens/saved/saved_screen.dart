import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/lunara_theme.dart';
import '../../core/utils/l10n_helpers.dart';
import '../../core/widgets/lunara_widgets.dart';
import '../../data/content/content_library.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../state/providers.dart';
import '../../state/session_actions.dart';

class SavedScreen extends ConsumerStatefulWidget {
  const SavedScreen({super.key});

  @override
  ConsumerState<SavedScreen> createState() => _SavedScreenState();
}

class _SavedScreenState extends ConsumerState<SavedScreen> {
  String _tab = 'meditations';

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final l = AppLocalizations.of(context);
    final repo = ref.watch(repositoryProvider);
    final tts = ref.watch(androidTtsProvider);
    final hindi = repo.language == 'hi';

    final savedBuiltIn = ContentLibrary.sessions.where((s) => repo.savedSessionIds.contains(s.id)).toList();
    final savedAffirmations = <({String collection, String text})>[
      for (final a in repo.personalAffirmations)
        if (repo.favouriteAffirmationIds.contains(a.id)) (collection: l.collectionPersonal, text: a.text),
      for (final a in ContentLibrary.affirmations)
        if (repo.favouriteAffirmationIds.contains(a.id)) (collection: collectionLabel(l, a.collectionKey), text: a.text(hindi)),
    ];
    final offlineDeviceVoices = tts.voices.where((v) => v.isOffline).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(LunaraSpace.s4, LunaraSpace.s5, LunaraSpace.s4, LunaraSpace.s6),
      children: [
        ScreenHeader(title: l.savedTitle),
        SizedBox(
          height: 36,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              for (final entry in [
                (id: 'meditations', label: l.savedMeditations),
                (id: 'affirmations', label: l.savedAffirmations),
                (id: 'custom', label: l.savedCustom),
                (id: 'scripts', label: l.savedScripts),
                (id: 'downloads', label: l.savedDownloads),
              ]) ...[
                LunaraChip(
                  label: entry.label,
                  active: _tab == entry.id,
                  onTap: () => setState(() => _tab = entry.id),
                ),
                const SizedBox(width: 8),
              ],
            ],
          ),
        ),
        const SizedBox(height: LunaraSpace.s4),

        if (_tab == 'meditations') ...[
          if (savedBuiltIn.isEmpty)
            EmptyStateCard(message: l.emptySavedMeditations)
          else
            for (final s in savedBuiltIn)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: SessionCard(
                  title: s.title(hindi),
                  category: categoryLabel(l, s.category),
                  minutes: s.durationMin,
                  backgroundAsset: s.background,
                  ambience: s.ambience(hindi),
                  onTap: () => openContentSession(context, ref, s),
                ),
              ),
        ],

        if (_tab == 'affirmations') ...[
          if (savedAffirmations.isEmpty)
            EmptyStateCard(message: l.emptySavedAffirmations)
          else
            for (final a in savedAffirmations)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: SurfaceCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      EyebrowText(a.collection, size: 10.4),
                      const SizedBox(height: 4),
                      Text('"${a.text}"', style: LunaraText.display(size: 18, color: p.textPrimary, height: 1.4)),
                    ],
                  ),
                ),
              ),
        ],

        if (_tab == 'custom') ...[
          if (repo.customSessions.isEmpty)
            EmptyStateCard(message: l.emptySavedCustom)
          else
            for (final c in repo.customSessions)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Column(
                  children: [
                    SessionCard(
                      title: c.title,
                      category: l.savedCustom,
                      minutes: c.durationMin,
                      backgroundAsset: c.backgroundAsset,
                      ambience: c.description.isEmpty ? null : c.description,
                      onTap: () => openCustomSession(context, ref, c),
                    ),
                    const SizedBox(height: 4),
                    Align(
                      alignment: Alignment.centerRight,
                      child: LunaraButton(
                        label: l.delete,
                        small: true,
                        variant: LunaraButtonVariant.ghost,
                        onTap: () async {
                          final ok = await showLunaraConfirmDialog(
                            context: context,
                            title: l.delete,
                            body: c.title,
                            confirmLabel: l.delete,
                            cancelLabel: l.cancel,
                            destructive: true,
                          );
                          if (ok == true) await repo.deleteCustomSession(c.id);
                        },
                      ),
                    ),
                  ],
                ),
              ),
        ],

        if (_tab == 'scripts') ...[
          if (repo.importedScripts.isEmpty)
            EmptyStateCard(message: l.emptySavedScripts)
          else
            for (final s in repo.importedScripts)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: SurfaceCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(s.title, style: LunaraText.sans(size: 14, weight: FontWeight.w600, color: p.textPrimary)),
                      const SizedBox(height: 4),
                      Text(
                        l.importedMeta(s.segments, s.fileName),
                        style: LunaraText.sans(size: 12, color: p.textSecondary),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        l.importOriginalPreserved,
                        style: LunaraText.sans(size: 11.6, color: p.textMuted),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          LunaraButton(
                            label: l.openInStudio,
                            small: true,
                            variant: LunaraButtonVariant.secondary,
                            onTap: () {
                              ref.read(studioDraftProvider.notifier).load(title: s.title, script: s.extractedText);
                              ref.read(shellTabProvider.notifier).select(ShellTab.create);
                            },
                          ),
                          LunaraButton(
                            label: l.delete,
                            small: true,
                            variant: LunaraButtonVariant.ghost,
                            onTap: () => repo.deleteImportedScript(s.id),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
        ],

        if (_tab == 'downloads') ...[
          if (offlineDeviceVoices.isEmpty)
            EmptyStateCard(message: l.emptyDownloads)
          else
            for (final v in offlineDeviceVoices)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: SurfaceCard(
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              v.rawName.isEmpty ? l.defaultVoiceName : v.rawName,
                              style: LunaraText.sans(size: 13.8, weight: FontWeight.w600, color: p.textPrimary),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${v.providerLabel} · ${v.locale}',
                              style: LunaraText.sans(size: 11.8, color: p.textSecondary),
                            ),
                          ],
                        ),
                      ),
                      LunaraBadge(label: l.voiceOfflineReady, tone: LunaraBadgeTone.teal),
                    ],
                  ),
                ),
              ),
          const SizedBox(height: 8),
          Text(l.voicePacksBody, style: LunaraText.sans(size: 12.2, color: p.textSecondary, height: 1.5)),
        ],
      ],
    );
  }
}
