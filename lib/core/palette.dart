import 'dart:math' as math;

import 'package:flutter/material.dart';

/// The four solid colors a wearer can change. Everything else is derived.
@immutable
class ThemeChoice {
  const ThemeChoice(this.page, this.backdrop, this.ink, this.accent,
      {this.name});

  /// Behind every screen.
  final Color page;

  /// Behind portraits, pieces and the selected tab.
  final Color backdrop;

  /// Text and main buttons.
  final Color ink;

  /// Selection, counters and ribbon.
  final Color accent;
  final String? name;

  static const presets = <ThemeChoice>[
    ThemeChoice(Color(0xFFFAE9EB), Color(0xFFF0A8B6), Color(0xFF0E3A30),
        Color(0xFFD23A1E),
        name: 'Petal'),
    ThemeChoice(Color(0xFFE0F0F1), Color(0xFF62BBC6), Color(0xFF0B2D4A),
        Color(0xFFCF4421),
        name: 'Lagoon'),
    ThemeChoice(Color(0xFFF6F3D8), Color(0xFFE9CF3F), Color(0xFF2A2A5A),
        Color(0xFFC92F58),
        name: 'Citron'),
    ThemeChoice(Color(0xFFE6F0E0), Color(0xFF86B874), Color(0xFF3A1730),
        Color(0xFFBF3D1C),
        name: 'Fern'),
    ThemeChoice(Color(0xFFECE8F7), Color(0xFFAC9CE6), Color(0xFF2A1650),
        Color(0xFFC9431B),
        name: 'Iris'),
    ThemeChoice(Color(0xFFF5E6DD), Color(0xFFE6946A), Color(0xFF3B1F2B),
        Color(0xFF1C6A66),
        name: 'Clay'),
    ThemeChoice(Color(0xFF14202B), Color(0xFF2F5F80), Color(0xFFF1E9DC),
        Color(0xFFF2A65A),
        name: 'Nightjar'),
    ThemeChoice(Color(0xFF24161A), Color(0xFF8A3548), Color(0xFFF7E3E0),
        Color(0xFFF3B33D),
        name: 'Cocoa'),
  ];

  ThemeChoice copyWith(
          {Color? page, Color? backdrop, Color? ink, Color? accent}) =>
      ThemeChoice(page ?? this.page, backdrop ?? this.backdrop, ink ?? this.ink,
          accent ?? this.accent);

  @override
  bool operator ==(Object other) =>
      other is ThemeChoice &&
      other.page == page &&
      other.backdrop == backdrop &&
      other.ink == ink &&
      other.accent == accent;
  @override
  int get hashCode => Object.hash(page, backdrop, ink, accent);
}

double contrast(Color a, Color b) {
  final x = a.computeLuminance(), y = b.computeLuminance();
  return (math.max(x, y) + .05) / (math.min(x, y) + .05);
}

/// Moves [color] towards black or white until it reads on all [backgrounds].
Color readable(Color color, List<Color> backgrounds, double ratio) {
  double worst(Color c) =>
      backgrounds.map((b) => contrast(c, b)).reduce(math.min);
  if (worst(color) >= ratio) return color;
  final target =
      worst(Colors.black) > worst(Colors.white) ? Colors.black : Colors.white;
  for (var t = .05; t < 1; t += .05) {
    final next = Color.lerp(color, target, t)!;
    if (worst(next) >= ratio) return next;
  }
  return target;
}

/// The next sheet of paper down: a little darker, never greyer.
Color _deeper(Color color) {
  final hsv = HSVColor.fromColor(color);
  return hsv
      .withSaturation(math.min(1, hsv.saturation * 1.22))
      .withValue(hsv.value * .95)
      .toColor();
}

extension HexColor on Color {
  int get argb32 =>
      (255 << 24) |
      ((r * 255).round() << 16) |
      ((g * 255).round() << 8) |
      (b * 255).round();
  String get hex =>
      '#${(argb32 & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase()}';

  /// Multiplies each channel; used to cut darker paper from the same color.
  Color shade(double r, double g, double b) => Color.from(
      alpha: 1, red: this.r * r, green: this.g * g, blue: this.b * b);
}

Color? parseHex(String input) {
  final s = input.trim().replaceFirst('#', '');
  if (!RegExp(r'^[0-9a-fA-F]{6}$').hasMatch(s)) return null;
  return Color(0xFF000000 | int.parse(s, radix: 16));
}

/// Every color of the interface, computed from a [ThemeChoice] so that any
/// combination stays legible.
@immutable
class Palette extends ThemeExtension<Palette> {
  const Palette({
    required this.page,
    required this.card,
    required this.tile,
    required this.backdrop,
    required this.backdropDeep,
    required this.onBackdrop,
    required this.text,
    required this.textSoft,
    required this.primary,
    required this.onPrimary,
    required this.accent,
    required this.onAccent,
    required this.line,
    required this.isDark,
  });

  factory Palette.from(ThemeChoice c) {
    final light = c.page.computeLuminance();
    final dark = light < .18;
    // Cards are lighter than the page, except on mid tones, where a lighter
    // card would swallow white text.
    final towards = dark && light > .05 ? Colors.black : Colors.white;
    final card = Color.lerp(c.page, towards, dark ? .08 : .62)!;
    final layers = [c.page, card];
    final text = readable(c.ink, layers, 7);
    final primary = readable(c.ink, layers, 4.5);
    // Tiles take as much of the backdrop as the text on them allows.
    var share = dark ? .9 : .42;
    Color tint() => Color.lerp(c.page, c.backdrop, share)!;
    while (share > 0 && contrast(text, tint()) < 4.5) {
      share -= .06;
    }
    final accent = readable(c.accent, layers, 3.2);
    return Palette(
      page: c.page,
      card: card,
      tile: share > 0 ? tint() : c.page,
      backdrop: c.backdrop,
      backdropDeep: _deeper(c.backdrop),
      onBackdrop: readable(c.ink, [c.backdrop], 4.5),
      text: text,
      textSoft: readable(Color.lerp(text, c.page, .3)!, layers, 4.5),
      primary: primary,
      onPrimary: readable(card, [primary], 4.5),
      accent: accent,
      onAccent: readable(card, [accent], 4.5),
      line: Color.lerp(c.page, text, .17)!,
      isDark: dark,
    );
  }

  final Color page, card, tile, backdrop, backdropDeep, onBackdrop;
  final Color text, textSoft, primary, onPrimary, accent, onAccent, line;
  final bool isDark;

  @override
  Palette copyWith() => this;

  @override
  Palette lerp(Palette? other, double t) {
    if (other == null) return this;
    Color mix(Color a, Color b) => Color.lerp(a, b, t)!;
    return Palette(
      page: mix(page, other.page),
      card: mix(card, other.card),
      tile: mix(tile, other.tile),
      backdrop: mix(backdrop, other.backdrop),
      backdropDeep: mix(backdropDeep, other.backdropDeep),
      onBackdrop: mix(onBackdrop, other.onBackdrop),
      text: mix(text, other.text),
      textSoft: mix(textSoft, other.textSoft),
      primary: mix(primary, other.primary),
      onPrimary: mix(onPrimary, other.onPrimary),
      accent: mix(accent, other.accent),
      onAccent: mix(onAccent, other.onAccent),
      line: mix(line, other.line),
      isDark: t < .5 ? isDark : other.isDark,
    );
  }
}

extension PaletteContext on BuildContext {
  Palette get palette => Theme.of(this).extension<Palette>()!;
  TextTheme get type => Theme.of(this).textTheme;
}
