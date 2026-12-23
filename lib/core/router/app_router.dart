import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../screens/affirmations/affirmations_screen.dart';
import '../../screens/breathing/breathing_screen.dart';
import '../../screens/breathing/silent_timer_screen.dart';
import '../../screens/intro/intro_screen.dart';
import '../../screens/onboarding/onboarding_screen.dart';
import '../../screens/player/player_screen.dart';
import '../../screens/shell/root_shell.dart';
import '../../screens/visualization/visualization_screen.dart';
import '../../screens/voices/voice_library_screen.dart';

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/',
    debugLogDiagnostics: false,
    routes: [
      GoRoute(
        path: '/',
        pageBuilder: (context, state) => _calmPage(state, const IntroScreen()),
      ),
      GoRoute(
        path: '/onboarding',
        pageBuilder: (context, state) => _calmPage(state, const OnboardingScreen()),
      ),
      GoRoute(
        path: '/shell',
        pageBuilder: (context, state) => _calmPage(state, const RootShell()),
      ),
      GoRoute(
        path: '/visualization',
        pageBuilder: (context, state) => _calmPage(
          state,
          VisualizationScreen(initialVisualizationId: state.extra is String ? state.extra as String : null),
        ),
      ),
      GoRoute(
        path: '/affirmations',
        pageBuilder: (context, state) => _calmPage(state, const AffirmationsScreen()),
      ),
      GoRoute(
        path: '/voices',
        pageBuilder: (context, state) => _calmPage(state, const VoiceLibraryScreen()),
      ),
      GoRoute(
        path: '/breathing',
        pageBuilder: (context, state) => _calmPage(
          state,
          BreathingScreen(initialPresetId: state.extra is String ? state.extra as String : null),
        ),
      ),
      GoRoute(
        path: '/timer',
        pageBuilder: (context, state) => _calmPage(state, const SilentTimerScreen()),
      ),
      GoRoute(
        path: '/player',
        pageBuilder: (context, state) => CustomTransitionPage<void>(
          key: state.pageKey,
          transitionDuration: const Duration(milliseconds: 380),
          reverseTransitionDuration: const Duration(milliseconds: 300),
          child: const PlayerScreen(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) return child;
            final curved = CurvedAnimation(parent: animation, curve: const Cubic(0.22, 1, 0.36, 1));
            return FadeTransition(
              opacity: curved,
              child: SlideTransition(
                position: Tween<Offset>(begin: const Offset(0, 0.08), end: Offset.zero).animate(curved),
                child: child,
              ),
            );
          },
        ),
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(child: Text('Page not found: ${state.uri}', style: const TextStyle(color: Colors.white))),
    ),
  );
});

MaterialPage<void> _calmPage(GoRouterState state, Widget child) {
  return MaterialPage<void>(key: state.pageKey, child: child);
}

