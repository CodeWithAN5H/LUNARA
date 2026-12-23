import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/lunara_theme.dart';
import '../../core/utils/l10n_helpers.dart';
import '../../core/widgets/lunara_widgets.dart';
import '../../data/content/content_library.dart';
import '../../data/models/models.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../state/providers.dart';
import '../../state/session_actions.dart';

class ExploreScreen extends ConsumerStatefulWidget {
  const ExploreScreen({super.key});

  @override
  ConsumerState<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends ConsumerState<ExploreScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _category = 'all';
  String _query = '';
  bool _loading = true;
  Timer? _loadTimer;

  @override
  void initState() {
    super.initState();
    _loadTimer = Timer(const Duration(milliseconds: 340), () {
      if (mounted) setState(() => _loading = false);
    });
  }

  @override
  void dispose() {
    _loadTimer?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final l = AppLocalizations.of(context);
    final repo = ref.watch(repositoryProvider);
    final hindi = repo.language == 'hi';
    final q = _query.trim().toLowerCase();

    // Build visible sessions.
    final sessions = <ContentItem>[];
    for (final s in ContentLibrary.sessions) {
      final catOk = _category == 'all' || s.category == _category;
      if (!catOk) continue;
      final haystack = [
        s.titleEn,
        s.titleHi,
        s.descriptionEn,
        s.descriptionHi,
        s.category,
        categoryLabel(l, s.category),
        s.ambienceEn,
        s.ambienceHi,
        ...s.tags,
      ].join(' ').toLowerCase();
      if (q.isNotEmpty && !haystack.contains(q)) continue;
      sessions.add(ContentItem.session(s));
    }

    // Custom sessions appear in the "all" view or when matching a search.
    if (_category == 'all') {
      for (final c in repo.customSessions) {
        final haystack = '${c.title} ${c.description} ${l.savedCustom}'.toLowerCase();
        if (q.isNotEmpty && !haystack.contains(q)) continue;
        sessions.insert(0, ContentItem.custom(c));
      }
    }

    // Visualizations.
    final visualizations = <ContentItem>[];
    final showVisualizations = _category == 'all' || _category == 'visualization';
    if (showVisualizations) {
      for (final v in ContentLibrary.visualizations) {
        final haystack = [
          v.titleEn,
          v.titleHi,
          v.promptEn,
          v.promptHi,
          visualizationTypeLabel(l, v.typeKey),
          l.catVisualization,
        ].join(' ').toLowerCase();
        if (q.isNotEmpty && !haystack.contains(q)) continue;
        visualizations.add(ContentItem.visualization(v));
      }
    }

    final isEmpty = sessions.isEmpty && visualizations.isEmpty;

    return ListView(
      padding: const EdgeInsets.fromLTRB(LunaraSpace.s4, LunaraSpace.s5, LunaraSpace.s4, LunaraSpace.s6),
      children: [
        ScreenHeader(
          title: l.exploreTitle,
          trailing: LunaraButton(
            label: l.catVisualization,
            small: true,
            variant: LunaraButtonVariant.secondary,
            onTap: () => context.push('/visualization'),
          ),
        ),

        // Search
        Padding(
          padding: const EdgeInsets.only(bottom: LunaraSpace.s4),
          child: LunaraTextField(
            controller: _searchController,
            hint: l.searchHint,
            prefixIcon: Icons.search_rounded,
            textInputAction: TextInputAction.search,
            onChanged: (value) => setState(() => _query = value),
          ),
        ),

        // Featured collections
        Row(
          children: [
            Expanded(
              child: SurfaceCard(
                padding: const EdgeInsets.all(14),
                onTap: () => context.push('/visualization'),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    LunaraBadge(label: l.badgeGuided, tone: LunaraBadgeTone.lavender),
                    const SizedBox(height: 8),
                    Text(l.featuredVisualization, style: LunaraText.sans(size: 14.4, weight: FontWeight.w600, color: p.textPrimary)),
                    const SizedBox(height: 2),
                    Text(l.featuredVisualizationSub, style: LunaraText.sans(size: 11.8, color: p.textSecondary)),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: SurfaceCard(
                padding: const EdgeInsets.all(14),
                onTap: () => context.push('/affirmations'),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    LunaraBadge(label: l.badgeDaily, tone: LunaraBadgeTone.teal),
                    const SizedBox(height: 8),
                    Text(l.featuredAffirmations, style: LunaraText.sans(size: 14.4, weight: FontWeight.w600, color: p.textPrimary)),
                    const SizedBox(height: 2),
                    Text(l.featuredAffirmationsSub, style: LunaraText.sans(size: 11.8, color: p.textSecondary)),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: LunaraSpace.s4),

        // Categories
        SizedBox(
          height: 36,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: ContentLibrary.categories.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (context, i) {
              final c = ContentLibrary.categories[i];
              return LunaraChip(
                label: _categoryLabel(l, c.labelKey),
                active: _category == c.id,
                onTap: () => setState(() => _category = c.id),
              );
            },
          ),
        ),
        const SizedBox(height: LunaraSpace.s4),

        // Content list with a brief skeleton loading state
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 260),
          child: _loading
              ? const Column(
                  key: ValueKey('skeleton'),
                  children: [
                    SkeletonBlock(height: 92),
                    SizedBox(height: 10),
                    SkeletonBlock(height: 92),
                    SizedBox(height: 10),
                    SkeletonBlock(height: 92),
                  ],
                )
              : isEmpty
                  ? SurfaceCard(
                      key: const ValueKey('empty'),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 28),
                      child: Column(
                        children: [
                          Text(
                            q.isNotEmpty ? l.noResults(_query) : l.categoryEmpty,
                            textAlign: TextAlign.center,
                            style: LunaraText.sans(size: 14, color: p.textSecondary),
                          ),
                          const SizedBox(height: 12),
                          LunaraButton(
                            label: l.resetFilters,
                            small: true,
                            variant: LunaraButtonVariant.secondary,
                            onTap: () {
                              _searchController.clear();
                              setState(() {
                                _query = '';
                                _category = 'all';
                              });
                            },
                          ),
                        ],
                      ),
                    )
                  : Column(
                      key: const ValueKey('content'),
                      children: [
                        for (final item in sessions)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: _buildSessionCard(item, l, hindi, context, ref),
                          ),
                        for (final item in visualizations)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: _buildVisualizationCard(item, l, hindi, context, ref),
                          ),
                      ],
                    ),
        ),
      ],
    );
  }

  String _categoryLabel(AppLocalizations l, String key) {
    return switch (key) {
      'catAll' => l.catAll,
      'catMeditation' => l.catMeditation,
      'catMindfulness' => l.catMindfulness,
      'catBreathing' => l.catBreathing,
      'catStressRelief' => l.catStressRelief,
      'catRelaxation' => l.catRelaxation,
      'catSleep' => l.catSleep,
      'catVisualization' => l.catVisualization,
      'catManifestation' => l.catManifestation,
      'catAffirmations' => l.catAffirmations,
      'catGratitude' => l.catGratitude,
      _ => key,
    };
  }

  Widget _buildSessionCard(ContentItem item, AppLocalizations l, bool hindi, BuildContext context, WidgetRef ref) {
    if (item.session != null) {
      final s = item.session!;
      return SessionCard(
        title: s.title(hindi),
        category: categoryLabel(l, s.category),
        minutes: s.durationMin,
        backgroundAsset: s.background,
        ambience: s.ambience(hindi),
        onTap: () => openContentSession(context, ref, s),
      );
    }
    final c = item.custom!;
    return SessionCard(
      title: c.title,
      category: l.savedCustom,
      minutes: c.durationMin,
      backgroundAsset: c.backgroundAsset,
      ambience: c.description,
      onTap: () => openCustomSession(context, ref, c),
    );
  }

  Widget _buildVisualizationCard(ContentItem item, AppLocalizations l, bool hindi, BuildContext context, WidgetRef ref) {
    final v = item.visualization!;
    return HeroCard(
      backgroundAsset: v.background,
      badge: visualizationTypeLabel(l, v.typeKey),
      badgeTone: LunaraBadgeTone.lavender,
      title: v.title(hindi),
      subtitle: '${v.durationMin} min · ${v.prompt(hindi)}',
      minHeight: 164,
      onTap: () => context.push('/visualization', extra: v.id),
    );
  }
}

class ContentItem {
  const ContentItem.session(this.session) : custom = null, visualization = null;
  const ContentItem.custom(this.custom) : session = null, visualization = null;
  const ContentItem.visualization(this.visualization) : session = null, custom = null;

  final ContentSession? session;
  final CustomSession? custom;
  final VisualizationItem? visualization;
}
