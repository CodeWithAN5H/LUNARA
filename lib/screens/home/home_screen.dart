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

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    final l = AppLocalizations.of(context);
    final repo = ref.watch(repositoryProvider);
    final hindi = repo.language == 'hi';

    final hour = DateTime.now().hour;
    final greetingKey = hour < 12
        ? l.greetingMorning(repo.profileName)
        : hour < 17
            ? l.greetingAfternoon(repo.profileName)
            : l.greetingEvening(repo.profileName);

    final recommended = ContentLibrary.recommendedForMood(repo.mood);
    final hero = recommended.isNotEmpty ? recommended.first : ContentLibrary.sessions.first;
    final lastRequest = lastSessionRequest(repo, l);
    final affirmation = ContentLibrary.affirmations[DateTime.now().day % ContentLibrary.affirmations.length];
    final historySlice = repo.history.take(3).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(LunaraSpace.s4, LunaraSpace.s5, LunaraSpace.s4, LunaraSpace.s6),
      children: [
        // Header
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      SizedBox(
                        width: 24,
                        height: 24,
                        child: Image.asset('assets/ui/logo/lunara-icon.png'),
                      ),
                      const SizedBox(width: 8),
                      EyebrowText(l.appName),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(greetingKey, style: LunaraText.display(size: 29.6, color: p.textPrimary, height: 1.15)),
                  const SizedBox(height: 4),
                  Text(l.greetingSubtitle, style: LunaraText.sans(size: 13.4, color: p.textSecondary)),
                ],
              ),
            ),
            const SizedBox(width: 8),
            LunaraIconButton(
              icon: Icons.person_outline_rounded,
              semanticLabel: l.navProfile,
              onTap: () => ref.read(shellTabProvider.notifier).select(ShellTab.profile),
            ),
          ],
        ),

        // Optional mood check-in
        const SizedBox(height: LunaraSpace.s5),
        Text(l.moodPrompt, style: LunaraText.sans(size: 13, color: p.textSecondary)),
        const SizedBox(height: 8),
        SizedBox(
          height: 62,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: ContentLibrary.moods.length,
            separatorBuilder: (_, _) => const SizedBox(width: 6),
            itemBuilder: (context, i) {
              final mood = ContentLibrary.moods[i];
              final active = repo.mood == mood.id;
              return PressableScale(
                scale: 0.96,
                onTap: () async {
                  await repo.setMood(active ? null : mood.id);
                  if (context.mounted) showLunaraToast(context, l.moodCheckInDone);
                },
                child: AnimatedContainer(
                  duration: LunaraSpace.fast,
                  curve: LunaraSpace.calm,
                  width: 72,
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 9),
                  decoration: BoxDecoration(
                    color: active ? p.accentPrimaryDim : p.bgSecondary,
                    borderRadius: BorderRadius.circular(LunaraSpace.radiusSm),
                    border: Border.all(
                      color: active ? p.accentPrimary.withValues(alpha: 0.48) : p.borderSubtle,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(mood.glyph, style: LunaraText.sans(size: 16, color: active ? p.accentPrimary : p.textSecondary)),
                      const SizedBox(height: 4),
                      Text(
                        moodLabel(l, mood.labelKey),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: LunaraText.sans(
                          size: 11.2,
                          weight: active ? FontWeight.w600 : FontWeight.w400,
                          color: active ? p.textPrimary : p.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),

        // Recommended hero
        const SizedBox(height: 18),
        HeroCard(
          backgroundAsset: hero.background,
          badge: l.recommendedForTonight,
          title: hero.title(hindi),
          subtitle: '${hero.durationMin} min · ${hero.ambience(hindi)}',
          primaryLabel: l.beginSession,
          onPrimary: () => openContentSession(context, ref, hero),
          secondaryLabel: l.quickBreath,
          onSecondary: () => context.push('/breathing'),
        ),

        // Continue listening
        SectionHeader(title: l.continueListening),
        if (lastRequest != null)
          SessionCard(
            title: lastRequest.title,
            category: lastRequest.category,
            minutes: (lastRequest.totalSeconds / 60).ceil(),
            backgroundAsset: lastRequest.background,
            ambience: null,
            progressPercent: 15,
            badgeText: l.resume,
            onTap: () => openRequest(context, request: lastRequest),
          )
        else
          SessionCard(
            title: hero.title(hindi),
            category: categoryLabel(l, hero.category),
            minutes: hero.durationMin,
            backgroundAsset: hero.background,
            progressPercent: 15,
            badgeText: l.resume,
            onTap: () => openContentSession(context, ref, hero),
          ),

        // Daily affirmation
        SectionHeader(
          title: l.dailyAffirmation,
          actionLabel: l.allAffirmations,
          onAction: () => context.push('/affirmations'),
        ),
        SurfaceCard(
          borderColor: p.accentLavender.withValues(alpha: 0.22),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [p.bgElevated.withValues(alpha: 0.88), p.bgSecondary.withValues(alpha: 0.95)],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '"${affirmation.text(hindi)}"',
                style: LunaraText.display(size: 20.8, color: p.textPrimary, height: 1.38),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(child: LunaraBadge(label: collectionLabel(l, affirmation.collectionKey), tone: LunaraBadgeTone.lavender)),
                  GestureDetector(
                    onTap: () => context.push('/affirmations'),
                    behavior: HitTestBehavior.opaque,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                      child: Text(
                        l.gratitudeNotesLink,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: LunaraText.sans(size: 12, weight: FontWeight.w500, color: p.textSecondary),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        // Visualizations
        SectionHeader(
          title: l.visualizationsTitle,
          actionLabel: l.openSpace,
          onAction: () => context.push('/visualization'),
        ),
        SizedBox(
          height: 214,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: 3.clamp(0, ContentLibrary.visualizations.length),
            separatorBuilder: (_, _) => const SizedBox(width: 12),
            itemBuilder: (context, i) {
              final v = ContentLibrary.visualizations[i];
              return VisCard(
                typeLabel: visualizationTypeLabel(l, v.typeKey),
                title: v.title(hindi),
                minutes: v.durationMin,
                backgroundAsset: v.background,
                onTap: () => context.push('/visualization', extra: v.id),
              );
            },
          ),
        ),

        // Recently played
        SectionHeader(title: l.recentlyPlayed),
        if (historySlice.isEmpty)
          Column(
            children: [
              for (final s in ContentLibrary.sessions.skip(1).take(3))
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
          )
        else
          Column(
            children: [
              for (final entry in historySlice)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _HistorySessionCard(entry: entry),
                ),
            ],
          ),

        // Subtle progress info
        SurfaceCard(
          margin: const EdgeInsets.only(top: 8),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    EyebrowText(l.yourRhythm, size: 10.4),
                    const SizedBox(height: 3),
                    Text(
                      l.rhythmSummary(repo.totalMinutes, repo.sessionsCompleted, repo.quietDays),
                      style: LunaraText.sans(size: 13.1, color: p.textSecondary),
                    ),
                    if (repo.dailyGoalMinutes != null) ...[
                      const SizedBox(height: 8),
                      ThinProgressBar(
                        value: repo.dailyGoalMinutes! <= 0 ? 0 : repo.todayMinutes / repo.dailyGoalMinutes!,
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 8),
              LunaraButton(
                label: l.details,
                variant: LunaraButtonVariant.ghost,
                small: true,
                onTap: () => ref.read(shellTabProvider.notifier).select(ShellTab.profile),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _HistorySessionCard extends ConsumerWidget {
  const _HistorySessionCard({required this.entry});

  final HistoryEntry entry;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final repo = ref.read(repositoryProvider);
    final builtIn = ContentLibrary.sessionById(entry.sessionId);
    final custom = repo.customSessionById(entry.sessionId);
    final background = builtIn?.background ?? custom?.backgroundAsset ?? ContentLibrary.bgMidnight;
    final minutes = builtIn?.durationMin ?? custom?.durationMin ?? (entry.seconds / 60).ceil();
    return SessionCard(
      title: entry.title,
      category: categoryLabel(l, builtIn?.category ?? 'custom'),
      minutes: minutes,
      backgroundAsset: background,
      onTap: () {
        if (builtIn != null) {
          openContentSession(context, ref, builtIn);
        } else if (custom != null) {
          openCustomSession(context, ref, custom);
        }
      },
    );
  }
}
