import 'package:flutter/material.dart';

import '../core/palette.dart';
import 'paths.dart';

/// The icon set: one stroke weight, round ends, drawn on a 24 unit grid.
enum Glyph {
  ear('M8 19.2 C6 18.2 6.6 15.6 7 14 C4.8 10 6 3.8 12 3.8 C18.2 3.8 19.2 9 17 13 C15.4 15.8 13.6 16 12.6 18 C11.6 20 9.6 20.2 8 19.2 Z M9.6 10 C9.6 6.8 14.6 6.8 14.6 10 C14.6 12 12 12 12 14'),
  hoop('', circles: [(12, 13.4, 6.6)], dots: [(12, 6.4, 2.3)]),
  heart(
      'M12 20 C5 15.4 3.5 12 3.5 9 C3.5 4.4 9.6 3.4 12 7.6 C14.4 3.4 20.5 4.4 20.5 9 C20.5 12 19 15.4 12 20 Z'),
  van('M5 17 L3 17 L3 6.6 L14 6.6 L14 17 L10 17 M14 10 L18 10 L21 13.4 L21 17 L19.6 17 M14 17 L14.6 17',
      circles: [(7.5, 17.4, 2.2), (17.1, 17.4, 2.2)]),
  palette(
      'M12 3.8 C7 3.8 3.5 7.5 3.5 12 C3.5 16.5 7 20.2 11.5 20.2 C13.6 20.2 13.6 18.6 13 17.5 C12.4 16.2 13.4 15 15 15 L17 15 C19 15 20.5 13.6 20.5 11.4 C20.5 7 16.6 3.8 12 3.8 Z',
      dots: [(8, 11, 1.25), (11.4, 7.8, 1.25), (15.8, 9.4, 1.25)]),
  box('M4.6 11 L4.6 20 L19.4 20 L19.4 11 M3.4 7.4 L20.6 7.4 L20.6 11 L3.4 11 Z M12 7.4 L12 20 M12 7.4 C9.4 2.4 5.8 4.6 8 7.4 M12 7.4 C14.6 2.4 18.2 4.6 16 7.4'),
  back('M19 12 L5 12 M11 6 L5 12 L11 18'),
  close('M6 6 L18 18 M18 6 L6 18'),
  plus('M12 5.5 L12 18.5 M5.5 12 L18.5 12'),
  minus('M5.5 12 L18.5 12'),
  trash(
      'M4.5 7 L19.5 7 M9 7 L9.6 4.4 L14.4 4.4 L15 7 M6.4 7 L7.4 20 L16.6 20 L17.6 7 M10.2 10.6 L10.6 16.4 M13.8 10.6 L13.4 16.4'),
  undo(
      'M9 4.6 L4.8 9 L9 13.4 M5 9 L14 9 C17.4 9 19.5 11.2 19.5 14 C19.5 16.8 17.4 19 14 19 L9 19'),
  shuffle(
      'M3.8 7 L7 7 C12 7 12 17 17 17 L20 17 M3.8 17 L7 17 C8.8 17 10 15.8 10.8 14.4 M13.2 9.6 C14 8.2 15.2 7 17 7 L20 7 M17.6 4.4 L20.2 7 L17.6 9.6 M17.6 14.4 L20.2 17 L17.6 19.6'),
  check('M5 12.6 L10 17.6 L19 6.8'),
  person('M4.6 20 C5 15.8 8 14.2 12 14.2 C16 14.2 19 15.8 19.4 20',
      circles: [(12, 8, 4)]),
  turn(
      'M14.6 13.8 L11.8 16.8 L14.8 19.6 M12 16.8 C7 16.8 3.6 14.8 3.6 12 C3.6 9.2 7 7.2 12 7.2 C17 7.2 20.4 9.2 20.4 12 C20.4 13.6 19.2 15 17.4 15.8'),
  slash('M7 17 L17 7');

  const Glyph(this.path, {this.circles = const [], this.dots = const []});
  final String path;
  final List<(double, double, double)> circles;
  final List<(double, double, double)> dots;
}

class GlyphIcon extends StatelessWidget {
  const GlyphIcon(this.glyph,
      {super.key, this.size = 24, this.color, this.filled = false});
  final Glyph glyph;
  final double size;
  final Color? color;
  final bool filled;

  @override
  Widget build(BuildContext context) => CustomPaint(
      size: Size.square(size),
      painter: _GlyphPainter(
          glyph,
          color ?? IconTheme.of(context).color ?? context.palette.text,
          filled));
}

class _GlyphPainter extends CustomPainter {
  _GlyphPainter(this.glyph, this.color, this.filled);
  final Glyph glyph;
  final Color color;
  final bool filled;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 24);
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final fill = Paint()..color = color;
    if (glyph.path.isNotEmpty) {
      final path = svgPath(glyph.path);
      if (filled) canvas.drawPath(path, fill);
      canvas.drawPath(path, stroke);
    }
    for (final (x, y, r) in glyph.circles) {
      canvas.drawCircle(Offset(x, y), r, stroke);
    }
    for (final (x, y, r) in glyph.dots) {
      canvas.drawCircle(Offset(x, y), r, fill);
    }
  }

  @override
  bool shouldRepaint(_GlyphPainter old) =>
      old.glyph != glyph || old.color != color || old.filled != filled;
}
