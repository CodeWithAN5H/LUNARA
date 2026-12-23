import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../theme/lunara_theme.dart';

/// ---------------------------------------------------------------------------
/// Atmospheric backdrop: midnight gradient, soft glow and gentle twinkling stars.
/// ---------------------------------------------------------------------------
class AmbientBackdrop extends StatefulWidget {
  const AmbientBackdrop({super.key, this.child, this.showStars = true});

  final Widget? child;
  final bool showStars;

  @override
  State<AmbientBackdrop> createState() => _AmbientBackdropState();
}

class _AmbientBackdropState extends State<AmbientBackdrop> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(seconds: 12))..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final reduce = context.reduceMotion;
    return Stack(
      fit: StackFit.expand,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [p.bgPrimary, Color.lerp(p.bgPrimary, p.bgSecondary, 0.55)!, p.bgPrimary],
              stops: const [0.0, 0.65, 1.0],
            ),
          ),
        ),
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: const Alignment(0, -1.25),
              radius: 1.2,
              colors: [p.accentPrimary.withValues(alpha: 0.12), Colors.transparent],
            ),
          ),
        ),
        if (widget.showStars)
          IgnorePointer(
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, _) {
                return CustomPaint(
                  painter: _StarfieldPainter(
                    progress: reduce ? 0.4 : _controller.value,
                    colors: [p.textPrimary, p.accentPrimary, p.accentLavender, p.accentSecondary],
                  ),
                );
              },
            ),
          ),
        if (widget.child != null) widget.child!,
      ],
    );
  }
}

class _StarfieldPainter extends CustomPainter {
  _StarfieldPainter({required this.progress, required this.colors});

  final double progress;
  final List<Color> colors;

  static const List<Offset> _stars = [
    Offset(0.18, 0.14),
    Offset(0.76, 0.11),
    Offset(0.42, 0.22),
    Offset(0.88, 0.28),
    Offset(0.12, 0.38),
    Offset(0.64, 0.34),
    Offset(0.29, 0.52),
    Offset(0.82, 0.58),
    Offset(0.53, 0.08),
    Offset(0.07, 0.68),
    Offset(0.93, 0.74),
    Offset(0.38, 0.86),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    for (int i = 0; i < _stars.length; i++) {
      final phase = (progress + i * 0.13) % 1.0;
      final opacity = 0.32 + 0.4 * (0.5 - (phase - 0.5).abs()) * 2;
      final color = colors[i % colors.length].withValues(alpha: opacity * 0.9);
      final paint = Paint()..color = color;
      final pos = Offset(_stars[i].dx * size.width, _stars[i].dy * size.height - progress * 3.0);
      final radius = i % 3 == 0 ? 1.5 : 1.1;
      canvas.drawCircle(pos, radius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _StarfieldPainter oldDelegate) => oldDelegate.progress != progress;
}

/// ---------------------------------------------------------------------------
/// Press feedback scale wrapper.
/// ---------------------------------------------------------------------------
class PressableScale extends StatefulWidget {
  const PressableScale({super.key, required this.child, this.onTap, this.scale = 0.97, this.semanticLabel});

  final Widget child;
  final VoidCallback? onTap;
  final double scale;
  final String? semanticLabel;

  @override
  State<PressableScale> createState() => _PressableScaleState();
}

class _PressableScaleState extends State<PressableScale> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final child = GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: widget.onTap == null ? null : (_) => setState(() => _pressed = true),
      onTapUp: widget.onTap == null ? null : (_) => setState(() => _pressed = false),
      onTapCancel: widget.onTap == null ? null : () => setState(() => _pressed = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _pressed && !context.reduceMotion ? widget.scale : 1.0,
        duration: LunaraSpace.fast,
        curve: LunaraSpace.calm,
        child: widget.child,
      ),
    );
    if (widget.semanticLabel != null) {
      return Semantics(button: true, label: widget.semanticLabel, child: child);
    }
    return child;
  }
}

/// ---------------------------------------------------------------------------
/// Buttons
/// ---------------------------------------------------------------------------
enum LunaraButtonVariant { primary, secondary, ghost, danger }

class LunaraButton extends StatelessWidget {
  const LunaraButton({
    super.key,
    required this.label,
    this.onTap,
    this.variant = LunaraButtonVariant.primary,
    this.small = false,
    this.expanded = false,
    this.icon,
    this.busy = false,
  });

  final String label;
  final VoidCallback? onTap;
  final LunaraButtonVariant variant;
  final bool small;
  final bool expanded;
  final IconData? icon;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    Color bg;
    Color fg;
    Border? border;
    switch (variant) {
      case LunaraButtonVariant.primary:
        bg = p.accentPrimary;
        fg = p.textOnAccent;
      case LunaraButtonVariant.secondary:
        bg = p.bgElevated;
        fg = p.textPrimary;
        border = Border.all(color: p.borderSubtle);
      case LunaraButtonVariant.ghost:
        bg = Colors.transparent;
        fg = p.textSecondary;
      case LunaraButtonVariant.danger:
        bg = p.dangerDim;
        fg = p.dangerText;
        border = Border.all(color: p.danger.withValues(alpha: 0.35));
    }
    final content = Row(
      mainAxisSize: expanded ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (busy)
          SizedBox(
            width: small ? 12 : 15,
            height: small ? 12 : 15,
            child: CircularProgressIndicator(strokeWidth: 2, color: fg),
          )
        else if (icon != null)
          Icon(icon, size: small ? 14 : 16, color: fg),
        if (busy || icon != null) const SizedBox(width: 6),
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: LunaraText.sans(
              size: small ? 12 : 14,
              weight: FontWeight.w600,
              color: fg,
            ),
          ),
        ),
      ],
    );

    final padded = Padding(
      padding: EdgeInsets.symmetric(
        horizontal: small ? 14 : 20,
        vertical: small ? 8 : 12,
      ),
      child: content,
    );

    return Opacity(
      opacity: onTap == null || busy ? 0.55 : 1,
      child: PressableScale(
        onTap: busy ? null : onTap,
        child: Container(
          width: expanded ? double.infinity : null,
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(LunaraSpace.radiusPill),
            border: border,
          ),
          child: padded,
        ),
      ),
    );
  }
}

class LunaraIconButton extends StatelessWidget {
  const LunaraIconButton({
    super.key,
    required this.icon,
    this.onTap,
    this.semanticLabel,
    this.active = false,
    this.size = 40,
  });

  final IconData icon;
  final VoidCallback? onTap;
  final String? semanticLabel;
  final bool active;
  final double size;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Semantics(
      button: true,
      label: semanticLabel,
      child: PressableScale(
        onTap: onTap,
        scale: 0.92,
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: active ? p.accentPrimaryDim : p.bgElevated.withValues(alpha: 0.65),
            border: Border.all(color: active ? p.accentPrimary.withValues(alpha: 0.5) : p.borderSubtle),
          ),
          child: Icon(
            icon,
            size: size * 0.46,
            color: active ? p.accentPrimary : p.textSecondary,
          ),
        ),
      ),
    );
  }
}

/// ---------------------------------------------------------------------------
/// Chips, badges
/// ---------------------------------------------------------------------------
class LunaraChip extends StatelessWidget {
  const LunaraChip({
    super.key,
    required this.label,
    this.active = false,
    this.onTap,
  });

  final String label;
  final bool active;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return PressableScale(
      onTap: onTap,
      scale: 0.96,
      child: AnimatedContainer(
        duration: LunaraSpace.fast,
        curve: LunaraSpace.calm,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: active ? p.accentPrimaryDim : p.bgSecondary,
          borderRadius: BorderRadius.circular(LunaraSpace.radiusPill),
          border: Border.all(
            color: active ? p.accentPrimary.withValues(alpha: 0.42) : p.borderSubtle,
          ),
        ),
        child: Text(
          label,
          style: LunaraText.sans(
            size: 12,
            weight: FontWeight.w500,
            color: active ? p.accentPrimary : p.textSecondary,
          ),
        ),
      ),
    );
  }
}

enum LunaraBadgeTone { primary, teal, lavender, warm, success }

class LunaraBadge extends StatelessWidget {
  const LunaraBadge({super.key, required this.label, this.tone = LunaraBadgeTone.primary});

  final String label;
  final LunaraBadgeTone tone;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final (bg, fg) = switch (tone) {
      LunaraBadgeTone.primary => (p.accentPrimaryDim, p.accentPrimary),
      LunaraBadgeTone.teal => (p.accentSecondaryDim, p.accentSecondary),
      LunaraBadgeTone.lavender => (p.accentLavenderDim, p.accentLavender),
      LunaraBadgeTone.warm => (p.accentWarmDim, p.accentWarm),
      LunaraBadgeTone.success => (p.successDim, p.success),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(LunaraSpace.radiusPill),
      ),
      child: Text(
        label,
        style: LunaraText.sans(
          size: 11.2,
          weight: FontWeight.w600,
          color: fg,
          letterSpacing: 0.3,
        ),
      ),
    );
  }
}

class EyebrowText extends StatelessWidget {
  const EyebrowText(this.text, {super.key, this.size = 12, this.color});

  final String text;
  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Text(
      text.toUpperCase(),
      style: LunaraText.sans(
        size: size,
        weight: FontWeight.w600,
        color: color ?? p.accentSecondary,
        letterSpacing: 1.4,
      ),
    );
  }
}

/// ---------------------------------------------------------------------------
/// Cards & layout
/// ---------------------------------------------------------------------------
class SurfaceCard extends StatelessWidget {
  const SurfaceCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(LunaraSpace.s4),
    this.margin,
    this.color,
    this.borderColor,
    this.radius = LunaraSpace.radiusMd,
    this.onTap,
    this.gradient,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;
  final Color? color;
  final Color? borderColor;
  final double radius;
  final VoidCallback? onTap;
  final Gradient? gradient;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final card = Container(
      margin: margin,
      padding: padding,
      decoration: BoxDecoration(
        color: gradient == null ? (color ?? p.bgSecondary) : null,
        gradient: gradient,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: borderColor ?? p.borderSubtle),
      ),
      child: child,
    );
    if (onTap == null) return card;
    return PressableScale(onTap: onTap, scale: 0.985, child: card);
  }
}

class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.title,
    this.actionLabel,
    this.onAction,
    this.topSpacing = LunaraSpace.s6,
  });

  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;
  final double topSpacing;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Padding(
      padding: EdgeInsets.only(top: topSpacing, bottom: LunaraSpace.s3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Expanded(
            child: Text(
              title,
              style: LunaraText.sans(size: 16, weight: FontWeight.w600, color: p.textPrimary, letterSpacing: 0.1),
            ),
          ),
          if (actionLabel != null && onAction != null)
            GestureDetector(
              onTap: onAction,
              behavior: HitTestBehavior.opaque,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                child: Text(
                  actionLabel!,
                  style: LunaraText.sans(size: 12, weight: FontWeight.w500, color: p.accentPrimary),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class ScreenHeader extends StatelessWidget {
  const ScreenHeader({
    super.key,
    required this.title,
    this.eyebrow,
    this.subtitle,
    this.onBack,
    this.trailing,
    this.titleSize = 29.6,
  });

  final String title;
  final String? eyebrow;
  final String? subtitle;
  final VoidCallback? onBack;
  final Widget? trailing;
  final double titleSize;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Padding(
      padding: const EdgeInsets.only(bottom: LunaraSpace.s5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (onBack != null) ...[
            LunaraIconButton(icon: Icons.chevron_left_rounded, onTap: onBack, semanticLabel: 'Back'),
            const SizedBox(width: 10),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (eyebrow != null) ...[
                  EyebrowText(eyebrow!),
                  const SizedBox(height: 4),
                ],
                Text(
                  title,
                  style: LunaraText.display(
                    size: titleSize,
                    color: p.textPrimary,
                    height: 1.15,
                  ),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    subtitle!,
                    style: LunaraText.sans(size: 13.4, color: p.textSecondary),
                  ),
                ],
              ],
            ),
          ),
          if (trailing != null) ...[
            const SizedBox(width: 12),
            trailing!,
          ],
        ],
      ),
    );
  }
}

class EmptyStateCard extends StatelessWidget {
  const EmptyStateCard({super.key, required this.message, this.padding = const EdgeInsets.all(24)});

  final String message;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return SurfaceCard(
      padding: padding,
      child: Center(
        child: Text(
          message,
          textAlign: TextAlign.center,
          style: LunaraText.sans(size: 14, color: p.textSecondary),
        ),
      ),
    );
  }
}

class ThinProgressBar extends StatelessWidget {
  const ThinProgressBar({super.key, required this.value, this.height = 3, this.color});

  final double value;
  final double height;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return ClipRRect(
      borderRadius: BorderRadius.circular(99),
      child: SizedBox(
        height: height,
        child: Stack(
          children: [
            Container(color: p.accentPrimary.withValues(alpha: 0.16)),
            FractionallySizedBox(
              widthFactor: value.clamp(0.0, 1.0),
              child: AnimatedContainer(
                duration: LunaraSpace.mid,
                color: color ?? p.accentPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// ---------------------------------------------------------------------------
/// Content cards
/// ---------------------------------------------------------------------------
class HeroCard extends StatelessWidget {
  const HeroCard({
    super.key,
    required this.backgroundAsset,
    required this.badge,
    required this.title,
    required this.subtitle,
    this.badgeTone = LunaraBadgeTone.primary,
    this.primaryLabel,
    this.onPrimary,
    this.secondaryLabel,
    this.onSecondary,
    this.minHeight = 196,
    this.onTap,
  });

  final String backgroundAsset;
  final String badge;
  final String title;
  final String subtitle;
  final LunaraBadgeTone badgeTone;
  final String? primaryLabel;
  final VoidCallback? onPrimary;
  final String? secondaryLabel;
  final VoidCallback? onSecondary;
  final double minHeight;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final card = ClipRRect(
      borderRadius: BorderRadius.circular(LunaraSpace.radiusLg),
      child: Container(
        constraints: BoxConstraints(minHeight: minHeight),
        decoration: BoxDecoration(
          color: p.bgElevated,
          borderRadius: BorderRadius.circular(LunaraSpace.radiusLg),
          border: Border.all(color: p.borderMedium),
        ),
        child: Stack(
          fit: StackFit.passthrough,
          children: [
            Positioned.fill(
              child: SvgPicture.asset(backgroundAsset, fit: BoxFit.cover),
            ),
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      p.bgPrimary.withValues(alpha: 0.16),
                      p.bgPrimary.withValues(alpha: 0.88),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(LunaraSpace.s5),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  LunaraBadge(label: badge, tone: badgeTone),
                  const SizedBox(height: 8),
                  Text(
                    title,
                    style: LunaraText.display(size: 26.4, color: p.textPrimary, height: 1.15),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: LunaraText.sans(size: 13.1, color: p.textSecondary, height: 1.4),
                  ),
                  if (primaryLabel != null || secondaryLabel != null) ...[
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 10,
                      runSpacing: 8,
                      children: [
                        if (primaryLabel != null)
                          LunaraButton(label: primaryLabel!, small: true, onTap: onPrimary),
                        if (secondaryLabel != null)
                          LunaraButton(
                            label: secondaryLabel!,
                            small: true,
                            variant: LunaraButtonVariant.secondary,
                            onTap: onSecondary,
                          ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
    if (onTap == null) return card;
    return PressableScale(onTap: onTap, scale: 0.985, child: card);
  }
}

class SessionCard extends StatelessWidget {
  const SessionCard({
    super.key,
    required this.title,
    required this.category,
    required this.minutes,
    required this.backgroundAsset,
    this.ambience,
    this.onTap,
    this.showPlay = true,
    this.progressPercent,
    this.badgeText,
  });

  final String title;
  final String category;
  final int minutes;
  final String backgroundAsset;
  final String? ambience;
  final VoidCallback? onTap;
  final bool showPlay;
  final int? progressPercent;
  final String? badgeText;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return PressableScale(
      onTap: onTap,
      scale: 0.985,
      child: Container(
        padding: const EdgeInsets.all(LunaraSpace.s3),
        decoration: BoxDecoration(
          color: p.bgSecondary,
          borderRadius: BorderRadius.circular(LunaraSpace.radiusMd),
          border: Border.all(color: p.borderSubtle),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(LunaraSpace.radiusSm),
              child: SizedBox(
                width: 68,
                height: 68,
                child: SvgPicture.asset(backgroundAsset, fit: BoxFit.cover),
              ),
            ),
            const SizedBox(width: LunaraSpace.s3),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: LunaraText.sans(size: 14, weight: FontWeight.w600, color: p.textPrimary),
                  ),
                  const SizedBox(height: 3),
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          category,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: LunaraText.sans(size: 12, color: p.textSecondary),
                        ),
                      ),
                      Text('  ·  ', style: LunaraText.sans(size: 12, color: p.textSecondary)),
                      Text('$minutes', style: LunaraText.sans(size: 12, color: p.textSecondary)),
                    ],
                  ),
                  if (ambience != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      ambience!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: LunaraText.sans(size: 11.8, color: p.textMuted),
                    ),
                  ],
                  if (progressPercent != null) ...[
                    const SizedBox(height: 8),
                    ThinProgressBar(value: progressPercent! / 100),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 8),
            if (badgeText != null)
              Padding(
                padding: const EdgeInsets.only(left: 4),
                child: LunaraBadge(label: badgeText!),
              )
            else if (showPlay)
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: p.bgElevated.withValues(alpha: 0.65),
                  border: Border.all(color: p.borderSubtle),
                ),
                child: Icon(Icons.play_arrow_rounded, size: 18, color: p.textSecondary),
              ),
          ],
        ),
      ),
    );
  }
}

class VisCard extends StatelessWidget {
  const VisCard({
    super.key,
    required this.typeLabel,
    required this.title,
    required this.minutes,
    required this.backgroundAsset,
    this.onTap,
  });

  final String typeLabel;
  final String title;
  final int minutes;
  final String backgroundAsset;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return PressableScale(
      onTap: onTap,
      scale: 0.97,
      child: Container(
        width: 220,
        decoration: BoxDecoration(
          color: p.bgSecondary,
          borderRadius: BorderRadius.circular(LunaraSpace.radiusMd),
          border: Border.all(color: p.borderSubtle),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 118,
              width: double.infinity,
              child: SvgPicture.asset(backgroundAsset, fit: BoxFit.cover),
            ),
            Padding(
              padding: const EdgeInsets.all(LunaraSpace.s3),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  EyebrowText(typeLabel, size: 10.2),
                  const SizedBox(height: 4),
                  Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: LunaraText.sans(size: 14, weight: FontWeight.w600, color: p.textPrimary),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '$minutes min',
                    style: LunaraText.sans(size: 12, color: p.textSecondary),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// ---------------------------------------------------------------------------
/// Inputs
/// ---------------------------------------------------------------------------
class LunaraTextField extends StatelessWidget {
  const LunaraTextField({
    super.key,
    required this.controller,
    this.hint,
    this.maxLines = 1,
    this.onChanged,
    this.onSubmitted,
    this.monospace = false,
    this.textInputAction,
    this.keyboardType,
    this.prefixIcon,
    this.autofocus = false,
  });

  final TextEditingController controller;
  final String? hint;
  final int maxLines;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final bool monospace;
  final TextInputAction? textInputAction;
  final TextInputType? keyboardType;
  final IconData? prefixIcon;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final style = monospace
        ? LunaraText.mono(size: 12.5, color: p.textPrimary, height: 1.5)
        : LunaraText.sans(size: 14, color: p.textPrimary);

    OutlineInputBorder border(Color color, [double width = 1]) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(LunaraSpace.radiusSm),
          borderSide: BorderSide(color: color, width: width),
        );

    return TextField(
      controller: controller,
      maxLines: maxLines,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      autofocus: autofocus,
      textInputAction: textInputAction ?? (maxLines > 1 ? TextInputAction.newline : TextInputAction.done),
      keyboardType: keyboardType ?? (maxLines > 1 ? TextInputType.multiline : TextInputType.text),
      style: style,
      cursorColor: p.accentPrimary,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: style.copyWith(color: p.textMuted),
        filled: true,
        fillColor: p.bgSecondary,
        isDense: true,
        contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: maxLines > 1 ? 12 : 11),
        prefixIcon: prefixIcon == null
            ? null
            : Padding(
                padding: const EdgeInsets.only(left: 12, right: 6),
                child: Icon(prefixIcon, size: 17, color: p.textMuted),
              ),
        prefixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
        enabledBorder: border(p.borderSubtle),
        focusedBorder: border(p.borderFocus),
        border: border(p.borderSubtle),
      ),
    );
  }
}

class LunaraToggle extends StatelessWidget {
  const LunaraToggle({super.key, required this.value, required this.onChanged, this.semanticLabel});

  final bool value;
  final ValueChanged<bool> onChanged;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Semantics(
      toggled: value,
      label: semanticLabel,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => onChanged(!value),
        child: AnimatedContainer(
          duration: LunaraSpace.fast,
          width: 44,
          height: 24,
          padding: const EdgeInsets.all(2),
          decoration: BoxDecoration(
            color: value ? p.accentPrimaryDim : p.accentPrimary.withValues(alpha: 0.18),
            borderRadius: BorderRadius.circular(LunaraSpace.radiusPill),
            border: Border.all(color: value ? p.accentPrimary.withValues(alpha: 0.5) : p.borderSubtle),
          ),
          child: AnimatedAlign(
            duration: LunaraSpace.fast,
            curve: LunaraSpace.calm,
            alignment: value ? Alignment.centerRight : Alignment.centerLeft,
            child: Container(
              width: 18,
              height: 18,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: value ? p.accentPrimary : p.textSecondary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class LunaraProgressSlider extends StatelessWidget {
  const LunaraProgressSlider({
    super.key,
    required this.value,
    required this.onChanged,
    this.min = 0,
    this.max = 100,
    this.semanticLabel,
  });

  final double value;
  final ValueChanged<double> onChanged;
  final double min;
  final double max;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      slider: true,
      label: semanticLabel,
      child: SliderTheme(
        data: SliderTheme.of(context),
        child: Slider(
          value: value.clamp(min, max),
          min: min,
          max: max,
          onChanged: onChanged,
        ),
      ),
    );
  }
}

/// ---------------------------------------------------------------------------
/// Loading skeletons
/// ---------------------------------------------------------------------------
class SkeletonBlock extends StatefulWidget {
  const SkeletonBlock({super.key, this.height = 76, this.width, this.radius = LunaraSpace.radiusMd});

  final double height;
  final double? width;
  final double radius;

  @override
  State<SkeletonBlock> createState() => _SkeletonBlockState();
}

class _SkeletonBlockState extends State<SkeletonBlock> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 1200))..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final reduce = context.reduceMotion;
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final t = reduce ? 0.5 : (0.35 + 0.35 * _controller.value);
        return Container(
          height: widget.height,
          width: widget.width ?? double.infinity,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(widget.radius),
            gradient: LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [
                p.bgSecondary,
                Color.lerp(p.bgSecondary, p.bgElevated, t)!,
                p.bgSecondary,
              ],
            ),
          ),
        );
      },
    );
  }
}

/// ---------------------------------------------------------------------------
/// Toast, sheets and dialogs
/// ---------------------------------------------------------------------------
void showLunaraToast(BuildContext context, String message) {
  final messenger = ScaffoldMessenger.maybeOf(context);
  if (messenger == null) return;
  messenger.hideCurrentSnackBar();
  messenger.showSnackBar(
    SnackBar(
      content: Text(message, textAlign: TextAlign.center),
      duration: const Duration(milliseconds: 2400),
      margin: const EdgeInsets.fromLTRB(24, 0, 24, 96),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(LunaraSpace.radiusPill),
        side: BorderSide(color: context.palette.borderMedium),
      ),
      elevation: 0,
    ),
  );
}

Future<T?> showLunaraSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
}) {
  final p = context.palette;
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: const Color(0xB8040812),
    builder: (sheetContext) {
      return Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(sheetContext).bottom),
        child: Container(
          width: double.infinity,
          constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(sheetContext).height * 0.88),
          decoration: BoxDecoration(
            color: p.bgSecondary,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(LunaraSpace.radiusLg)),
            border: Border(
              top: BorderSide(color: p.borderMedium),
              left: BorderSide(color: p.borderMedium),
              right: BorderSide(color: p.borderMedium),
            ),
          ),
          padding: EdgeInsets.fromLTRB(
            LunaraSpace.s5,
            LunaraSpace.s5,
            LunaraSpace.s5,
            LunaraSpace.s6 + MediaQuery.paddingOf(sheetContext).bottom,
          ),
          child: SingleChildScrollView(child: builder(sheetContext)),
        ),
      );
    },
  );
}

Future<bool?> showLunaraConfirmDialog({
  required BuildContext context,
  required String title,
  required String body,
  required String confirmLabel,
  required String cancelLabel,
  bool destructive = false,
}) {
  final p = context.palette;
  return showDialog<bool>(
    context: context,
    barrierColor: const Color(0xB8040812),
    builder: (dialogContext) {
      return Dialog(
        backgroundColor: p.bgSecondary,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(LunaraSpace.radiusLg),
          side: BorderSide(color: p.borderMedium),
        ),
        insetPadding: const EdgeInsets.symmetric(horizontal: 24),
        child: Padding(
          padding: const EdgeInsets.all(LunaraSpace.s6),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: LunaraText.display(size: 23, color: p.textPrimary)),
              const SizedBox(height: 8),
              Text(body, style: LunaraText.sans(size: 13.8, color: p.textSecondary, height: 1.5)),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Flexible(
                    child: LunaraButton(
                      label: cancelLabel,
                      small: true,
                      variant: LunaraButtonVariant.secondary,
                      onTap: () => Navigator.of(dialogContext).pop(false),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Flexible(
                    child: LunaraButton(
                      label: confirmLabel,
                      small: true,
                      variant: destructive ? LunaraButtonVariant.danger : LunaraButtonVariant.primary,
                      onTap: () => Navigator.of(dialogContext).pop(true),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    },
  );
}

/// Small animated breath orb used by player, breathing screen and quick breath.
class BreathOrb extends StatefulWidget {
  const BreathOrb({
    super.key,
    required this.size,
    this.child,
    this.animating = true,
    this.pulseSeconds = 8,
  });

  final double size;
  final Widget? child;
  final bool animating;
  final double pulseSeconds;

  @override
  State<BreathOrb> createState() => _BreathOrbState();
}

class _BreathOrbState extends State<BreathOrb> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: (widget.pulseSeconds * 1000).round()),
    );
    if (widget.animating) _controller.repeat(reverse: true);
  }

  @override
  void didUpdateWidget(covariant BreathOrb oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.animating && !_controller.isAnimating) {
      _controller.repeat(reverse: true);
    } else if (!widget.animating && _controller.isAnimating) {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final reduce = context.reduceMotion;
    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: Center(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            final t = reduce || !widget.animating ? 0.5 : Curves.easeInOut.transform(_controller.value);
            final scale = 0.92 + 0.2 * t;
            return Transform.scale(
              scale: scale,
              child: Container(
                width: 132,
                height: 132,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      p.accentPrimary.withValues(alpha: 0.26),
                      p.accentSecondary.withValues(alpha: 0.08),
                      p.accentPrimary.withValues(alpha: 0.0),
                    ],
                    stops: const [0.0, 0.65, 1.0],
                  ),
                  border: Border.all(color: p.accentPrimary.withValues(alpha: 0.32)),
                ),
                child: Center(child: child),
              ),
            );
          },
          child: widget.child ??
              SizedBox(
                width: 48,
                height: 48,
                child: SvgPicture.asset('assets/ui/logo/lunara-icon.svg'),
              ),
        ),
      ),
    );
  }
}

/// Formats a double seconds value as mm:ss.
String formatSeconds(double seconds) {
  final total = seconds.isFinite ? math.max(0, seconds).round() : 0;
  final m = (total ~/ 60).toString().padLeft(2, '0');
  final s = (total % 60).toString().padLeft(2, '0');
  return '$m:$s';
}
