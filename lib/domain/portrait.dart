import 'dart:ui';

import 'package:flutter/foundation.dart';

import 'hole.dart';

enum HairStyle {
  long('Tucked long'),
  bun('Low bun'),
  crop('Short curls');

  const HairStyle(this.label);
  final String label;
}

enum Skin {
  porcelain('Porcelain', Color(0xFFF4D0B8)),
  rose('Rose', Color(0xFFF0BFA0)),
  honey('Honey', Color(0xFFDBA477)),
  amber('Amber', Color(0xFFBF8252)),
  umber('Umber', Color(0xFF93573A)),
  cocoa('Cocoa', Color(0xFF75432E));

  const Skin(this.label, this.color);
  final String label;
  final Color color;
}

enum HairTone {
  copper('Copper', Color(0xFFA33B1F)),
  black('Black', Color(0xFF211C26)),
  brown('Brown', Color(0xFF5C3525)),
  blond('Blond', Color(0xFFD8A23F)),
  silver('Silver', Color(0xFFDAD7DD)),
  pink('Pink', Color(0xFFC4527A)),
  blue('Blue', Color(0xFF2E4A8C));

  const HairTone(this.label, this.color);
  final String label;
  final Color color;
}

/// The illustrated sitter a stack is previewed on.
@immutable
class Portrait {
  const Portrait(this.style, this.skin, this.hair);

  final HairStyle style;
  final Skin skin;
  final HairTone hair;

  static const wren = Portrait(HairStyle.long, Skin.rose, HairTone.copper);
  static const noor = Portrait(HairStyle.bun, Skin.cocoa, HairTone.black);
  static const sylvie = Portrait(HairStyle.crop, Skin.honey, HairTone.silver);

  static const sitters = {'Wren': wren, 'Noor': noor, 'Sylvie': sylvie};

  /// Size of the drawing in its own units.
  static const size = Size(1150, 1000);

  /// One millimetre of jewelry in the same units.
  static const mm = 10.7;

  /// Every sitter shares one ear, so the holes never move.
  static const holes = {
    Hole.helix: Offset(742, 180),
    Hole.upper: Offset(586, 628),
    Hole.second: Offset(520, 668),
    Hole.first: Offset(446, 690),
  };

  String get description =>
      '${style.label.toLowerCase()} ${hair.label.toLowerCase()} hair';

  Portrait copyWith({HairStyle? style, Skin? skin, HairTone? hair}) =>
      Portrait(style ?? this.style, skin ?? this.skin, hair ?? this.hair);

  Map<String, String> toJson() =>
      {'style': style.name, 'skin': skin.name, 'hair': hair.name};

  factory Portrait.fromJson(Object? json) {
    if (json is! Map) return wren;
    return Portrait(
      HairStyle.values.asNameMap()[json['style']] ?? wren.style,
      Skin.values.asNameMap()[json['skin']] ?? wren.skin,
      HairTone.values.asNameMap()[json['hair']] ?? wren.hair,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is Portrait &&
      other.style == style &&
      other.skin == skin &&
      other.hair == hair;
  @override
  int get hashCode => Object.hash(style, skin, hair);
}
