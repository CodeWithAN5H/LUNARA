import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/lunara_theme.dart';
import '../../core/widgets/lunara_widgets.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../state/providers.dart';
import '../create/script_studio_screen.dart';
import '../explore/explore_screen.dart';
import '../home/home_screen.dart';
import '../profile/profile_screen.dart';
import '../saved/saved_screen.dart';

class RootShell extends ConsumerWidget {
  const RootShell({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    final l = AppLocalizations.of(context);
    final tab = ref.watch(shellTabProvider);
    final tabController = ref.read(shellTabProvider.notifier);
    final player = ref.watch(playerControllerProvider);

    final pages = const [
      HomeScreen(),
      ExploreScreen(),
      ScriptStudioScreen(),
      SavedScreen(),
      ProfileScreen(),
    ];

    return Scaffold(
      backgroundColor: p.bgPrimary,
      body: AmbientBackdrop(
        child: SafeArea(
          bottom: false,
          child: Stack(
            children: [
              Column(
                children: [
                  Expanded(
                    child: IndexedStack(
                      index: tab.index,
                      children: pages,
                    ),
                  ),
                  ListenableBuilder(
                    listenable: player,
                    builder: (context, _) {
                      final session = player.request;
                      final visible = session != null;
                      return AnimatedSize(
                        duration: LunaraSpace.mid,
                        curve: LunaraSpace.calm,
                        child: visible
                            ? _MiniPlayer(
                                title: session.title,
                                subtitle: '${session.category} · ${player.remainingLabel} left',
                                background: session.background,
                                playing: player.isPlaying,
                                onOpen: () => context.push('/player'),
                                onToggle: player.toggle,
                              )
                            : const SizedBox(width: double.infinity),
                      );
                    },
                  ),
                  _BottomNav(
                    current: tab,
                    onSelect: (index) {
                      tabController.select(ShellTab.values[index]);
                    },
                    labels: [l.navHome, l.navExplore, l.navCreate, l.navSaved, l.navProfile],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MiniPlayer extends StatelessWidget {
  const _MiniPlayer({
    required this.title,
    required this.subtitle,
    required this.background,
    required this.playing,
    required this.onOpen,
    required this.onToggle,
  });

  final String title;
  final String subtitle;
  final String background;
  final bool playing;
  final VoidCallback onOpen;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final l = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(LunaraSpace.s3, 0, LunaraSpace.s3, 8),
      child: PressableScale(
        onTap: onOpen,
        scale: 0.985,
        child: Container(
          height: 62,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: p.bgElevated.withValues(alpha: 0.96),
            borderRadius: BorderRadius.circular(LunaraSpace.radiusMd),
            border: Border.all(color: p.borderMedium),
            boxShadow: [
              BoxShadow(color: const Color(0xFF030610).withValues(alpha: 0.42), blurRadius: 30, offset: const Offset(0, 10)),
            ],
          ),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: SizedBox(
                  width: 42,
                  height: 42,
                  child: SvgPicture.asset(background, fit: BoxFit.cover),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: LunaraText.sans(size: 13.4, weight: FontWeight.w600, color: p.textPrimary),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: LunaraText.sans(size: 11.5, color: p.textSecondary),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              LunaraButton(
                label: playing ? l.pauseLabel : l.playLabel,
                small: true,
                onTap: onToggle,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BottomNav extends StatelessWidget {
  const _BottomNav({
    required this.current,
    required this.onSelect,
    required this.labels,
  });

  final ShellTab current;
  final ValueChanged<int> onSelect;
  final List<String> labels;

  static const List<IconData> _icons = [
    Icons.home_outlined,
    Icons.search_rounded,
    Icons.add_rounded,
    Icons.bookmark_border_rounded,
    Icons.person_outline_rounded,
  ];

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    return Container(
      height: 68 + bottomInset,
      padding: EdgeInsets.only(bottom: bottomInset),
      decoration: BoxDecoration(
        color: p.bgPrimary.withValues(alpha: 0.94),
        border: Border(top: BorderSide(color: p.borderSubtle)),
      ),
      child: Row(
        children: List.generate(labels.length, (i) {
          final active = i == current.index;
          return Expanded(
            child: Semantics(
              selected: active,
              button: true,
              label: labels[i],
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => onSelect(i),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    if (active)
                      Positioned(
                        top: 0,
                        child: Container(
                          width: 26,
                          height: 2,
                          decoration: BoxDecoration(
                            color: p.accentPrimary,
                            borderRadius: BorderRadius.circular(99),
                          ),
                        ),
                      ),
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        AnimatedSlide(
                          duration: LunaraSpace.mid,
                          curve: LunaraSpace.calm,
                          offset: active && !context.reduceMotion ? const Offset(0, -0.08) : Offset.zero,
                          child: Icon(
                            _icons[i],
                            size: 21,
                            color: active ? p.accentPrimary : p.textMuted,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          labels[i],
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: LunaraText.sans(
                            size: 11.2,
                            weight: FontWeight.w500,
                            color: active ? p.accentPrimary : p.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}
