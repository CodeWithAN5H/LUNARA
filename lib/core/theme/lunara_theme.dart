import 'package:flutter/material.dart';

/// Colour tokens from the LUNARA design system.
@immutable
class LunaraPalette extends ThemeExtension<LunaraPalette> {
  const LunaraPalette({
    required this.bgDeep,
    required this.bgPrimary,
    required this.bgSecondary,
    required this.bgElevated,
    required this.bgElevated2,
    required this.accentPrimary,
    required this.accentPrimaryDim,
    required this.accentSecondary,
    required this.accentSecondaryDim,
    required this.accentLavender,
    required this.accentLavenderDim,
    required this.accentWarm,
    required this.accentWarmDim,
    required this.success,
    required this.successDim,
    required this.danger,
    required this.dangerText,
    required this.dangerDim,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.textOnAccent,
    required this.borderSubtle,
    required this.borderMedium,
    required this.borderFocus,
  });

  final Color bgDeep;
  final Color bgPrimary;
  final Color bgSecondary;
  final Color bgElevated;
  final Color bgElevated2;
  final Color accentPrimary;
  final Color accentPrimaryDim;
  final Color accentSecondary;
  final Color accentSecondaryDim;
  final Color accentLavender;
  final Color accentLavenderDim;
  final Color accentWarm;
  final Color accentWarmDim;
  final Color success;
  final Color successDim;
  final Color danger;
  final Color dangerText;
  final Color dangerDim;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color textOnAccent;
  final Color borderSubtle;
  final Color borderMedium;
  final Color borderFocus;

  static const midnight = LunaraPalette(
    bgDeep: Color(0xFF050914),
    bgPrimary: Color(0xFF080E1C),
    bgSecondary: Color(0xFF101A2D),
    bgElevated: Color(0xFF17243A),
    bgElevated2: Color(0xFF1E2E49),
    accentPrimary: Color(0xFFA9BDF5),
    accentPrimaryDim: Color(0x24A9BDF5),
    accentSecondary: Color(0xFF91B8C5),
    accentSecondaryDim: Color(0x2491B8C5),
    accentLavender: Color(0xFFB7A8D8),
    accentLavenderDim: Color(0x24B7A8D8),
    accentWarm: Color(0xFFE2BE9B),
    accentWarmDim: Color(0x24E2BE9B),
    success: Color(0xFF7EC8A7),
    successDim: Color(0x247EC8A7),
    danger: Color(0xFFE08A95),
    dangerText: Color(0xFFF4B4BC),
    dangerDim: Color(0x29E08A95),
    textPrimary: Color(0xFFF1F3FA),
    textSecondary: Color(0xFFA3AEC3),
    textMuted: Color(0xFF6C7993),
    textOnAccent: Color(0xFF080E1C),
    borderSubtle: Color(0x1CA9BDF5),
    borderMedium: Color(0x38A9BDF5),
    borderFocus: Color(0x99A9BDF5),
  );

  static const dusk = LunaraPalette(
    bgDeep: Color(0xFF080A15),
    bgPrimary: Color(0xFF0F1322),
    bgSecondary: Color(0xFF171D31),
    bgElevated: Color(0xFF212842),
    bgElevated2: Color(0xFF2A3250),
    accentPrimary: Color(0xFFC4C9F7),
    accentPrimaryDim: Color(0x24C4C9F7),
    accentSecondary: Color(0xFFD4B5A7),
    accentSecondaryDim: Color(0x24D4B5A7),
    accentLavender: Color(0xFFB7A8D8),
    accentLavenderDim: Color(0x24B7A8D8),
    accentWarm: Color(0xFFE2BE9B),
    accentWarmDim: Color(0x24E2BE9B),
    success: Color(0xFF7EC8A7),
    successDim: Color(0x247EC8A7),
    danger: Color(0xFFE08A95),
    dangerText: Color(0xFFF4B4BC),
    dangerDim: Color(0x29E08A95),
    textPrimary: Color(0xFFF1F3FA),
    textSecondary: Color(0xFFA3AEC3),
    textMuted: Color(0xFF7A85A0),
    textOnAccent: Color(0xFF0F1322),
    borderSubtle: Color(0x1CC4C9F7),
    borderMedium: Color(0x38C4C9F7),
    borderFocus: Color(0x99C4C9F7),
  );

  @override
  LunaraPalette copyWith({
    Color? bgDeep,
    Color? bgPrimary,
    Color? bgSecondary,
    Color? bgElevated,
    Color? bgElevated2,
    Color? accentPrimary,
    Color? accentPrimaryDim,
    Color? accentSecondary,
    Color? accentSecondaryDim,
    Color? accentLavender,
    Color? accentLavenderDim,
    Color? accentWarm,
    Color? accentWarmDim,
    Color? success,
    Color? successDim,
    Color? danger,
    Color? dangerText,
    Color? dangerDim,
    Color? textPrimary,
    Color? textSecondary,
    Color? textMuted,
    Color? textOnAccent,
    Color? borderSubtle,
    Color? borderMedium,
    Color? borderFocus,
  }) {
    return LunaraPalette(
      bgDeep: bgDeep ?? this.bgDeep,
      bgPrimary: bgPrimary ?? this.bgPrimary,
      bgSecondary: bgSecondary ?? this.bgSecondary,
      bgElevated: bgElevated ?? this.bgElevated,
      bgElevated2: bgElevated2 ?? this.bgElevated2,
      accentPrimary: accentPrimary ?? this.accentPrimary,
      accentPrimaryDim: accentPrimaryDim ?? this.accentPrimaryDim,
      accentSecondary: accentSecondary ?? this.accentSecondary,
      accentSecondaryDim: accentSecondaryDim ?? this.accentSecondaryDim,
      accentLavender: accentLavender ?? this.accentLavender,
      accentLavenderDim: accentLavenderDim ?? this.accentLavenderDim,
      accentWarm: accentWarm ?? this.accentWarm,
      accentWarmDim: accentWarmDim ?? this.accentWarmDim,
      success: success ?? this.success,
      successDim: successDim ?? this.successDim,
      danger: danger ?? this.danger,
      dangerText: dangerText ?? this.dangerText,
      dangerDim: dangerDim ?? this.dangerDim,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textMuted: textMuted ?? this.textMuted,
      textOnAccent: textOnAccent ?? this.textOnAccent,
      borderSubtle: borderSubtle ?? this.borderSubtle,
      borderMedium: borderMedium ?? this.borderMedium,
      borderFocus: borderFocus ?? this.borderFocus,
    );
  }

  @override
  LunaraPalette lerp(ThemeExtension<LunaraPalette>? other, double t) {
    if (other is! LunaraPalette) return this;
    return LunaraPalette(
      bgDeep: Color.lerp(bgDeep, other.bgDeep, t)!,
      bgPrimary: Color.lerp(bgPrimary, other.bgPrimary, t)!,
      bgSecondary: Color.lerp(bgSecondary, other.bgSecondary, t)!,
      bgElevated: Color.lerp(bgElevated, other.bgElevated, t)!,
      bgElevated2: Color.lerp(bgElevated2, other.bgElevated2, t)!,
      accentPrimary: Color.lerp(accentPrimary, other.accentPrimary, t)!,
      accentPrimaryDim: Color.lerp(accentPrimaryDim, other.accentPrimaryDim, t)!,
      accentSecondary: Color.lerp(accentSecondary, other.accentSecondary, t)!,
      accentSecondaryDim: Color.lerp(accentSecondaryDim, other.accentSecondaryDim, t)!,
      accentLavender: Color.lerp(accentLavender, other.accentLavender, t)!,
      accentLavenderDim: Color.lerp(accentLavenderDim, other.accentLavenderDim, t)!,
      accentWarm: Color.lerp(accentWarm, other.accentWarm, t)!,
      accentWarmDim: Color.lerp(accentWarmDim, other.accentWarmDim, t)!,
      success: Color.lerp(success, other.success, t)!,
      successDim: Color.lerp(successDim, other.successDim, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      dangerText: Color.lerp(dangerText, other.dangerText, t)!,
      dangerDim: Color.lerp(dangerDim, other.dangerDim, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      textOnAccent: Color.lerp(textOnAccent, other.textOnAccent, t)!,
      borderSubtle: Color.lerp(borderSubtle, other.borderSubtle, t)!,
      borderMedium: Color.lerp(borderMedium, other.borderMedium, t)!,
      borderFocus: Color.lerp(borderFocus, other.borderFocus, t)!,
    );
  }
}

/// Design tokens for spacing, radii and motion.
class LunaraSpace {
  static const double s1 = 4;
  static const double s2 = 8;
  static const double s3 = 12;
  static const double s4 = 16;
  static const double s5 = 20;
  static const double s6 = 24;
  static const double s8 = 32;
  static const double s10 = 40;

  static const double radiusXs = 6;
  static const double radiusSm = 10;
  static const double radiusMd = 16;
  static const double radiusLg = 22;
  static const double radiusXl = 28;
  static const double radiusPill = 999;

  static const Duration fast = Duration(milliseconds: 180);
  static const Duration mid = Duration(milliseconds: 320);
  static const Duration slow = Duration(milliseconds: 560);
  static const Curve calm = Cubic(0.22, 1, 0.36, 1);
}

/// Font families bundled with the app (offline).
class LunaraFonts {
  static const display = 'CormorantGaramond';
  static const sans = 'PlusJakartaSans';
  static const mono = 'JetBrainsMono';
  static const hindi = 'NotoSansDevanagari';
}

extension LunaraContext on BuildContext {
  LunaraPalette get palette =>
      Theme.of(this).extension<LunaraPalette>() ?? LunaraPalette.midnight;

  bool get reduceMotion => MediaQuery.maybeDisableAnimationsOf(this) ?? false;

  TextScaler get textScaler => MediaQuery.textScalerOf(this);
}

/// Reusable text style helpers that mirror the CSS type scale.
class LunaraText {
  static TextStyle display({
    double size = 28,
    FontWeight weight = FontWeight.w500,
    Color? color,
    double? height,
    double letterSpacing = 0.01,
  }) {
    return TextStyle(
      fontFamily: LunaraFonts.display,
      fontFamilyFallback: const [LunaraFonts.hindi],
      fontSize: size,
      fontWeight: weight,
      color: color,
      height: height,
      letterSpacing: letterSpacing,
      decoration: TextDecoration.none,
    );
  }

  static TextStyle sans({
    double size = 14,
    FontWeight weight = FontWeight.w400,
    Color? color,
    double? height,
    double? letterSpacing,
    FontStyle? fontStyle,
  }) {
    return TextStyle(
      fontFamily: LunaraFonts.sans,
      fontFamilyFallback: const [LunaraFonts.hindi],
      fontSize: size,
      fontWeight: weight,
      color: color,
      height: height,
      letterSpacing: letterSpacing,
      fontStyle: fontStyle,
      decoration: TextDecoration.none,
    );
  }

  static TextStyle mono({
    double size = 12.5,
    FontWeight weight = FontWeight.w400,
    Color? color,
    double? height,
  }) {
    return TextStyle(
      fontFamily: LunaraFonts.mono,
      fontFamilyFallback: const [LunaraFonts.hindi],
      fontSize: size,
      fontWeight: weight,
      color: color,
      height: height,
      decoration: TextDecoration.none,
    );
  }
}

ThemeData buildLunaraTheme(LunaraPalette p) {
  final base = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: p.bgPrimary,
    canvasColor: p.bgPrimary,
    fontFamily: LunaraFonts.sans,
    fontFamilyFallback: const [LunaraFonts.hindi],
    extensions: [p],
    colorScheme: ColorScheme.dark(
      primary: p.accentPrimary,
      onPrimary: p.textOnAccent,
      secondary: p.accentSecondary,
      surface: p.bgSecondary,
      onSurface: p.textPrimary,
      error: p.danger,
    ),
    splashFactory: NoSplash.splashFactory,
    highlightColor: Colors.transparent,
    hoverColor: Colors.transparent,
  );

  return base.copyWith(
    textTheme: base.textTheme.apply(
      bodyColor: p.textPrimary,
      displayColor: p.textPrimary,
      fontFamily: LunaraFonts.sans,
    ),
    sliderTheme: SliderThemeData(
      trackHeight: 4,
      activeTrackColor: p.accentPrimary,
      inactiveTrackColor: p.accentPrimary.withValues(alpha: 0.2),
      thumbColor: p.accentPrimary,
      overlayColor: p.accentPrimary.withValues(alpha: 0.12),
      thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 8, elevation: 0, pressedElevation: 0),
      overlayShape: const RoundSliderOverlayShape(overlayRadius: 16),
      trackShape: const RoundedRectSliderTrackShape(),
      showValueIndicator: ShowValueIndicator.never,
    ),
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: p.accentPrimary,
      selectionColor: p.accentPrimary.withValues(alpha: 0.3),
      selectionHandleColor: p.accentPrimary,
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: p.bgSecondary,
      surfaceTintColor: Colors.transparent,
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: p.bgSecondary,
      surfaceTintColor: Colors.transparent,
      modalBackgroundColor: p.bgSecondary,
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: p.bgElevated2,
      contentTextStyle: LunaraText.sans(size: 12, weight: FontWeight.w500, color: p.textPrimary),
    ),
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.android: _CalmPageTransitionsBuilder(),
        TargetPlatform.iOS: _CalmPageTransitionsBuilder(),
      },
    ),
    dividerColor: p.borderSubtle,
  );
}

/// Calm fade + slide page transition (no bounce).
class _CalmPageTransitionsBuilder extends PageTransitionsBuilder {
  const _CalmPageTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) return child;
    final curved = CurvedAnimation(parent: animation, curve: LunaraSpace.calm);
    return FadeTransition(
      opacity: curved,
      child: SlideTransition(
        position: Tween<Offset>(begin: const Offset(0, 0.03), end: Offset.zero).animate(curved),
        child: child,
      ),
    );
  }
}
