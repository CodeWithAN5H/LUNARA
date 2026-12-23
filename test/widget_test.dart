import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lunara/core/theme/lunara_theme.dart';
import 'package:lunara/core/widgets/lunara_widgets.dart';
import 'package:lunara/l10n/generated/app_localizations.dart';

Widget _wrap(Widget child, {Locale locale = const Locale('en')}) {
  return MaterialApp(
    theme: buildLunaraTheme(LunaraPalette.midnight),
    locale: locale,
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    home: Scaffold(body: Center(child: child)),
  );
}

void main() {
  testWidgets('LunaraButton renders and handles taps', (tester) async {
    int taps = 0;
    await tester.pumpWidget(_wrap(
      LunaraButton(label: 'Begin session', onTap: () => taps++),
    ));
    expect(find.text('Begin session'), findsOneWidget);
    await tester.tap(find.text('Begin session'));
    await tester.pumpAndSettle();
    expect(taps, 1);
  });

  testWidgets('SessionCard shows title, category and minutes', (tester) async {
    await tester.pumpWidget(_wrap(
      SizedBox(
        width: 360,
        child: SessionCard(
          title: 'Midnight Lake Drift',
          category: 'Sleep',
          minutes: 14,
          backgroundAsset: 'assets/ui/backgrounds/midnight-dreamscape.svg',
        ),
      ),
    ));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Midnight Lake Drift'), findsOneWidget);
    expect(find.text('Sleep'), findsOneWidget);
    expect(find.text('14'), findsOneWidget);
  });

  testWidgets('Localization loads English and Hindi strings', (tester) async {
    await tester.pumpWidget(_wrap(
      Builder(
        builder: (context) {
          final l = AppLocalizations.of(context);
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(l.navHome),
              Text(l.beginSession),
            ],
          );
        },
      ),
    ));
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Begin session'), findsOneWidget);

    await tester.pumpWidget(_wrap(
      Builder(
        builder: (context) {
          final l = AppLocalizations.of(context);
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(l.navHome),
              Text(l.beginSession),
            ],
          );
        },
      ),
      locale: const Locale('hi'),
    ));
    await tester.pumpAndSettle();
    expect(find.text('होम'), findsOneWidget);
    expect(find.text('सत्र शुरू करें'), findsOneWidget);
  });
}
