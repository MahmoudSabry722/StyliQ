import 'package:flutter/material.dart';

/// ──────────────────────────────────────────────────────────────────────────
/// Centralised semantic color tokens for StyliQ.
///
/// Three approved themes:
///   minimalBeige (default)  •  classicDark  •  cutePink
///
/// Usage in any widget:
///   final c = StyliQColors.of(context);
///   Container(color: c.card, ...)
/// ──────────────────────────────────────────────────────────────────────────
class StyliQColors {
  const StyliQColors._({
    required this.background,
    required this.card,
    required this.surface,
    required this.deepSurface,
    required this.accent,
    required this.accentStrong,
    required this.textPrimary,
    required this.textSecondary,
    required this.border,
    required this.error,
    required this.white,
    required this.onAccent,
    required this.iconPrimary,
    required this.iconSecondary,
    required this.chipBg,
    required this.chipText,
  });

  final Color background;
  final Color card;
  final Color surface;
  final Color deepSurface;
  final Color accent;
  final Color accentStrong;
  final Color textPrimary;
  final Color textSecondary;
  final Color border;
  final Color error;
  final Color white;
  final Color onAccent;
  final Color iconPrimary;
  final Color iconSecondary;
  final Color chipBg;
  final Color chipText;

  // ══════════════════════════════════════════════════════════════════════════
  // Approved Theme Palettes — single source of truth for every colour in app.
  // ══════════════════════════════════════════════════════════════════════════

  /// 1. Minimal Beige — Default primary theme.
  static const StyliQColors minimalBeige = StyliQColors._(
    background:    Color(0xFFF7F3ED),
    card:          Color(0xFFFFFFFF),
    surface:       Color(0xFFEFE8DE),
    deepSurface:   Color(0xFFE5D9CC),
    accent:        Color(0xFFB69A78),
    accentStrong:  Color(0xFF927451),
    textPrimary:   Color(0xFF302B26),
    textSecondary: Color(0xFF82786D),
    border:        Color(0xFFE5DACE),
    error:         Color(0xFFB3261E),
    white:         Color(0xFFFFFFFF),
    onAccent:      Color(0xFFFFFFFF),
    iconPrimary:   Color(0xFF302B26),
    iconSecondary: Color(0xFF82786D),
    chipBg:        Color(0xFFEFE8DE),
    chipText:      Color(0xFF927451),
  );

  /// 2. Classic Dark — Dark alternative.
  static const StyliQColors classicDark = StyliQColors._(
    background:    Color(0xFF171614),
    card:          Color(0xFF24221F),
    surface:       Color(0xFF302C27),
    deepSurface:   Color(0xFF39332C),
    accent:        Color(0xFFD5BD9D),
    accentStrong:  Color(0xFFE8D3B5),
    textPrimary:   Color(0xFFF5F0E8),
    textSecondary: Color(0xFFA9A196),
    border:        Color(0xFF403A32),
    error:         Color(0xFFCF6679),
    white:         Color(0xFFFFFFFF),
    onAccent:      Color(0xFF171614),
    iconPrimary:   Color(0xFFF5F0E8),
    iconSecondary: Color(0xFFA9A196),
    chipBg:        Color(0xFF39332C),
    chipText:      Color(0xFFD5BD9D),
  );

  /// 3. Cute Pink — Pink alternative.
  static const StyliQColors cutePink = StyliQColors._(
    background:    Color(0xFFFFF7FA),
    card:          Color(0xFFFFFFFF),
    surface:       Color(0xFFFCEAF1),
    deepSurface:   Color(0xFFF8DCE8),
    accent:        Color(0xFFE9A9C2),
    accentStrong:  Color(0xFFD979A2),
    textPrimary:   Color(0xFF30232A),
    textSecondary: Color(0xFF927D87),
    border:        Color(0xFFF0D5E1),
    error:         Color(0xFFB3261E),
    white:         Color(0xFFFFFFFF),
    onAccent:      Color(0xFFFFFFFF),
    iconPrimary:   Color(0xFF30232A),
    iconSecondary: Color(0xFF927D87),
    chipBg:        Color(0xFFFCEAF1),
    chipText:      Color(0xFFA94F75),
  );

  /// Interpolate smoothly between two [StyliQColors] palettes.
  static StyliQColors lerp(StyliQColors a, StyliQColors b, double t) {
    if (t <= 0) return a;
    if (t >= 1) return b;
    return StyliQColors._(
      background:    Color.lerp(a.background,    b.background,    t)!,
      card:          Color.lerp(a.card,          b.card,          t)!,
      surface:       Color.lerp(a.surface,       b.surface,       t)!,
      deepSurface:   Color.lerp(a.deepSurface,   b.deepSurface,   t)!,
      accent:        Color.lerp(a.accent,        b.accent,        t)!,
      accentStrong:  Color.lerp(a.accentStrong,  b.accentStrong,  t)!,
      textPrimary:   Color.lerp(a.textPrimary,   b.textPrimary,   t)!,
      textSecondary: Color.lerp(a.textSecondary, b.textSecondary, t)!,
      border:        Color.lerp(a.border,        b.border,        t)!,
      error:         Color.lerp(a.error,         b.error,         t)!,
      white:         Color.lerp(a.white,         b.white,         t)!,
      onAccent:      Color.lerp(a.onAccent,      b.onAccent,      t)!,
      iconPrimary:   Color.lerp(a.iconPrimary,   b.iconPrimary,   t)!,
      iconSecondary: Color.lerp(a.iconSecondary, b.iconSecondary, t)!,
      chipBg:        Color.lerp(a.chipBg,        b.chipBg,        t)!,
      chipText:      Color.lerp(a.chipText,      b.chipText,      t)!,
    );
  }

  // ══════════════════════════════════════════════════════════════════════════
  // Context lookup
  // ══════════════════════════════════════════════════════════════════════════

  /// Read the active palette from the nearest [Theme].
  static StyliQColors of(BuildContext context) {
    return Theme.of(context).extension<StyliQColorsExtension>()?.palette
        ?? minimalBeige;
  }
}

/// [ThemeExtension] carrier so [StyliQColors.of(context)] works at any depth.
class StyliQColorsExtension extends ThemeExtension<StyliQColorsExtension> {
  const StyliQColorsExtension(this.palette);
  final StyliQColors palette;

  @override
  StyliQColorsExtension copyWith({StyliQColors? palette}) =>
      StyliQColorsExtension(palette ?? this.palette);

  @override
  StyliQColorsExtension lerp(StyliQColorsExtension? other, double t) {
    if (other is! StyliQColorsExtension) return this;
    return StyliQColorsExtension(StyliQColors.lerp(palette, other.palette, t));
  }
}
