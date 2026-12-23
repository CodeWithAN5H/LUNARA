import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/router/app_router.dart';
import 'core/theme/lunara_theme.dart';
import 'l10n/generated/app_localizations.dart';
import 'state/providers.dart';

class LunaraApp extends ConsumerWidget {
  const LunaraApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repo = ref.watch(repositoryProvider);
    final router = ref.watch(routerProvider);

    return ListenableBuilder(
      listenable: repo,
      builder: (context, _) {
        final currentPalette = repo.theme == 'dusk' ? LunaraPalette.dusk : LunaraPalette.midnight;
        return MaterialApp.router(
          title: 'LUNARA',
          debugShowCheckedModeBanner: false,
          theme: buildLunaraTheme(currentPalette),
          darkTheme: buildLunaraTheme(LunaraPalette.midnight),
          themeMode: ThemeMode.dark,
          locale: Locale(repo.language),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          routerConfig: router,
          builder: (context, child) {
            // Clamp very large font scaling to keep layouts intact.
            final scaler = MediaQuery.textScalerOf(context).clamp(minScaleFactor: 0.85, maxScaleFactor: 1.3);
            return MediaQuery(
              data: MediaQuery.of(context).copyWith(textScaler: scaler),
              child: child ?? const SizedBox.shrink(),
            );
          },
        );
      },
    );
  }
}
