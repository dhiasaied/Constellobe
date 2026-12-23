import 'package:flutter/material.dart';

import '../core/palette.dart';
import '../domain/portrait.dart';
import 'paths.dart';

part 'portrait_shapes.dart';

enum _Ink {
  hair,
  strand,
  neck,
  skin,
  light,
  blush, //
  earShadow,
  fold,
  hollow,
  deep,
  line
}

class _Shape {
  const _Shape(this.ink, this.path, [this.stroke]);
  final _Ink ink;
  final String path;

  /// Line width; null for a filled shape.
  final double? stroke;
}

/// A sitter cut from flat sheets of color. Shadows are darker sheets, never
/// blends.
class PortraitPainter extends CustomPainter {
  PortraitPainter(this.portrait, this.backdrop, this.backdropDeep);
  final Portrait portrait;
  final Color backdrop;
  final Color backdropDeep;

  Color _color(_Ink ink) {
    final skin = portrait.skin.color, hair = portrait.hair.color;
    return switch (ink) {
      _Ink.hair => hair,
      _Ink.strand => hair.computeLuminance() < .03
          ? Color.lerp(hair, Colors.white, .15)!
          : hair.shade(.78, .74, .76),
      _Ink.skin => skin,
      _Ink.light => Color.lerp(skin, Colors.white, .13)!,
      _Ink.blush => Color.lerp(skin, const Color(0xFFE04E3C), .32)!,
      _Ink.neck || _Ink.fold => skin.shade(.9, .82, .78),
      _Ink.earShadow => skin.shade(.86, .77, .72),
      _Ink.hollow => skin.shade(.81, .67, .62),
      _Ink.deep => skin.shade(.66, .5, .45),
      _Ink.line => skin.shade(.3, .18, .16),
    };
  }

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..clipRect(Offset.zero & size)
      ..drawColor(backdrop, BlendMode.src)
      ..scale(size.width / Portrait.size.width)
      ..drawCircle(const Offset(1150, 450), 330, Paint()..color = backdropDeep);
    for (final s in _shapes[portrait.style]!) {
      final paint = Paint()..color = _color(s.ink);
      if (s.ink == _Ink.blush) {
        canvas.drawCircle(const Offset(115, 560), 135, paint);
        continue;
      }
      if (s.stroke case final width?) {
        paint
          ..style = PaintingStyle.stroke
          ..strokeWidth = width
          ..strokeCap = StrokeCap.round;
      }
      canvas.drawPath(svgPath(s.path), paint);
    }
  }

  @override
  bool shouldRepaint(PortraitPainter oldDelegate) =>
      oldDelegate.portrait != portrait ||
      oldDelegate.backdrop != backdrop ||
      oldDelegate.backdropDeep != backdropDeep;
}
