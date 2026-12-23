import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/lunara_theme.dart';
import '../../core/widgets/lunara_widgets.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../state/providers.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _step = 0;
  static const int _slideCount = 4;
  final Set<String> _selectedGoals = <String>{'goalSleep'};

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    final repo = ref.read(repositoryProvider);
    await repo.setGoals(_selectedGoals.toList());
    await repo.completeOnboarding();
    if (!mounted) return;
    context.go('/shell');
  }

  void _next() {
    if (_step < _slideCount - 1) {
      setState(() => _step++);
      _pageController.animateToPage(_step, duration: LunaraSpace.mid, curve: LunaraSpace.calm);
    } else {
      _finish();
    }
  }

  void _back() {
    if (_step > 0) {
      setState(() => _step--);
      _pageController.animateToPage(_step, duration: LunaraSpace.mid, curve: LunaraSpace.calm);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final l = AppLocalizations.of(context);
    final repo = ref.watch(repositoryProvider);

    final slides = <Widget>[
      _Slide(
        illustration: 'assets/ui/illustrations/stillness-meditation.svg',
        eyebrow: l.onboard1Eyebrow,
        title: l.onboard1Title,
        description: l.onboard1Desc,
      ),
      _Slide(
        illustration: 'assets/ui/illustrations/future-visualization.svg',
        eyebrow: l.onboard2Eyebrow,
        title: l.onboard2Title,
        description: l.onboard2Desc,
      ),
      _Slide(
        illustration: 'assets/ui/illustrations/manifest-constellation.svg',
        eyebrow: l.onboard3Eyebrow,
        title: l.onboard3Title,
        description: l.onboard3Desc,
      ),
      _Slide(
        eyebrow: l.onboard4Eyebrow,
        title: l.onboard4Title,
        description: l.onboard4Desc,
        extra: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),
            Text(l.preferredLanguage, style: LunaraText.sans(size: 13, weight: FontWeight.w600, color: p.textPrimary)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                LunaraChip(
                  label: l.languageEnglish,
                  active: repo.language == 'en',
                  onTap: () => repo.setLanguage('en'),
                ),
                LunaraChip(
                  label: l.languageHindi,
                  active: repo.language == 'hi',
                  onTap: () => repo.setLanguage('hi'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(l.whatBringsYou, style: LunaraText.sans(size: 13, weight: FontWeight.w600, color: p.textPrimary)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final g in [
                  (key: 'goalSleep', label: l.goalSleep),
                  (key: 'goalStress', label: l.goalStress),
                  (key: 'goalVisualization', label: l.goalVisualization),
                  (key: 'goalAffirmations', label: l.goalAffirmations),
                ])
                  LunaraChip(
                    label: g.label,
                    active: _selectedGoals.contains(g.key),
                    onTap: () => setState(() {
                      if (_selectedGoals.contains(g.key)) {
                        _selectedGoals.remove(g.key);
                      } else {
                        _selectedGoals.add(g.key);
                      }
                    }),
                  ),
              ],
            ),
          ],
        ),
      ),
    ];

    return Scaffold(
      backgroundColor: p.bgPrimary,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(LunaraSpace.s5, LunaraSpace.s6, LunaraSpace.s5, LunaraSpace.s6),
          child: Column(
            children: [
              Row(
                children: [
                  Row(
                    children: List.generate(_slideCount, (i) {
                      final active = i == _step;
                      return AnimatedContainer(
                        duration: LunaraSpace.mid,
                        curve: LunaraSpace.calm,
                        margin: const EdgeInsets.only(right: 6),
                        width: active ? 24 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: active ? p.accentPrimary : p.accentPrimary.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(99),
                        ),
                      );
                    }),
                  ),
                  const Spacer(),
                  LunaraButton(
                    label: l.skip,
                    variant: LunaraButtonVariant.ghost,
                    small: true,
                    onTap: _finish,
                  ),
                ],
              ),
              const SizedBox(height: LunaraSpace.s4),
              Expanded(
                child: PageView(
                  controller: _pageController,
                  physics: const NeverScrollableScrollPhysics(),
                  children: slides,
                ),
              ),
              const SizedBox(height: LunaraSpace.s4),
              Row(
                children: [
                  if (_step > 0) ...[
                    Expanded(
                      child: LunaraButton(
                        label: l.back,
                        variant: LunaraButtonVariant.secondary,
                        expanded: true,
                        onTap: _back,
                      ),
                    ),
                    const SizedBox(width: LunaraSpace.s3),
                  ],
                  Expanded(
                    flex: 2,
                    child: LunaraButton(
                      label: _step == _slideCount - 1 ? l.enterLunara : l.continueAction,
                      expanded: true,
                      onTap: _next,
                    ),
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

class _Slide extends StatelessWidget {
  const _Slide({
    required this.eyebrow,
    required this.title,
    required this.description,
    this.illustration,
    this.extra,
  });

  final String? illustration;
  final String eyebrow;
  final String title;
  final String description;
  final Widget? extra;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (illustration != null) ...[
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 190),
                child: SvgPicture.asset(illustration!, height: 180, fit: BoxFit.contain),
              ),
            ),
            const SizedBox(height: LunaraSpace.s4),
          ],
          EyebrowText(eyebrow),
          const SizedBox(height: LunaraSpace.s3),
          Text(title, style: LunaraText.display(size: 28, color: p.textPrimary, height: 1.2)),
          const SizedBox(height: LunaraSpace.s3),
          Text(description, style: LunaraText.sans(size: 14, color: p.textSecondary, height: 1.6)),
          if (extra != null) extra!,
        ],
      ),
    );
  }
}
