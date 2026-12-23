import 'dart:ui';

import 'package:flutter/material.dart';

import '../core/palette.dart';
import 'paths.dart';

const _earPath =
    'M470 330 C446 262 452 188 500 132 C556 66 676 56 740 126 C802 194 800 318 760 420 C736 482 712 522 676 580 C640 636 604 676 566 712 C526 750 462 768 420 742 C384 720 380 676 396 628 C410 584 428 548 424 508 C420 470 440 440 452 408 C460 384 470 360 470 330 Z';

const _innerPath =
    'M500 330 C540 300 612 316 632 376 C650 440 610 520 550 556 C508 580 462 572 456 540 C452 512 480 500 486 470 C492 440 470 420 476 384 C480 360 488 342 500 330 Z';

/// The house mark: four stars joined across an ear.
class BrandMark extends StatelessWidget {
  const BrandMark(
      {super.key, this.size = 32, this.progress = 1, this.ear, this.stars});
  final double size;

  /// From 0, a bare ear, to 1, the finished constellation.
  final double progress;
  final Color? ear;
  final Color? stars;

  @override
  Widget build(BuildContext context) => CustomPaint(
      size: Size.square(size),
      painter: _MarkPainter(progress, ear ?? context.palette.primary,
          stars ?? context.palette.backdrop));
}

class _MarkPainter extends CustomPainter {
  _MarkPainter(this.progress, this.ear, this.stars);
  final double progress;
  final Color ear, stars;

  static const _points = [
    (Offset(626, 178), 62.0),
    (Offset(722, 300), 44.0),
    (Offset(668, 480), 44.0),
    (Offset(480, 668), 60.0),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..scale(size.width / 760)
      ..translate(380 - 590, 380 - 412);
    canvas.drawPath(
        Path.combine(
            PathOperation.difference, svgPath(_earPath), svgPath(_innerPath)),
        Paint()..color = ear);
    drawConstellation(canvas, _points, progress, stars, stars, 13);
  }

  @override
  bool shouldRepaint(_MarkPainter old) =>
      old.progress != progress || old.ear != ear || old.stars != stars;
}

/// Draws a line from star to star, each star opening as the line arrives.
void drawConstellation(Canvas canvas, List<(Offset, double)> points,
    double progress, Color line, Color star, double width) {
  if (points.isEmpty || progress <= 0) return;
  final path = Path()..moveTo(points.first.$1.dx, points.first.$1.dy);
  for (final p in points.skip(1)) {
    path.lineTo(p.$1.dx, p.$1.dy);
  }
  if (points.length > 1) {
    final metric = path.computeMetrics().first;
    canvas.drawPath(
        metric.extractPath(0, metric.length * progress),
        Paint()
          ..color = line
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = width);
  }
  for (final (i, p) in points.indexed) {
    final at = points.length == 1 ? 0.0 : i / (points.length - 1);
    final t = clampDouble((progress - at * .8) / .2, 0, 1);
    if (t > 0) {
      canvas.drawPath(starPath(p.$1, p.$2 * Curves.easeOutBack.transform(t)),
          Paint()..color = star);
    }
  }
}

/// Progress through a few steps, told as stars on a line.
class StarSteps extends StatelessWidget {
  const StarSteps({super.key, required this.count, required this.done});
  final int count;

  /// How many steps are reached.
  final int done;

  @override
  Widget build(BuildContext context) => CustomPaint(
      size: const Size(double.infinity, 28),
      painter: _StepsPainter(
          count, done, context.palette.accent, context.palette.line));
}

class _StepsPainter extends CustomPainter {
  _StepsPainter(this.count, this.done, this.on, this.off);
  final int count, done;
  final Color on, off;

  @override
  void paint(Canvas canvas, Size size) {
    Offset at(int i) => Offset(12 + (size.width - 24) * i / (count - 1),
        size.height / 2 + (i.isEven ? 4 : -4));
    for (var i = 0; i < count - 1; i++) {
      canvas.drawLine(
          at(i),
          at(i + 1),
          Paint()
            ..color = i + 1 < done ? on : off
            ..strokeWidth = 2.4
            ..strokeCap = StrokeCap.round);
    }
    for (var i = 0; i < count; i++) {
      canvas.drawPath(starPath(at(i), i == done - 1 ? 12 : 8),
          Paint()..color = i < done ? on : off);
    }
  }

  @override
  bool shouldRepaint(_StepsPainter old) =>
      old.done != done || old.on != on || old.off != off;
}
