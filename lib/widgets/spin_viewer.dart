import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../art/icons.dart';
import '../core/palette.dart';
import '../core/theme.dart';
import '../domain/piece.dart';

/// A piece that can be turned by hand. The 24 views of a full turn come from
/// one sheet, so turning costs no more than showing an image.
class SpinViewer extends StatefulWidget {
  const SpinViewer({super.key, required this.piece, required this.finish});
  final Piece piece;
  final Finish finish;

  @override
  State<SpinViewer> createState() => _SpinViewerState();
}

class _SpinViewerState extends State<SpinViewer>
    with SingleTickerProviderStateMixin {
  static const _frames = 24, _front = 2.0;

  /// Position in frames; it may run past a full turn in either direction.
  late final _turn = AnimationController.unbounded(vsync: this, value: _front);
  bool _greeted = false;
  int _frame = _front.toInt();

  @override
  void initState() {
    super.initState();
    _turn.addListener(() {
      final frame = _turn.value.round() % _frames;
      if (frame != _frame) setState(() => _frame = frame);
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_greeted) return;
    _greeted = true;
    if (!reduceMotion(context)) {
      _turn.animateTo(_front + _frames,
          duration: const Duration(milliseconds: 2400),
          curve: Curves.easeInOutCubic);
    }
  }

  @override
  void dispose() {
    _turn.dispose();
    super.dispose();
  }

  void _step(int by) => _turn.animateTo((_turn.value + by).roundToDouble(),
      duration: Motion.normal, curve: Curves.easeOut);

  @override
  Widget build(BuildContext context) {
    final c = context.palette;
    final sheet = Image.asset(widget.piece.spinAsset(widget.finish),
        fit: BoxFit.fill,
        gaplessPlayback: true,
        filterQuality: FilterQuality.medium);
    return LayoutBuilder(builder: (context, box) {
      final side = math.min(box.maxWidth, box.maxHeight);
      return Semantics(
        image: true,
        label: '${widget.piece.name} in ${widget.finish.label.toLowerCase()}, '
            'can be turned around',
        value: 'View ${_frame + 1} of $_frames',
        increasedValue: 'View ${(_frame + 2) % _frames + 1} of $_frames',
        decreasedValue: 'View ${(_frame - 2) % _frames + 1} of $_frames',
        onIncrease: () => _step(2),
        onDecrease: () => _step(-2),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          excludeFromSemantics: true,
          onHorizontalDragStart: (_) => _turn.stop(),
          onHorizontalDragUpdate: (d) =>
              _turn.value += d.delta.dx / side * _frames,
          onHorizontalDragEnd: (d) {
            final throwBy =
                (d.velocity.pixelsPerSecond.dx / side * 3).clamp(-14.0, 14.0);
            _turn.animateTo((_turn.value + throwBy).roundToDouble(),
                duration: Motion.slow * 1.6, curve: Curves.easeOutCubic);
          },
          child: ColoredBox(
            color: c.backdrop,
            child: Stack(alignment: const Alignment(0, -.45), children: [
              Container(
                  width: side * .8,
                  height: side * .8,
                  decoration: BoxDecoration(
                      color: c.backdropDeep, shape: BoxShape.circle)),
              SizedBox.square(
                dimension: side * .8,
                child: ClipRect(
                  child: FractionallySizedBox(
                      widthFactor: 6,
                      heightFactor: 4,
                      alignment: Alignment(-1 + 2 * (_frame % 6) / 5,
                          -1 + 2 * (_frame ~/ 6) / 3),
                      child: sheet),
                ),
              ),
              Positioned(
                bottom: Gap.m,
                child: ExcludeSemantics(
                  child: Row(children: [
                    GlyphIcon(Glyph.turn, size: 20, color: c.onBackdrop),
                    const SizedBox(width: 6),
                    Text('Drag to turn',
                        style: context.type.titleSmall!
                            .copyWith(color: c.onBackdrop)),
                  ]),
                ),
              ),
            ]),
          ),
        ),
      );
    });
  }
}
