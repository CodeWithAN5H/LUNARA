import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/lunara_theme.dart';
import '../../core/utils/l10n_helpers.dart';
import '../../core/widgets/lunara_widgets.dart';
import '../../data/content/content_library.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../state/providers.dart';

class AffirmationsScreen extends ConsumerStatefulWidget {
  const AffirmationsScreen({super.key});

  @override
  ConsumerState<AffirmationsScreen> createState() => _AffirmationsScreenState();
}

class _AffirmationsScreenState extends ConsumerState<AffirmationsScreen> {
  final TextEditingController _affirmationController = TextEditingController();
  final TextEditingController _gratitudeController = TextEditingController();

  @override
  void dispose() {
    _affirmationController.dispose();
    _gratitudeController.dispose();
    super.dispose();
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
                title: l.affirmationsTitle,
                onBack: () => Navigator.of(context).maybePop(),
              ),

              // Add personal affirmation
              SurfaceCard(
                margin: const EdgeInsets.only(bottom: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l.addPersonalAffirmation,
                      style: LunaraText.sans(size: 13, weight: FontWeight.w600, color: p.textPrimary),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: LunaraTextField(
                            controller: _affirmationController,
                            hint: l.affirmationHint,
                            textInputAction: TextInputAction.done,
                            onSubmitted: (value) => _addAffirmation(value, l),
                          ),
                        ),
                        const SizedBox(width: 8),
                        LunaraButton(
                          label: l.add,
                          small: true,
                          onTap: () => _addAffirmation(_affirmationController.text, l),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Personal affirmations first
              for (final personal in repo.personalAffirmations)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _AffirmationCard(
                    collection: l.collectionPersonal,
                    text: personal.text,
                    favourite: repo.favouriteAffirmationIds.contains(personal.id),
                    onFavourite: () => repo.toggleFavouriteAffirmation(personal.id),
                  ),
                ),

              // Curated affirmations
              for (final item in ContentLibrary.affirmations)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _AffirmationCard(
                    collection: collectionLabel(l, item.collectionKey),
                    text: item.text(hindi),
                    favourite: repo.favouriteAffirmationIds.contains(item.id),
                    onFavourite: () => repo.toggleFavouriteAffirmation(item.id),
                  ),
                ),

              SectionHeader(title: l.gratitudePractice),
              SurfaceCard(
                margin: const EdgeInsets.only(bottom: 12),
                child: Row(
                  children: [
                    Expanded(
                      child: LunaraTextField(
                        controller: _gratitudeController,
                        hint: l.gratitudeHint,
                        textInputAction: TextInputAction.done,
                        onSubmitted: (value) => _addGratitude(value, l),
                      ),
                    ),
                    const SizedBox(width: 8),
                    LunaraButton(
                      label: l.save,
                      small: true,
                      variant: LunaraButtonVariant.secondary,
                      onTap: () => _addGratitude(_gratitudeController.text, l),
                    ),
                  ],
                ),
              ),
              if (repo.gratitudeNotes.isEmpty)
                EmptyStateCard(message: l.gratitudeHint)
              else
                for (final note in repo.gratitudeNotes)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: SurfaceCard(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(note.text, style: LunaraText.sans(size: 13.8, color: p.textPrimary, height: 1.45)),
                                const SizedBox(height: 4),
                                Text(_formatDate(note.createdAt, l), style: LunaraText.sans(size: 11.5, color: p.textMuted)),
                              ],
                            ),
                          ),
                          LunaraIconButton(
                            icon: Icons.delete_outline_rounded,
                            size: 34,
                            semanticLabel: l.delete,
                            onTap: () => repo.deleteGratitudeNote(note.id),
                          ),
                        ],
                      ),
                    ),
                  ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _addAffirmation(String value, AppLocalizations l) async {
    if (value.trim().isEmpty) return;
    await ref.read(repositoryProvider).addPersonalAffirmation(value);
    _affirmationController.clear();
    if (mounted) showLunaraToast(context, l.addAffirmationDone);
  }

  Future<void> _addGratitude(String value, AppLocalizations l) async {
    if (value.trim().isEmpty) return;
    await ref.read(repositoryProvider).addGratitudeNote(value);
    _gratitudeController.clear();
    if (mounted) showLunaraToast(context, l.gratitudeDone);
  }

  String _formatDate(DateTime date, AppLocalizations l) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final d = DateTime(date.year, date.month, date.day);
    final diff = today.difference(d).inDays;
    if (diff == 0) return 'Today';
    if (diff == 1) return 'Yesterday';
    return '${date.day}/${date.month}/${date.year}';
  }
}

class _AffirmationCard extends StatelessWidget {
  const _AffirmationCard({
    required this.collection,
    required this.text,
    required this.favourite,
    required this.onFavourite,
  });

  final String collection;
  final String text;
  final bool favourite;
  final VoidCallback onFavourite;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return SurfaceCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                EyebrowText(collection, size: 10.4),
                const SizedBox(height: 4),
                Text('"$text"', style: LunaraText.display(size: 18.9, color: p.textPrimary, height: 1.4)),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Semantics(
            button: true,
            toggled: favourite,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onFavourite,
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: favourite ? p.accentLavenderDim : p.bgElevated.withValues(alpha: 0.65),
                  border: Border.all(color: favourite ? p.accentLavender.withValues(alpha: 0.5) : p.borderSubtle),
                ),
                child: Icon(
                  favourite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                  size: 18,
                  color: favourite ? p.accentLavender : p.textSecondary,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
