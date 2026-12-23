import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../art/brand_mark.dart';
import '../art/paths.dart';
import '../art/portrait_painter.dart';
import '../core/palette.dart';
import '../core/theme.dart';
import '../domain/hole.dart';
import '../domain/piece.dart';
import '../domain/portrait.dart';
import '../domain/stack.dart';

/// The portrait with the stack on it. Pieces settle into place when they are
/// added, anything that hangs sways when touched, and a full ear is joined up
/// into a constellation.
class EarStage extends StatefulWidget {
  const EarStage(
      {super.key,
      required this.portrait,
      required this.stack,
      this.active,
      this.onHole,
      this.still = false});

  final Portrait portrait;
  final EarStack stack;

  /// The hole marked with a star.
  final Hole? active;
  final ValueChanged<Hole>? onHole;

  /// Thumbnails show the stack without movement.
  final bool still;

  @override
  State<EarStage> createState() => _EarStageState();
}

class _EarStageState extends State<EarStage> with TickerProviderStateMixin {
  final _touches = {for (final h in Hole.values) h: ValueNotifier(0)};
  late final AnimationController _trace;
  late final AnimationController _pulse;

  @override
  void initState() {
    super.initState();
    _trace = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 2600));
    _pulse = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 520), value: 1);
  }

  @override
  void didUpdateWidget(EarStage old) {
    super.didUpdateWidget(old);
    if (widget.still) return;
    if (widget.active != old.active) _pulse.forward(from: 0);
    if (widget.stack != old.stack &&
        widget.stack.pairs == Hole.values.length &&
        !reduceMotion(context)) {
      _trace.forward(from: 0);
    }
  }

  @override
  void dispose() {
    for (final t in _touches.values) {
      t.dispose();
    }
    _trace.dispose();
    _pulse.dispose();
    super.dispose();
  }

  Offset _at(Hole hole, Size size) =>
      Portrait.holes[hole]! * (size.width / Portrait.size.width);

  void _tap(Offset at, Size size) {
    Hole? nearest;
    var best = 52.0;
    for (final h in Hole.values) {
      final d = (_at(h, size) - at).distance;
      if (d < best) {
        best = d;
        nearest = h;
      }
    }
    if (nearest == null) return;
    _touches[nearest]!.value++;
    widget.onHole!(nearest);
  }

  String _describe() {
    final sitter = 'Portrait with ${widget.portrait.description}';
    if (widget.stack.isEmpty) return '$sitter, no pieces yet';
    return '$sitter, wearing ${[
      for (final h in Hole.values)
        if (widget.stack[h] case final p?)
          '${p.piece.name} in the ${h.label.toLowerCase()}'
    ].join(', ')}';
  }

  @override
  Widget build(BuildContext context) {
    final c = context.palette;
    final still = widget.still || reduceMotion(context);
    return Semantics(
      image: true,
      label: _describe(),
      child: AspectRatio(
        aspectRatio: Portrait.size.aspectRatio,
        child: LayoutBuilder(builder: (context, box) {
          final size = box.biggest;
          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            excludeFromSemantics: true,
            onTapUp: widget.onHole == null
                ? null
                : (d) => _tap(d.localPosition, size),
            child: Stack(fit: StackFit.expand, children: [
              RepaintBoundary(
                child: AnimatedSwitcher(
                  duration: still ? Duration.zero : Motion.normal,
                  child: CustomPaint(
                      key: ValueKey(widget.portrait),
                      size: size,
                      painter: PortraitPainter(
                          widget.portrait, c.backdrop, c.backdropDeep)),
                ),
              ),
              if (widget.onHole != null)
                IgnorePointer(
                  child: CustomPaint(
                    painter: _HolesPainter(
                        [for (final h in Hole.values) _at(h, size)],
                        [for (final h in Hole.values) widget.stack[h] != null],
                        widget.active?.index,
                        widget.portrait.skin.color.shade(.35, .22, .2),
                        _pulse),
                  ),
                ),
              for (final h in Hole.values) _piece(h, size, still),
              if (!still)
                IgnorePointer(
                  child: CustomPaint(
                      painter: _TracePainter(_trace,
                          [for (final h in Hole.values) (_at(h, size), 9.0)])),
                ),
            ]),
          );
        }),
      ),
    );
  }

  Widget _piece(Hole hole, Size size, bool still) {
    final pick = widget.stack[hole];
    final a = _at(hole, size);
    final wraps = pick?.piece.wrapsHelix(hole) ?? hole == Hole.helix;
    final mm = size.width / Portrait.size.width * Portrait.mm;
    final side = (wraps ? 14 : 28) * mm;
    return Positioned(
      left: a.dx - side / 2,
      top: a.dy - side * (wraps ? .5 : .25),
      width: side,
      height: side,
      child: IgnorePointer(
        child: AnimatedSwitcher(
          duration: still ? Duration.zero : Motion.quick,
          child: pick == null
              ? const SizedBox.expand()
              : _WornPiece(
                  key: ValueKey(pick.piece.id),
                  asset: pick.piece.wornAsset(hole, pick.finish),
                  sways: pick.piece.swaysIn(hole),
                  heavy: pick.piece.kind == PieceKind.drop,
                  pivot: Alignment(0, wraps ? 0 : -.5),
                  shadow: widget.portrait.skin.color.shade(.72, .58, .54),
                  mm: mm,
                  still: still,
                  touched: _touches[hole]!,
                ),
        ),
      ),
    );
  }
}

/// Marks free holes with a dot and the chosen one with a star.
class _HolesPainter extends CustomPainter {
  _HolesPainter(this.at, this.worn, this.active, this.dot, this.pulse)
      : super(repaint: pulse);
  final List<Offset> at;
  final List<bool> worn;
  final int? active;
  final Color dot;
  final Animation<double> pulse;

  @override
  void paint(Canvas canvas, Size size) {
    for (var i = 0; i < at.length; i++) {
      if (worn[i]) continue;
      if (i == active) {
        final r = 13 * Curves.easeOutBack.transform(pulse.value);
        canvas
          ..drawPath(starPath(at[i], r + 5), Paint()..color = dot)
          ..drawPath(starPath(at[i], r), Paint()..color = Colors.white);
      } else {
        canvas.drawCircle(at[i], 3, Paint()..color = dot);
      }
    }
  }

  @override
  bool shouldRepaint(_HolesPainter old) => true;
}

class _TracePainter extends CustomPainter {
  _TracePainter(this.trace, this.points) : super(repaint: trace);
  final Animation<double> trace;
  final List<(Offset, double)> points;

  @override
  void paint(Canvas canvas, Size size) {
    final t = trace.value;
    if (t <= .12 || t >= 1) return;
    final alpha = t > .8 ? (1 - t) / .2 : 1.0;
    drawConstellation(
        canvas,
        points,
        Curves.easeInOut.transform(math.min(1, (t - .12) / .4)),
        Colors.white.withValues(alpha: alpha),
        Colors.white.withValues(alpha: alpha),
        1.8);
  }

  @override
  bool shouldRepaint(_TracePainter old) => true;
}

class _WornPiece extends StatefulWidget {
  const _WornPiece(
      {super.key,
      required this.asset,
      required this.sways,
      required this.heavy,
      required this.pivot,
      required this.shadow,
      required this.mm,
      required this.still,
      required this.touched});

  final String asset;
  final bool sways, heavy, still;
  final Alignment pivot;
  final Color shadow;
  final double mm;
  final ValueNotifier<int> touched;

  @override
  State<_WornPiece> createState() => _WornPieceState();
}

class _WornPieceState extends State<_WornPiece> with TickerProviderStateMixin {
  late final _land = AnimationController(vsync: this, duration: Motion.normal);
  late final _sway = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 2400), value: 1);
  double _push = .3;

  @override
  void initState() {
    super.initState();
    widget.touched.addListener(_touched);
    if (widget.still) {
      _land.value = 1;
    } else {
      _land.forward();
      if (widget.sways) _sway.forward(from: 0);
    }
  }

  void _touched() {
    if (widget.still || !widget.sways) return;
    _push = _push > 0 ? -.2 : .2;
    _sway.forward(from: 0);
  }

  @override
  void dispose() {
    widget.touched.removeListener(_touched);
    _land.dispose();
    _sway.dispose();
    super.dispose();
  }

  /// A pendulum losing energy: long drops swing slower than hoops.
  double get _angle {
    final t = _sway.value;
    if (t >= 1) return 0;
    final swings = widget.heavy ? 3.0 : 4.0;
    return _push *
        math.exp(-4.2 * t) *
        (1 - t) *
        math.sin(t * swings * 2 * math.pi + math.pi / 2);
  }

  @override
  Widget build(BuildContext context) {
    // The shadow is a second flat cut-out, in keeping with the portrait.
    final sprite =
        Stack(fit: StackFit.expand, clipBehavior: Clip.none, children: [
      Transform.translate(
        offset: Offset(widget.mm * .55, widget.mm * .75),
        child: Image.asset(widget.asset,
            color: widget.shadow,
            colorBlendMode: BlendMode.srcIn,
            gaplessPlayback: true,
            filterQuality: FilterQuality.medium),
      ),
      Image.asset(widget.asset,
          gaplessPlayback: true, filterQuality: FilterQuality.medium),
    ]);
    if (widget.still) return sprite;
    return AnimatedBuilder(
      animation: Listenable.merge([_land, _sway]),
      child: RepaintBoundary(child: sprite),
      builder: (_, child) {
        final t = Curves.easeOutCubic.transform(_land.value);
        return Opacity(
          opacity: t,
          child: Transform.translate(
            offset: Offset(0, -14 * (1 - t)),
            child: Transform.scale(
              scale: 1.35 - .35 * t,
              alignment: widget.pivot,
              child: Transform.rotate(
                  angle: _angle, alignment: widget.pivot, child: child),
            ),
          ),
        );
      },
    );
  }
}

/// A tall crop around the ear, for cards.
class EarThumb extends StatelessWidget {
  const EarThumb(
      {super.key,
      required this.portrait,
      required this.stack,
      required this.width,
      required this.height,
      this.radius = 18});
  final Portrait portrait;
  final EarStack stack;
  final double width, height, radius;

  @override
  Widget build(BuildContext context) {
    final wide = math.max(height * Portrait.size.aspectRatio, width);
    return ClipRRect(
      borderRadius: lobe(radius),
      child: SizedBox(
        width: width,
        height: height,
        child: OverflowBox(
          maxWidth: wide,
          minWidth: wide,
          maxHeight: wide / Portrait.size.aspectRatio,
          minHeight: 0,
          alignment: const Alignment(.05, 0),
          child: EarStage(portrait: portrait, stack: stack, still: true),
        ),
      ),
    );
  }
}
